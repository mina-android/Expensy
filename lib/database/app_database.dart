// lib/database/app_database.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite show getDatabasesPath;
import 'package:collection/collection.dart';
import '../models/models.dart';
import 'tables.dart';

part 'app_database.g.dart';

@visibleForTesting
void configureSqliteForTesting(Object rawDb) => _configureSqlite(rawDb);

void _configureSqlite(Object rawDb) {
  final db = rawDb as dynamic;
  // Set busy_timeout FIRST so concurrent isolates (e.g. main engine +
  // WorkManager background engine) wait up to 10s instead of failing with
  // SqliteException(5): database is locked (which Drift permanently caches
  // as _migrationError for the lifetime of the database instance).
  try {
    db.execute('PRAGMA busy_timeout = 10000;');
  } catch (e) {
    debugPrint('PRAGMA busy_timeout error: $e');
  }
  try {
    db.execute('PRAGMA journal_mode = WAL;');
    db.execute('PRAGMA synchronous = NORMAL;');
  } catch (e) {
    debugPrint('PRAGMA WAL/synchronous setup error: $e');
  }
  try {
    db.execute('PRAGMA foreign_keys = ON;');
  } catch (e) {
    debugPrint('PRAGMA foreign_keys setup error: $e');
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await sqflite.getDatabasesPath();
    final file = File(p.join(dbFolder, 'expensy.db'));
    return NativeDatabase.createInBackground(
      file,
      setup: _configureSqlite,
    );
  });
}

class MergeRestoreResult {
  final Map<String, int> insertedByTable;
  final Map<String, int> skippedByTable;
  final List<String> warnings;
  final Set<String> insertedInvoiceIds;

  const MergeRestoreResult({
    required this.insertedByTable,
    required this.skippedByTable,
    this.warnings = const [],
    this.insertedInvoiceIds = const {},
  });

  int get totalInserted =>
      insertedByTable.values.fold(0, (sum, v) => sum + v);
  int get totalSkipped =>
      skippedByTable.values.fold(0, (sum, v) => sum + v);
}

@DriftDatabase(tables: [
  Accounts,
  Categories,
  Transactions,
  RecurringPayments,
  Wishlist,
  NetWorthSnapshots,
  LendedPeople,
  LendedMoneyTable,
  Assets,
  Budgets,
  RecurringHistory,
  SavingsGoals,
  SavingsContributions,
  Loans,
  LoanPayments,
  TransactionPresets,
  TransactionSplits,
  Certificates,
  LendedPayments,
  Invoices,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  static AppDatabase? _instance;
  static AppDatabase get instance => _instance ??= AppDatabase();

  /// Closes and discards the singleton instance so a subsequent access opens a
  /// fresh connection (clearing any permanently cached Drift `_migrationError`
  /// after a transient `SQLITE_BUSY` lock during startup).
  static Future<void> resetInstance() async {
    final prev = _instance;
    _instance = null;
    if (prev != null) {
      try {
        await prev.close();
      } catch (_) {}
    }
  }

  @visibleForTesting
  static void setInstanceForTesting(AppDatabase? db) {
    _instance = db;
  }

  static const int currentSchemaVersion = 34;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          // Run schema creation atomically so a concurrent open/interruption
          // never leaves half-created tables with user_version = 0.
          await transaction(() async {
            await m.createAll();
            await customStatement(
                'CREATE UNIQUE INDEX IF NOT EXISTS idx_nws_date ON net_worth_snapshots(date);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_rh_recurring_id ON recurring_history(recurring_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_lp_loan_id ON loan_payments(loan_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_ts_transaction_id ON transaction_splits(transaction_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tp_order_index ON transaction_presets(order_index);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(date DESC);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_account ON transactions(account_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions(category_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_cat_parent ON categories(parent_id);');
            await _createV32Tables();
            await _insertDefaultCategories();
          });
        },
        onUpgrade: (m, from, to) async {
          if (from < 21) {
            await m.createTable(transactionPresets);
            await m.createTable(transactionSplits);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_ts_transaction_id ON transaction_splits(transaction_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tp_order_index ON transaction_presets(order_index);');
          }
          if (from < 22) {
            await m.addColumn(budgets, budgets.allowRollover);
          }
          if (from < 23) {
            await m.addColumn(wishlist, wishlist.goalId);
            await m.addColumn(savingsGoals, savingsGoals.wishlistItemId);
          }
          if (from < 24) {
            await m.addColumn(accounts, accounts.dontLinkToCard);
          }
          if (from < 25) {
            await m.addColumn(recurringPayments, recurringPayments.autoPayEnabled);
            await m.addColumn(recurringPayments, recurringPayments.autoPayTime);
          }
          if (from < 26) {
            await m.createTable(certificates);
            await m.addColumn(transactions, transactions.transferGroupId);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(date DESC);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_account ON transactions(account_id);');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions(category_id);');
          }
          if (from < 27) {
            await m.addColumn(certificates, certificates.reminderEarlyEnabled);
          }
          if (from < 28) {
            await m.addColumn(transactions, transactions.paidViaAccountId);
            await m.addColumn(transactions, transactions.certificateId);
            await m.addColumn(lendedMoneyTable, lendedMoneyTable.currency);
            await runDataMigrationDataFixes(fromVersion: from);
          }
          if (from < 29) {
            if (!await _hasColumn('categories', 'parent_id')) {
              await m.addColumn(categories, categories.parentId);
            }
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_cat_parent ON categories(parent_id);');
            await _insertSystemCategories();
            await _repairTransferCategories();
            await _repairOrphanSubcategories();
          }
          if (from < 30) {
            await _syncRecurringProgressFromHistory();
          }
          if (from < 31) {
            await m.addColumn(recurringPayments, recurringPayments.toAccountId);
            await m.addColumn(recurringPayments, recurringPayments.toAmount);
            await m.addColumn(transactionPresets, transactionPresets.toAccountId);
            await m.addColumn(transactionPresets, transactionPresets.toAmount);
          }
          if (from < 32) {
            await _createV32Tables();
          }
          if (from < 33) {
            if (!await _hasColumn('recurring_payments', 'is_paused')) {
              await customStatement(
                  'ALTER TABLE recurring_payments ADD COLUMN is_paused INTEGER NOT NULL DEFAULT 0;');
            }
          }
          if (from < 34) {
            if (!await _hasColumn('recurring_history', 'transaction_id')) {
              await customStatement(
                  'ALTER TABLE recurring_history ADD COLUMN transaction_id TEXT;');
            }
            if (!await _hasColumn('categories', 'exclude_from_totals')) {
              await customStatement(
                  'ALTER TABLE categories ADD COLUMN exclude_from_totals INTEGER NOT NULL DEFAULT 0;');
            }
          }
          // Ensure all indexes created in onCreate also exist on upgraded DBs.
          await customStatement('''
            DELETE FROM net_worth_snapshots
            WHERE rowid NOT IN (
              SELECT MAX(rowid) FROM net_worth_snapshots GROUP BY date
            )
          ''');
          await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS idx_nws_date ON net_worth_snapshots(date);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_rh_recurring_id ON recurring_history(recurring_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_lp_loan_id ON loan_payments(loan_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_ts_transaction_id ON transaction_splits(transaction_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tp_order_index ON transaction_presets(order_index);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tx_date ON transactions(date DESC);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tx_account ON transactions(account_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions(category_id);');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_cat_parent ON categories(parent_id);');
        },
        beforeOpen: (details) async {
          try {
            await customStatement('PRAGMA busy_timeout = 10000;');
          } catch (e) {
            debugPrint('PRAGMA busy_timeout enable error: $e');
          }
          try {
            await customStatement('PRAGMA foreign_keys = ON;');
          } catch (e) {
            debugPrint('PRAGMA foreign_keys enable error: $e');
          }
          try {
            await customStatement('PRAGMA journal_mode = WAL;');
            await customStatement('PRAGMA synchronous = NORMAL;');
          } catch (e) {
            debugPrint('PRAGMA WAL/synchronous enable error: $e');
          }
        },
      );

  Future<void> _createV32Tables() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS lended_payments (
        id TEXT PRIMARY KEY NOT NULL,
        lended_id TEXT NOT NULL,
        amount REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT '',
        account_id TEXT,
        date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      );
    ''');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_lended_pay_lended_id ON lended_payments(lended_id);');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS invoices (
        id TEXT PRIMARY KEY NOT NULL,
        title TEXT NOT NULL,
        vendor TEXT NOT NULL DEFAULT '',
        amount REAL NOT NULL DEFAULT 0.0,
        currency TEXT NOT NULL DEFAULT 'EGP',
        purchase_date TEXT NOT NULL,
        warranty_months INTEGER,
        warranty_end_date TEXT,
        warranty_reminder_enabled INTEGER NOT NULL DEFAULT 0,
        category_tag TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        file_paths TEXT NOT NULL DEFAULT '[]',
        mime_type TEXT NOT NULL DEFAULT 'image/jpeg',
        created_at TEXT NOT NULL
      );
    ''');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_inv_purchase_date ON invoices(purchase_date DESC);');
  }

  Future<void> _insertSystemCategories() async {
    const sysCats = [
      ('sys_transfer', 'Transfer', 'transfer', 0xFF4CAF50),
      ('sys_investment', 'Investment', 'investment', 0xFF2196F3),
    ];
    for (final c in sysCats) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: c.$1,
          name: c.$2,
          type: c.$3,
          colorValue: c.$4,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  Future<void> _insertDefaultCategories() async {
    const defaultCats = [
      ('food_exp', 'Food & Dining', 'expense', 0xFFE65100),
      ('transport', 'Transport', 'expense', 0xFF1565C0),
      ('shopping', 'Shopping', 'expense', 0xFF7D5260),
      ('bills', 'Bills & Utilities', 'expense', 0xFF827717),
      ('health', 'Health', 'expense', 0xFF2E7D32),
      ('entertainment', 'Entertainment', 'expense', 0xFF00838F),
      ('education', 'Education', 'expense', 0xFF283593),
      ('personal', 'Personal Care', 'expense', 0xFF4E342E),
      ('salary', 'Salary', 'income', 0xFF2E7D32),
      ('freelance', 'Freelance', 'income', 0xFF1565C0),
      ('investments', 'Investments', 'income', 0xFF6A1B9A),
      ('gifts', 'Gifts', 'income', 0xFFC2185B),
      ('other_inc', 'Other Income', 'income', 0xFF00695C),
      ('other_exp', 'Other Expense', 'expense', 0xFF37474F),
      ('sys_transfer', 'Transfer', 'transfer', 0xFF4CAF50),
      ('sys_investment', 'Investment', 'investment', 0xFF2196F3),
    ];
    for (final c in defaultCats) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: c.$1,
          name: c.$2,
          type: c.$3,
          colorValue: c.$4,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  Future<bool> _hasColumn(String table, String column) async {
    final cols = await customSelect('PRAGMA table_info($table)').get();
    return cols.any((r) => r.data['name'] == column);
  }

  static const Map<String, Set<String>> _intFlagColumns = {
    'accounts': {
      'exclude_from_total',
      'exclude_from_bank_total',
      'dont_link_to_card',
      'credit_reminder_enabled',
      'credit_early_reminder_enabled',
    },
    'categories': {'exclude_from_totals'},
    'recurring_payments': {
      'reminder_enabled',
      'early_reminder_enabled',
      'auto_pay_enabled',
      'is_paused',
    },
    'wishlist': {'is_purchased'},
    'lended_money': {'is_settled', 'reminder_enabled'},
    'budgets': {'allow_rollover'},
    'savings_goals': {'is_completed'},
    'loans': {'reminder_enabled', 'is_settled'},
    'certificates': {
      'reminder_enabled',
      'reminder_early_enabled',
      'is_settled',
    },
    'invoices': {'warranty_reminder_enabled'},
  };

  static Object? _coerceSqlValue(String table, String col, dynamic value) {
    if (value == null) return null;
    if (value is bool) return value ? 1 : 0;
    if (table == 'invoices' && col == 'file_paths' && value is List) {
      return jsonEncode(value.map((e) => e.toString()).toList());
    }
    if (value is List || value is Map) {
      return jsonEncode(value);
    }
    return value;
  }

  // ── Generic Map Helpers ───────────────────────────────────────────────────
  Future<void> insertMap(String table, Map<String, dynamic> map) async {
    final tableInfo = allTables.firstWhereOrNull((t) => t.actualTableName == table);
    final validCols = tableInfo?.$columns.map((c) => c.$name).toSet();
    final filteredEntries = map.entries
        .where((e) => validCols == null || validCols.contains(e.key))
        .toList();
    if (filteredEntries.isEmpty) return;

    final keys = filteredEntries.map((e) => e.key).toList();
    final placeholders = List.filled(keys.length, '?').join(', ');
    final cols = keys.join(', ');
    final sql = 'INSERT OR REPLACE INTO $table ($cols) VALUES ($placeholders)';
    final values = filteredEntries
        .map((e) => Variable<Object>(_coerceSqlValue(table, e.key, e.value)))
        .toList();
    await customInsert(sql, variables: values);
  }

  Future<void> updateMap(
      String table, Map<String, dynamic> map, String idCol, String idVal) async {
    final tableInfo = allTables.firstWhereOrNull((t) => t.actualTableName == table);
    final validCols = tableInfo?.$columns.map((c) => c.$name).toSet();
    final keys = map.keys
        .where((k) => k != idCol && (validCols == null || validCols.contains(k)))
        .toList();
    if (keys.isEmpty) return;
    final setClause = keys.map((k) => '$k = ?').join(', ');
    final sql = 'UPDATE $table SET $setClause WHERE $idCol = ?';
    final values = [
      ...keys.map((k) => Variable<Object>(_coerceSqlValue(table, k, map[k]))),
      Variable<String>(idVal)
    ];
    await customUpdate(sql, variables: values);
  }

  Future<void> deleteRow(String table, String idCol, String idVal) async {
    await customUpdate('DELETE FROM $table WHERE $idCol = ?',
        variables: [Variable<String>(idVal)]);
  }

  // ── Accounts ─────────────────────────────────────────────────────────────
  Future<List<Account>> getAccounts() async {
    final rows = await customSelect(
        'SELECT * FROM accounts ORDER BY order_index ASC').get();
    return rows.map((r) => Account.fromMap(r.data)).toList();
  }

  Future<void> insertAccount(Account a) async => insertMap('accounts', a.toMap());

  Future<void> updateAccount(Account a, {double? balanceDelta}) async {
    if (balanceDelta == null) {
      await updateMap('accounts', a.toMap(), 'id', a.id);
      return;
    }
    await transaction(() async {
      final metaMap = Map<String, dynamic>.from(a.toMap())..remove('balance');
      await updateMap('accounts', metaMap, 'id', a.id);
      if (balanceDelta != 0) {
        await applyBalanceDelta(a.id, balanceDelta);
      }
    });
  }

  Future<void> updateAccountOrder(List<String> accountIds) async {
    await transaction(() async {
      for (int i = 0; i < accountIds.length; i++) {
        await customUpdate(
          'UPDATE accounts SET order_index = ? WHERE id = ?',
          variables: [Variable<int>(i), Variable<String>(accountIds[i])],
        );
      }
    });
  }

  Future<void> deleteAccount(String id) => deleteAccountCascade(id);

  // ── Categories ───────────────────────────────────────────────────────────
  Future<List<AppCategory>> getCategories() async {
    final rows = await customSelect(
        'SELECT * FROM categories ORDER BY order_index ASC').get();
    return rows.map((r) => AppCategory.fromMap(r.data)).toList();
  }

  Future<void> insertCategory(AppCategory c) async =>
      insertMap('categories', c.toMap());

  Future<void> updateCategory(AppCategory c) async =>
      updateMap('categories', c.toMap(), 'id', c.id);

  Future<void> deleteCategory(String id) => transaction(() async {
        // Promote any child subcategories to root before deleting parent.
        await customUpdate(
          'UPDATE categories SET parent_id = NULL WHERE parent_id = ?',
          variables: [Variable<String>(id)],
        );
        await deleteRow('categories', 'id', id);
      });

  Future<void> updateCategoryOrder(List<String> orderedIds) =>
      transaction(() async {
        for (int i = 0; i < orderedIds.length; i++) {
          await customUpdate(
            'UPDATE categories SET order_index = ? WHERE id = ?',
            variables: [Variable<int>(i), Variable<String>(orderedIds[i])],
          );
        }
      });

  Future<void> batchImportExternal({
    required List<Account> newAccounts,
    required List<AppCategory> newCategories,
    required List<AppTransaction> newTransactions,
    required Map<String, double> accountBalanceDeltas,
  }) =>
      transaction(() async {
        for (final acc in newAccounts) {
          await insertMap('accounts', acc.toMap());
        }
        for (final cat in newCategories) {
          await insertMap('categories', cat.toMap());
        }
        for (final tx in newTransactions) {
          await insertMap('transactions', tx.toMap());
        }
        for (final entry in accountBalanceDeltas.entries) {
          if (entry.value != 0) {
            await applyBalanceDelta(entry.key, entry.value);
          }
        }
      });

  Future<void> batchImportSavingsGoalsAndContributions({
    required List<SavingsGoal> goals,
    required List<SavingsContribution> contributions,
  }) =>
      transaction(() async {
        for (final goal in goals) {
          await insertMap('savings_goals', goal.toMap());
        }
        for (final contribution in contributions) {
          await insertMap('savings_contributions', contribution.toMap());
        }
      });

  // ── Transactions ─────────────────────────────────────────────────────────
  Future<List<AppTransaction>> getTransactions({int? limit, int offset = 0}) async {
    String query = 'SELECT * FROM transactions ORDER BY date DESC';
    if (limit != null) {
      query += ' LIMIT $limit OFFSET $offset';
    } else if (offset > 0) {
      query += ' LIMIT -1 OFFSET $offset';
    }
    final rows = await customSelect(query).get();
    return rows.map((r) => AppTransaction.fromMap(r.data)).toList();
  }

  Future<List<AppTransaction>> getTransactionsForAccount(String accountId,
      {int? limit, int offset = 0}) async {
    String query = 'SELECT * FROM transactions WHERE account_id = ? ORDER BY date DESC';
    if (limit != null) {
      query += ' LIMIT $limit OFFSET $offset';
    } else if (offset > 0) {
      query += ' LIMIT -1 OFFSET $offset';
    }
    final rows = await customSelect(query,
        variables: [Variable<String>(accountId)]).get();
    return rows.map((r) => AppTransaction.fromMap(r.data)).toList();
  }

  Future<void> insertTransaction(AppTransaction t) async =>
      insertMap('transactions', t.toMap());

  Future<void> applyTransactionWithBalance(
      AppTransaction t, double balanceDelta) async {
    await transaction(() async {
      await insertTransaction(t);
      if (balanceDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(balanceDelta),
            Variable<String>(t.accountId),
          ],
          updates: {accounts},
        );
      }
    });
  }

  Future<void> updateTransaction(AppTransaction t) async =>
      updateMap('transactions', t.toMap(), 'id', t.id);

  Future<void> deleteTransaction(String id) async {
    await transaction(() async {
      await customUpdate(
          'DELETE FROM transaction_splits WHERE transaction_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM transactions WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  Future<void> applyBalanceDelta(String accountId, double delta) async {
    if (delta == 0) return;
    await customUpdate(
      "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
      variables: [
        Variable<double>(delta),
        Variable<String>(accountId),
      ],
      updates: {accounts},
    );
  }

  Future<void> applyTransactionEdit({
    required AppTransaction updated,
    required String oldAccountId,
    required double oldDelta,
    required String newAccountId,
    required double newDelta,
  }) async {
    await transaction(() async {
      await updateTransaction(updated);
      if (oldAccountId == newAccountId) {
        final netDelta = oldDelta + newDelta;
        if (netDelta != 0) {
          await applyBalanceDelta(oldAccountId, netDelta);
        }
      } else {
        if (oldDelta != 0) {
          await applyBalanceDelta(oldAccountId, oldDelta);
        }
        if (newDelta != 0) {
          await applyBalanceDelta(newAccountId, newDelta);
        }
      }
    });
  }

  Future<void> applyDeleteTransactionWithBalance(
      String id, String accountId, double balanceDelta) async {
    await transaction(() async {
      await deleteTransaction(id);
      if (balanceDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(balanceDelta),
            Variable<String>(accountId),
          ],
          updates: {accounts},
        );
      }
    });
  }

  Future<void> applyTransferWithBalances(
    AppTransaction outTx,
    AppTransaction inTx,
    double fromAccountDelta,
    double toAccountDelta,
  ) async {
    await transaction(() async {
      await insertTransaction(outTx);
      await insertTransaction(inTx);
      if (fromAccountDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(fromAccountDelta),
            Variable<String>(outTx.accountId),
          ],
          updates: {accounts},
        );
      }
      if (toAccountDelta != 0) {
        await customUpdate(
          "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
          variables: [
            Variable<double>(toAccountDelta),
            Variable<String>(inTx.accountId),
          ],
          updates: {accounts},
        );
      }
    });
  }

  Future<void> deleteAccountCascade(String accountId) async {
    await transaction(() async {
      // Clear dangling transfer_group_id on surviving counterpart legs
      await customUpdate(
        '''UPDATE transactions SET transfer_group_id = NULL
           WHERE transfer_group_id IN (
             SELECT transfer_group_id FROM transactions
             WHERE account_id = ? AND transfer_group_id IS NOT NULL
           ) AND account_id != ?''',
        variables: [Variable<String>(accountId), Variable<String>(accountId)],
      );
      // Clear dangling paid_via_account_id on parent bank transactions (e.g. deleted debit card)
      await customUpdate(
        'UPDATE transactions SET paid_via_account_id = NULL WHERE paid_via_account_id = ?',
        variables: [Variable<String>(accountId)],
      );
      await customUpdate(
        'DELETE FROM transaction_splits WHERE transaction_id IN (SELECT id FROM transactions WHERE account_id = ?)',
        variables: [Variable<String>(accountId)],
      );
      await customUpdate(
        'DELETE FROM transactions WHERE account_id = ?',
        variables: [Variable<String>(accountId)],
      );
      await customUpdate(
        'DELETE FROM accounts WHERE id = ?',
        variables: [Variable<String>(accountId)],
      );
    });
  }

  Future<void> restoreAccountSnapshot(
    Account account,
    List<AppTransaction> transactions,
    List<TransactionSplit> splits, {
    Map<String, String> counterpartTransferGroupIds = const {},
    Map<String, String> paidViaParentAccountIds = const {},
  }) async {
    await transaction(() async {
      await insertAccount(account);
      for (final t in transactions) {
        await insertTransaction(t);
      }
      for (final s in splits) {
        await insertMap('transaction_splits', s.toMap());
      }
      for (final entry in counterpartTransferGroupIds.entries) {
        await customUpdate(
          'UPDATE transactions SET transfer_group_id = ? WHERE id = ?',
          variables: [Variable<String>(entry.value), Variable<String>(entry.key)],
        );
      }
      for (final entry in paidViaParentAccountIds.entries) {
        await customUpdate(
          'UPDATE transactions SET paid_via_account_id = ? WHERE id = ?',
          variables: [Variable<String>(entry.value), Variable<String>(entry.key)],
        );
      }
    });
  }

  // ── Certificates ──────────────────────────────────────────────────────────
  Future<List<Certificate>> getCertificates() async {
    final rows = await customSelect(
        'SELECT * FROM certificates ORDER BY start_date DESC').get();
    return rows.map((r) => Certificate.fromMap(r.data)).toList();
  }

  Future<void> insertCertificate(Certificate c) async =>
      insertMap('certificates', c.toMap());

  Future<void> updateCertificate(Certificate c) async =>
      updateMap('certificates', c.toMap(), 'id', c.id);

  Future<void> deleteCertificate(String id) async =>
      deleteRow('certificates', 'id', id);

  // ── Recurring Payments ───────────────────────────────────────────────────
  Future<List<RecurringPayment>> getRecurring() async {
    final rows = await customSelect(
        'SELECT * FROM recurring_payments ORDER BY start_date ASC').get();
    return rows.map((r) => RecurringPayment.fromMap(r.data)).toList();
  }

  Future<void> insertRecurring(RecurringPayment r) async =>
      insertMap('recurring_payments', r.toMap());

  Future<void> updateRecurring(RecurringPayment r) async =>
      updateMap('recurring_payments', r.toMap(), 'id', r.id);

  Future<void> deleteRecurring(String id) async =>
      deleteRow('recurring_payments', 'id', id);

  // ── Wishlist ─────────────────────────────────────────────────────────────
  Future<List<WishlistItem>> getWishlist() async {
    final rows = await customSelect(
        'SELECT * FROM wishlist ORDER BY created_at DESC').get();
    return rows.map((r) => WishlistItem.fromMap(r.data)).toList();
  }

  Future<void> insertWishlist(WishlistItem w) async =>
      insertMap('wishlist', w.toMap());

  Future<void> updateWishlist(WishlistItem w) async =>
      updateMap('wishlist', w.toMap(), 'id', w.id);

  Future<void> deleteWishlist(String id) async =>
      deleteRow('wishlist', 'id', id);

  // ── Lended People ────────────────────────────────────────────────────────
  Future<List<LendedPerson>> getLendedPeople() async {
    final rows = await customSelect(
        'SELECT * FROM lended_people ORDER BY created_at ASC').get();
    return rows.map((r) => LendedPerson.fromMap(r.data)).toList();
  }

  Future<void> insertLendedPerson(LendedPerson p) async =>
      insertMap('lended_people', p.toMap());

  Future<void> updateLendedPerson(LendedPerson p) async =>
      updateMap('lended_people', p.toMap(), 'id', p.id);

  Future<void> deleteLendedPerson(String id) async {
    await transaction(() async {
      await customUpdate(
        'DELETE FROM lended_payments WHERE lended_id IN (SELECT id FROM lended_money WHERE person_id = ?)',
        variables: [Variable<String>(id)],
      );
      await customUpdate('DELETE FROM lended_money WHERE person_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM lended_people WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  // ── Lended Money ─────────────────────────────────────────────────────────
  Future<List<LendedMoney>> getLended() async {
    final rows = await customSelect(
        'SELECT * FROM lended_money ORDER BY date DESC').get();
    return rows.map((r) => LendedMoney.fromMap(r.data)).toList();
  }

  Future<List<LendedMoney>> getLendedForPerson(String personId) async {
    final rows = await customSelect(
        'SELECT * FROM lended_money WHERE person_id = ? ORDER BY date DESC',
        variables: [Variable<String>(personId)]).get();
    return rows.map((r) => LendedMoney.fromMap(r.data)).toList();
  }

  Future<void> insertLended(LendedMoney l) async =>
      insertMap('lended_money', l.toMap());

  Future<void> updateLended(LendedMoney l) async =>
      updateMap('lended_money', l.toMap(), 'id', l.id);

  Future<void> deleteLended(String id) async {
    await transaction(() async {
      await deleteLendedPaymentsFor(id);
      await deleteRow('lended_money', 'id', id);
    });
  }

  Future<void> deleteLendedForPerson(String personId) async {
    await transaction(() async {
      await customUpdate(
        'DELETE FROM lended_payments WHERE lended_id IN (SELECT id FROM lended_money WHERE person_id = ?)',
        variables: [Variable<String>(personId)],
      );
      await deleteRow('lended_money', 'person_id', personId);
    });
  }

  // ── Assets ───────────────────────────────────────────────────────────────
  Future<List<AssetItem>> getAssets() async {
    final rows =
        await customSelect('SELECT * FROM assets ORDER BY created_at ASC').get();
    return rows.map((r) => AssetItem.fromMap(r.data)).toList();
  }

  Future<void> insertAsset(AssetItem a) async => insertMap('assets', a.toMap());

  Future<void> updateAsset(AssetItem a) async =>
      updateMap('assets', a.toMap(), 'id', a.id);

  Future<void> deleteAsset(String id) async => deleteRow('assets', 'id', id);

  // ── Budgets ──────────────────────────────────────────────────────────────
  Future<List<Budget>> getBudgets() async {
    final rows =
        await customSelect('SELECT * FROM budgets ORDER BY created_at ASC').get();
    return rows.map((r) => Budget.fromMap(r.data)).toList();
  }

  Future<void> insertBudget(Budget b) async => insertMap('budgets', b.toMap());

  Future<void> updateBudget(Budget b) async =>
      updateMap('budgets', b.toMap(), 'id', b.id);

  Future<void> deleteBudget(String id) async => deleteRow('budgets', 'id', id);

  // ── Savings Goals ────────────────────────────────────────────────────────
  Future<List<SavingsGoal>> getSavingsGoals() async {
    final rows = await customSelect(
        'SELECT * FROM savings_goals ORDER BY created_at ASC').get();
    return rows.map((r) => SavingsGoal.fromMap(r.data)).toList();
  }

  Future<void> insertSavingsGoal(SavingsGoal g) async =>
      insertMap('savings_goals', g.toMap());

  Future<void> updateSavingsGoal(SavingsGoal g) async =>
      updateMap('savings_goals', g.toMap(), 'id', g.id);

  Future<void> deleteSavingsGoal(String id) async {
    await transaction(() async {
      await customUpdate(
          'DELETE FROM savings_contributions WHERE goal_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM savings_goals WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  // ── Savings Contributions ────────────────────────────────────────────────
  Future<List<SavingsContribution>> getSavingsContributionsFor(
      String goalId) async {
    final rows = await customSelect(
        'SELECT * FROM savings_contributions WHERE goal_id = ? ORDER BY date DESC',
        variables: [Variable<String>(goalId)]).get();
    return rows.map((r) => SavingsContribution.fromMap(r.data)).toList();
  }

  Future<List<SavingsContribution>> getAllSavingsContributions() async {
    final rows = await customSelect(
        'SELECT * FROM savings_contributions ORDER BY date DESC').get();
    return rows.map((r) => SavingsContribution.fromMap(r.data)).toList();
  }

  Future<void> insertSavingsContribution(SavingsContribution c) async =>
      insertMap('savings_contributions', c.toMap());

  // ── Recurring History ────────────────────────────────────────────────────
  Future<List<RecurringHistoryEntry>> getRecurringHistory(
      String recurringId) async {
    final rows = await customSelect(
        'SELECT * FROM recurring_history WHERE recurring_id = ? ORDER BY date DESC',
        variables: [Variable<String>(recurringId)]).get();
    return rows.map((r) => RecurringHistoryEntry.fromMap(r.data)).toList();
  }

  Future<List<RecurringHistoryEntry>> getAllRecurringHistory() async {
    final rows = await customSelect(
        'SELECT * FROM recurring_history ORDER BY date DESC').get();
    return rows.map((r) => RecurringHistoryEntry.fromMap(r.data)).toList();
  }

  Future<int> getRecurringHistoryCount() async {
    final rows =
        await customSelect('SELECT COUNT(*) AS c FROM recurring_history').get();
    return (rows.first.data['c'] as int?) ?? 0;
  }

  Future<void> insertRecurringHistory(RecurringHistoryEntry e) async =>
      insertMap('recurring_history', e.toMap());

  Future<void> deleteRecurringHistoryFor(String recurringId) async =>
      customUpdate('DELETE FROM recurring_history WHERE recurring_id = ?',
          variables: [Variable<String>(recurringId)]);

  Future<void> deleteRecurringHistoryEntry(String id) async =>
      customUpdate('DELETE FROM recurring_history WHERE id = ?',
          variables: [Variable<String>(id)]);

  // ── Loans ────────────────────────────────────────────────────────────────
  Future<List<Loan>> getLoans() async {
    final rows =
        await customSelect('SELECT * FROM loans ORDER BY created_at ASC').get();
    return rows.map((r) => Loan.fromMap(r.data)).toList();
  }

  Future<void> insertLoan(Loan l) async => insertMap('loans', l.toMap());

  Future<void> updateLoan(Loan l) async =>
      updateMap('loans', l.toMap(), 'id', l.id);

  Future<void> deleteLoan(String id) async {
    await transaction(() async {
      await customUpdate('DELETE FROM loan_payments WHERE loan_id = ?',
          variables: [Variable<String>(id)]);
      await customUpdate('DELETE FROM loans WHERE id = ?',
          variables: [Variable<String>(id)]);
    });
  }

  // ── Loan Payments ────────────────────────────────────────────────────────
  Future<List<LoanPayment>> getLoanPayments(String loanId) async {
    final rows = await customSelect(
        'SELECT * FROM loan_payments WHERE loan_id = ? ORDER BY date DESC',
        variables: [Variable<String>(loanId)]).get();
    return rows.map((r) => LoanPayment.fromMap(r.data)).toList();
  }

  Future<List<LoanPayment>> getAllLoanPayments() async {
    final rows = await customSelect(
        'SELECT * FROM loan_payments ORDER BY date DESC').get();
    return rows.map((r) => LoanPayment.fromMap(r.data)).toList();
  }

  Future<void> insertLoanPayment(LoanPayment p) async =>
      insertMap('loan_payments', p.toMap());

  Future<void> deleteLoanPayment(String id) async =>
      deleteRow('loan_payments', 'id', id);

  // ── Transaction Presets ──────────────────────────────────────────────────
  Future<List<TransactionPreset>> getPresets() async {
    final rows = await customSelect(
        'SELECT * FROM transaction_presets ORDER BY order_index ASC, created_at DESC').get();
    return rows.map((r) => TransactionPreset.fromMap(r.data)).toList();
  }

  Future<void> insertPreset(TransactionPreset p) async =>
      insertMap('transaction_presets', p.toMap());

  Future<void> updatePreset(TransactionPreset p) async =>
      updateMap('transaction_presets', p.toMap(), 'id', p.id);

  Future<void> deletePreset(String id) async =>
      deleteRow('transaction_presets', 'id', id);

  // ── Transaction Splits ───────────────────────────────────────────────────
  Future<List<TransactionSplit>> getAllSplits() async {
    final rows = await customSelect('SELECT * FROM transaction_splits').get();
    return rows.map((r) => TransactionSplit.fromMap(r.data)).toList();
  }

  Future<List<TransactionSplit>> getSplitsForTransaction(
      String transactionId) async {
    final rows = await customSelect(
        'SELECT * FROM transaction_splits WHERE transaction_id = ?',
        variables: [Variable<String>(transactionId)]).get();
    return rows.map((r) => TransactionSplit.fromMap(r.data)).toList();
  }

  Future<void> saveTransactionSplits(
      String transactionId, List<TransactionSplit> splits) async {
    await transaction(() async {
      await customUpdate(
          'DELETE FROM transaction_splits WHERE transaction_id = ?',
          variables: [Variable<String>(transactionId)]);
      for (final s in splits) {
        await insertMap('transaction_splits', s.toMap());
      }
    });
  }

  Future<void> deleteSplitsForTransaction(String transactionId) async =>
      deleteRow('transaction_splits', 'transaction_id', transactionId);

  // ── Lended Payments (Partial Repayments, Schema v32) ─────────────────────
  Future<List<LendedPayment>> getAllLendedPayments() async {
    final rows = await customSelect(
            'SELECT * FROM lended_payments ORDER BY date DESC')
        .get();
    return rows.map((r) => LendedPayment.fromMap(r.data)).toList();
  }

  Future<void> insertLendedPayment(LendedPayment p) async =>
      insertMap('lended_payments', p.toMap());

  Future<void> deleteLendedPayment(String id) async =>
      deleteRow('lended_payments', 'id', id);

  Future<void> deleteLendedPaymentsFor(String lendedId) async =>
      deleteRow('lended_payments', 'lended_id', lendedId);

  // ── Invoices Vault (Schema v32) ──────────────────────────────────────────
  Future<List<Invoice>> getInvoices() async {
    final rows = await customSelect(
            'SELECT * FROM invoices ORDER BY purchase_date DESC, created_at DESC')
        .get();
    return rows.map((r) => Invoice.fromMap(r.data)).toList();
  }

  Future<void> insertInvoice(Invoice inv) async =>
      insertMap('invoices', inv.toMap());

  Future<void> updateInvoice(Invoice inv) async =>
      updateMap('invoices', inv.toMap(), 'id', inv.id);

  Future<void> deleteInvoice(String id) async =>
      deleteRow('invoices', 'id', id);

  // ── Net Worth Snapshots ──────────────────────────────────────────────────
  Future<List<NetWorthSnapshot>> getNetWorthSnapshots(
      {DateTime? since, int? limit}) async {
    final dateStr =
        since != null ? DateFormat('yyyy-MM-dd', 'en_US').format(since) : null;
    String query;
    List<Variable> vars = [];
    if (dateStr != null) {
      query =
          'SELECT * FROM net_worth_snapshots WHERE date >= ? ORDER BY date ASC';
      vars.add(Variable<String>(dateStr));
    } else {
      query = 'SELECT * FROM net_worth_snapshots ORDER BY date ASC';
    }
    if (limit != null) {
      query += ' LIMIT $limit';
    }
    final rows = await customSelect(query, variables: vars).get();
    return rows.map((r) => NetWorthSnapshot.fromMap(r.data)).toList();
  }

  Future<NetWorthSnapshot?> getNetWorthSnapshotForDate(String date) async {
    final rows = await customSelect(
        'SELECT * FROM net_worth_snapshots WHERE date = ?',
        variables: [Variable<String>(date)]).get();
    if (rows.isEmpty) return null;
    return NetWorthSnapshot.fromMap(rows.first.data);
  }

  Future<void> insertNetWorthSnapshot(NetWorthSnapshot snap) async =>
      insertMap('net_worth_snapshots', snap.toMap());

  // ── Backup / Export / Import ──────────────────────────────────────────────
  static const List<String> backupTables = [
    'accounts',
    'categories',
    'transactions',
    'recurring_payments',
    'wishlist',
    'lended_people',
    'lended_money',
    'assets',
    'budgets',
    'recurring_history',
    'savings_goals',
    'savings_contributions',
    'loans',
    'loan_payments',
    'transaction_presets',
    'transaction_splits',
    'certificates',
    'net_worth_snapshots',
    'lended_payments',
    'invoices',
  ];

  static const List<String> dependencyOrderTables = [
    'accounts',
    'categories',
    'lended_people',
    'savings_goals',
    'wishlist',
    'loans',
    'certificates',
    'recurring_payments',
    'lended_money',
    'transactions',
    'transaction_splits',
    'transaction_presets',
    'budgets',
    'assets',
    'net_worth_snapshots',
    'recurring_history',
    'savings_contributions',
    'loan_payments',
    'lended_payments',
    'invoices',
  ];

  static int _parseBackupVersion(Map<String, dynamic> rawData) {
    final rawVersion = rawData['version'];
    if (rawVersion is num) return rawVersion.toInt();
    if (rawVersion is String) {
      final parsed = int.tryParse(rawVersion.trim());
      if (parsed != null) return parsed;
    }
    // Missing/null version: avoid triggering destructive pre-v28 fixes
    // (D1/D3/D5) on modern or hand-crafted backup payloads.
    return currentSchemaVersion;
  }

  /// Executes idempotent data-integrity repairs.
  /// Pre-v28 repairs (D1, D3, D5) only run when [fromVersion] < 28 so that
  /// legitimate v28+ states (e.g. positive credit card overpayments) are never
  /// corrupted. Pre-v30 recurring progress sync only runs when [fromVersion] < 30.
  /// When [tablesFilter] is provided (selective restore), repairs only touch
  /// tables included in [tablesFilter].
  Future<void> runDataMigrationDataFixes({
    int? fromVersion,
    Set<String>? tablesFilter,
    bool isSelective = false,
  }) async {
    final effectiveFrom = fromVersion ?? 27;
    bool touches(String table) =>
        tablesFilter == null || tablesFilter.contains(table);

    if (effectiveFrom < 28) {
      if (touches('accounts')) {
        // 1. D5: Move stray debit card balances into an existing non-gold parent bank account
        // and zero the debit card.
        final debitCards = await customSelect(
          "SELECT id, linked_account_id, balance FROM accounts WHERE type = 'debit' AND balance != 0.0",
        ).get();
        for (final card in debitCards) {
          final cardId = card.data['id'] as String;
          final parentId = card.data['linked_account_id'] as String?;
          final bal = (card.data['balance'] as num).toDouble();
          if (parentId != null && parentId.isNotEmpty && bal != 0) {
            final parentRows = await customSelect(
              "SELECT id, type FROM accounts WHERE id = ?",
              variables: [Variable<String>(parentId)],
            ).get();
            if (parentRows.isNotEmpty &&
                parentRows.first.data['type'] != 'gold') {
              await customUpdate(
                "UPDATE accounts SET balance = balance + ? WHERE id = ? AND type != 'gold'",
                variables: [Variable<double>(bal), Variable<String>(parentId)],
              );
              await customUpdate(
                "UPDATE accounts SET balance = 0.0 WHERE id = ?",
                variables: [Variable<String>(cardId)],
              );
            }
          }
        }
      }

      if (touches('transactions')) {
        // 2. D5: Redirect legacy debit card transactions to existing parent bank account,
        // preserving card id in paid_via_account_id.
        await customUpdate('''
          UPDATE transactions
          SET paid_via_account_id = account_id,
              account_id = (SELECT linked_account_id FROM accounts WHERE accounts.id = transactions.account_id)
          WHERE account_id IN (
            SELECT d.id FROM accounts d
            WHERE d.type = 'debit'
              AND d.linked_account_id IS NOT NULL
              AND d.linked_account_id != ''
              AND EXISTS (SELECT 1 FROM accounts p WHERE p.id = d.linked_account_id)
          )
        ''');

        // 3. D1: Pair legacy transfer transactions 1-to-1 with collision-free group IDs.
        final outRows = await customSelect('''
          SELECT id, account_id, amount, date FROM transactions
          WHERE (transfer_group_id IS NULL OR transfer_group_id = '')
            AND (description = 'Transfer out' OR description LIKE '%(Transfer out)')
          ORDER BY date ASC, id ASC
        ''').get();
        final inRows = await customSelect('''
          SELECT id, account_id, amount, date FROM transactions
          WHERE (transfer_group_id IS NULL OR transfer_group_id = '')
            AND (description = 'Transfer in' OR description LIKE '%(Transfer in)')
          ORDER BY date ASC, id ASC
        ''').get();

        final usedInIds = <String>{};
        String minuteKey(Object? rawDate) {
          final s = rawDate?.toString() ?? '';
          return s.length >= 16 ? s.substring(0, 16) : s;
        }

        for (final outRow in outRows) {
          final outId = outRow.data['id'] as String;
          final outAcc = outRow.data['account_id'] as String?;
          final outAmt = (outRow.data['amount'] as num?)?.toDouble();
          final outMin = minuteKey(outRow.data['date']);

          final match = inRows.firstWhereOrNull((inRow) {
            final inId = inRow.data['id'] as String;
            if (usedInIds.contains(inId)) return false;
            final inAcc = inRow.data['account_id'] as String?;
            final inAmt = (inRow.data['amount'] as num?)?.toDouble();
            final inMin = minuteKey(inRow.data['date']);
            return inId != outId &&
                inAcc != outAcc &&
                inAmt == outAmt &&
                inMin == outMin;
          });

          if (match != null) {
            final inId = match.data['id'] as String;
            usedInIds.add(inId);
            final groupId = 'tr_migrated_${outId}_$inId';
            await customUpdate(
              "UPDATE transactions SET transfer_group_id = ?, category_id = 'sys_transfer' WHERE id IN (?, ?)",
              variables: [
                Variable<String>(groupId),
                Variable<String>(outId),
                Variable<String>(inId),
              ],
            );
          } else {
            await customUpdate(
              "UPDATE transactions SET transfer_group_id = ?, category_id = 'sys_transfer' WHERE id = ?",
              variables: [
                Variable<String>('tr_migrated_single_$outId'),
                Variable<String>(outId),
              ],
            );
          }
        }

        for (final inRow in inRows) {
          final inId = inRow.data['id'] as String;
          if (usedInIds.contains(inId)) continue;
          await customUpdate(
            "UPDATE transactions SET transfer_group_id = ?, category_id = 'sys_transfer' WHERE id = ?",
            variables: [
              Variable<String>('tr_migrated_single_$inId'),
              Variable<String>(inId),
            ],
          );
        }
      }

      if (touches('accounts')) {
        // 5. D3: Flip positive credit card balances to negative debt representation
        await customUpdate('''
          UPDATE accounts
          SET balance = -balance
          WHERE type = 'credit' AND balance > 0.0
        ''');
      }
    }

    // 4. D2: Remove orphan recurring_history rows whose parent recurring_payment was deleted.
    // In selective mode, only run when BOTH tables were included in the restore payload so
    // restoring recurring_payments alone never wipes existing history rows.
    final shouldCleanRecurringOrphans = isSelective
        ? (touches('recurring_history') && touches('recurring_payments'))
        : (touches('recurring_history') || touches('recurring_payments'));
    if (shouldCleanRecurringOrphans) {
      await customUpdate('''
        DELETE FROM recurring_history
        WHERE recurring_id NOT IN (SELECT id FROM recurring_payments)
      ''');
    }

    // 6. Ensure system categories exist
    if (touches('categories')) {
      await _insertSystemCategories();
    }

    // 7. Repair any transfer rows whose category_id was overwritten
    if (touches('transactions')) {
      await _repairTransferCategories();
    }

    // 8. Promote any orphan subcategories whose parent category is missing
    // (guard behind column existence because < v28 onUpgrade runs before parent_id is added).
    if (touches('categories') && await _hasColumn('categories', 'parent_id')) {
      await _repairOrphanSubcategories();
    }

    // 9. Sync recurring paid_payments from paid + skipped payment history (pre-v30 backups only)
    if (effectiveFrom < 30 &&
        (touches('recurring_payments') || touches('recurring_history'))) {
      await _syncRecurringProgressFromHistory();
    }
  }

  /// Syncs each recurring payment's [paid_payments] counter from its recorded
  /// 'paid' and 'skipped' entries in [recurring_history].
  Future<void> _syncRecurringProgressFromHistory() async {
    await customUpdate('''
      UPDATE recurring_payments
      SET paid_payments = (
        SELECT COUNT(*)
        FROM recurring_history rh
        WHERE rh.recurring_id = recurring_payments.id
          AND rh.action IN ('paid', 'skipped')
      )
      WHERE EXISTS (
        SELECT 1
        FROM recurring_history rh
        WHERE rh.recurring_id = recurring_payments.id
          AND rh.action IN ('paid', 'skipped')
      )
    ''');
  }

  /// Repairs any transfer transaction (identified by transfer_group_id, type,
  /// or transfer/credit-settlement description) so its category_id is always
  /// 'sys_transfer' and it has a non-empty transfer_group_id.
  Future<void> _repairTransferCategories() async {
    await customUpdate('''
      UPDATE transactions
      SET category_id = 'sys_transfer'
      WHERE (
        (transfer_group_id IS NOT NULL AND transfer_group_id != '')
        OR type = 'transfer'
        OR description = 'Transfer out'
        OR description = 'Transfer in'
        OR description LIKE '%(Transfer out)'
        OR description LIKE '%(Transfer in)'
        OR description LIKE 'Credit card bill payment%'
      )
      AND category_id != 'sys_transfer'
    ''');
    await customUpdate('''
      UPDATE transactions
      SET transfer_group_id = 'tr_repaired_' || id
      WHERE (transfer_group_id IS NULL OR transfer_group_id = '')
        AND (
          category_id = 'sys_transfer'
          OR type = 'transfer'
          OR description = 'Transfer out'
          OR description = 'Transfer in'
          OR description LIKE '%(Transfer out)'
          OR description LIKE '%(Transfer in)'
          OR description LIKE 'Credit card bill payment%'
        )
    ''');
  }

  /// Promotes any subcategory whose parent_id points to a missing or non-root
  /// category so it remains visible and usable after selective restores.
  Future<void> _repairOrphanSubcategories() async {
    await customUpdate('''
      UPDATE categories
      SET parent_id = NULL
      WHERE parent_id IS NOT NULL
        AND parent_id != ''
        AND parent_id NOT IN (
          SELECT id FROM categories WHERE parent_id IS NULL OR parent_id = ''
        )
    ''');
  }

  Future<Map<String, dynamic>> exportAll() => transaction(() async {
    final out = <String, dynamic>{};
    for (final t in backupTables) {
      final rows = await customSelect('SELECT * FROM $t').get();
      out[t] = rows.map((r) => r.data).toList();
    }
    out['version'] = currentSchemaVersion;
    return out;
  });

  Future<Map<String, dynamic>> exportSelective(Set<String> tables) =>
      transaction(() async {
        final out = <String, dynamic>{};
        for (final t in tables) {
          final rows = await customSelect('SELECT * FROM $t').get();
          out[t] = rows.map((r) => r.data).toList();
        }
        out['version'] = currentSchemaVersion;
        out['selective'] = true;
        return out;
      });

  Future<void> importAll(Map<String, dynamic> rawData) async {
    final backupVersion = _parseBackupVersion(rawData);
    final data = _normaliseBackup(rawData);
    await transaction(() async {
      // Unconditionally clear every table in backupTables on full restore so
      // legacy backups missing newer tables never leak pre-restore rows.
      for (final table in backupTables) {
        await customStatement('DELETE FROM $table');
      }

      for (final table in backupTables) {
        if (!data.containsKey(table)) continue;
        final rows = _rows(data, table);
        for (final row in rows) {
          await insertMap(table, row);
        }
      }
      if (_rows(data, 'categories').isEmpty) {
        await _insertDefaultCategories();
      } else {
        await _insertSystemCategories();
        await _repairOrphanSubcategories();
      }
      await runDataMigrationDataFixes(fromVersion: backupVersion);
    });
  }

  Future<void> importSelective(
      Map<String, dynamic> rawData, Set<String> tables) async {
    final backupVersion = _parseBackupVersion(rawData);
    final data = _normaliseBackup(rawData);
    final presentTables = tables.where(data.containsKey).toSet();
    await transaction(() async {
      for (final table in presentTables) {
        await customStatement('DELETE FROM $table');
        final rows = _rows(data, table);
        for (final row in rows) {
          await insertMap(table, row);
        }
      }
      // Always guarantee system categories survive selective category restores (B7)
      // without resurrecting defaults when the backup omitted the categories table.
      if (presentTables.contains('categories')) {
        if (_rows(data, 'categories').isEmpty) {
          await _insertDefaultCategories();
        } else {
          await _insertSystemCategories();
          await _repairOrphanSubcategories();
        }
      }
      await runDataMigrationDataFixes(
        fromVersion: backupVersion,
        tablesFilter: presentTables,
        isSelective: true,
      );
    });
  }

  /// Merges rows from [rawData] into the current database inside a single
  /// transaction. Conflict policy: existing rows (matched by primary key `id`,
  /// and `date` for `net_worth_snapshots`) are kept untouched and skipped; only
  /// truly new rows are inserted. Existing account balances are adjusted via
  /// atomic SQL deltas ONLY for newly inserted transactions targeting accounts
  /// that already existed prior to the merge (newly inserted accounts already
  /// carry their exported balance).
  Future<MergeRestoreResult> mergeBackup(
    Map<String, dynamic> rawData, {
    double Function(AppTransaction tx, Account balanceAccount)?
        resolveBalanceAmount,
  }) async {
    final data = _normaliseBackup(rawData);
    return transaction(() async {
      final insertedByTable = <String, int>{};
      final skippedByTable = <String, int>{};
      final warnings = <String>[];
      final insertedInvoiceIds = <String>{};

      final preExistingAccountRows =
          await customSelect('SELECT * FROM accounts').get();
      final preExistingAccounts = <String, Account>{};
      final allAccounts = <String, Account>{};
      for (final r in preExistingAccountRows) {
        final acc = Account.fromMap(r.data);
        preExistingAccounts[acc.id] = acc;
        allAccounts[acc.id] = acc;
      }

      final existingIds = <String, Set<String>>{};
      for (final table in dependencyOrderTables) {
        final idRows = await customSelect('SELECT id FROM $table').get();
        existingIds[table] = idRows
            .map((r) => r.data['id']?.toString())
            .whereType<String>()
            .toSet();
      }

      final existingSnapshotDates = (await customSelect(
        'SELECT date FROM net_worth_snapshots',
      ).get())
          .map((r) => r.data['date']?.toString())
          .whereType<String>()
          .toSet();

      final newlyInsertedTxs = <AppTransaction>[];
      bool insertedCategories = false;

      for (final table in dependencyOrderTables) {
        if (!data.containsKey(table)) continue;
        final rows = _rows(data, table);
        int inserted = 0;
        int skipped = 0;
        final seenIds = existingIds[table]!;

        for (final row in rows) {
          final id = row['id']?.toString();
          if (id == null || id.isEmpty) {
            skipped++;
            warnings.add('Skipped row in $table with missing id.');
            continue;
          }
          if (seenIds.contains(id)) {
            skipped++;
            continue;
          }
          if (table == 'net_worth_snapshots') {
            final snapDate = row['date']?.toString();
            if (snapDate != null &&
                snapDate.isNotEmpty &&
                existingSnapshotDates.contains(snapDate)) {
              skipped++;
              continue;
            }
            if (snapDate != null && snapDate.isNotEmpty) {
              existingSnapshotDates.add(snapDate);
            }
          }

          await insertMap(table, row);
          seenIds.add(id);
          inserted++;

          if (table == 'accounts') {
            final acc = Account.fromMap(row);
            allAccounts[acc.id] = acc;
          } else if (table == 'categories') {
            insertedCategories = true;
          } else if (table == 'invoices') {
            insertedInvoiceIds.add(id);
          } else if (table == 'transactions') {
            newlyInsertedTxs.add(AppTransaction.fromMap(row));
          }
        }

        if (inserted > 0) insertedByTable[table] = inserted;
        if (skipped > 0) skippedByTable[table] = skipped;
      }

      // Ensure system categories exist and promote any orphan subcategories.
      await _insertSystemCategories();
      if (insertedCategories) {
        await _repairOrphanSubcategories();
      }

      // Apply atomic balance deltas ONLY for newly inserted transactions whose
      // balance-holding account already existed before this merge.
      for (final tx in newlyInsertedTxs) {
        final rawAcc = allAccounts[tx.accountId];
        if (rawAcc == null) {
          warnings.add(
            'Merged transaction ${tx.id} references missing account ${tx.accountId}.',
          );
          continue;
        }
        Account targetAcc = rawAcc;
        if (rawAcc.isDebit &&
            rawAcc.linkedAccountId != null &&
            rawAcc.linkedAccountId!.isNotEmpty) {
          final parent = allAccounts[rawAcc.linkedAccountId!];
          if (parent != null) {
            targetAcc = parent;
          }
        }

        if (!preExistingAccounts.containsKey(targetAcc.id)) {
          continue; // Brand-new account already carries its exported balance.
        }
        if (targetAcc.isGold) {
          continue;
        }

        if (tx.type != 'income' && tx.type != 'expense') {
          warnings.add(
            'Skipped balance delta for transaction ${tx.id} with unsupported type "${tx.type}".',
          );
          continue;
        }

        double magnitude;
        if (resolveBalanceAmount != null) {
          magnitude = resolveBalanceAmount(tx, targetAcc);
        } else {
          final effTxCurrency =
              tx.currency.isNotEmpty ? tx.currency : rawAcc.currency;
          if (effTxCurrency.isNotEmpty &&
              effTxCurrency != targetAcc.currency) {
            warnings.add(
              'Cross-currency transaction ${tx.id} ($effTxCurrency -> ${targetAcc.currency}) merged using raw amount ${tx.amount}.',
            );
          }
          magnitude = tx.amount;
        }
        if (!magnitude.isFinite || magnitude == 0) continue;

        final delta = tx.type == 'income' ? magnitude : -magnitude;
        await applyBalanceDelta(targetAcc.id, delta);
      }

      return MergeRestoreResult(
        insertedByTable: insertedByTable,
        skippedByTable: skippedByTable,
        warnings: warnings,
        insertedInvoiceIds: insertedInvoiceIds,
      );
    });
  }

  static void _ensureDefault(
      Map<String, dynamic> row, String key, Object? defaultVal) {
    if (!row.containsKey(key) || row[key] == null) {
      row[key] = defaultVal;
    }
  }

  static Map<String, dynamic> _normaliseBackup(Map<String, dynamic> rawData) {
    final data = <String, dynamic>{};
    for (final entry in rawData.entries) {
      if (entry.value is List) {
        data[entry.key] = (entry.value as List)
            .map((item) => item is Map ? Map<String, dynamic>.from(item) : item)
            .toList();
      } else {
        data[entry.key] = entry.value;
      }
    }

    final settingsMap =
        rawData['settings'] is Map ? rawData['settings'] as Map : null;
    final fallbackCurrency =
        (settingsMap?['currency'] as String?)?.isNotEmpty == true
            ? settingsMap!['currency'] as String
            : 'EGP';
    final nowIso = DateTime.now().toIso8601String();

    for (final row in _rows(data, 'categories')) {
      _ensureDefault(row, 'icon_code_point', 0);
      _ensureDefault(row, 'order_index', 0);
      row.putIfAbsent('parent_id', () => null);
      _ensureDefault(row, 'exclude_from_totals', 0);
    }

    for (final row in _rows(data, 'recurring_history')) {
      row.putIfAbsent('transaction_id', () => null);
    }

    for (final row in _rows(data, 'transaction_presets')) {
      _ensureDefault(row, 'currency', '');
      _ensureDefault(row, 'note', '');
      _ensureDefault(row, 'icon_code_point', 0);
      _ensureDefault(row, 'order_index', 0);
      _ensureDefault(row, 'created_at', nowIso);
      row.putIfAbsent('to_account_id', () => null);
      row.putIfAbsent('to_amount', () => null);
    }

    for (final row in _rows(data, 'transaction_splits')) {
      _ensureDefault(row, 'note', '');
    }

    for (final row in _rows(data, 'accounts')) {
      _ensureDefault(row, 'exclude_from_total', 0);
      _ensureDefault(row, 'exclude_from_bank_total', 0);
      _ensureDefault(row, 'dont_link_to_card', 0);
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'credit_reminder_enabled', 0);
      _ensureDefault(row, 'credit_reminder_time', '09:00');
      _ensureDefault(row, 'credit_early_reminder_enabled', 0);
      _ensureDefault(row, 'order_index', 0);
      if (!row.containsKey('gold_karat')) row['gold_karat'] = null;
      if (!row.containsKey('gold_grams')) row['gold_grams'] = null;
      if (!row.containsKey('linked_account_id')) {
        row['linked_account_id'] = null;
      }
    }

    for (final row in _rows(data, 'transactions')) {
      _ensureDefault(row, 'note', '');
      _ensureDefault(row, 'currency', '');
      row.putIfAbsent('transfer_group_id', () => null);
      row.putIfAbsent('paid_via_account_id', () => null);
      row.putIfAbsent('certificate_id', () => null);
    }

    for (final row in _rows(data, 'certificates')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'collection_type', 'monthly');
      _ensureDefault(row, 'collection_day', 1);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_time', '09:00');
      _ensureDefault(row, 'reminder_early_enabled', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'is_settled', 0);
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'total_collected_amount', 0.0);
    }

    for (final row in _rows(data, 'recurring_payments')) {
      _ensureDefault(row, 'payment_type', 'expense');
      _ensureDefault(row, 'freq_val', 1);
      _ensureDefault(row, 'freq_unit', 'months');
      _ensureDefault(row, 'paid_payments', 0);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_time', '09:00');
      _ensureDefault(row, 'early_reminder_enabled', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'recurring_type', 'subscription');
      _ensureDefault(row, 'auto_pay_enabled', 0);
      _ensureDefault(row, 'auto_pay_time', '09:00');
      _ensureDefault(row, 'is_paused', 0);
      row.putIfAbsent('to_account_id', () => null);
      row.putIfAbsent('to_amount', () => null);
      if (row.containsKey('freq_unit') && row['freq_unit'] is String) {
        final u = row['freq_unit'] as String;
        const map = {
          'day': 'days',
          'week': 'weeks',
          'month': 'months',
          'year': 'years',
        };
        row['freq_unit'] = map[u] ?? u;
      }
    }

    for (final row in _rows(data, 'wishlist')) {
      _ensureDefault(row, 'is_purchased', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'priority', 'low');
      _ensureDefault(row, 'created_at', nowIso);
      row.putIfAbsent('goal_id', () => null);
    }

    for (final row in _rows(data, 'lended_money')) {
      _ensureDefault(row, 'is_settled', 0);
      _ensureDefault(row, 'notes', '');
      row.putIfAbsent('due_date', () => null);
      row.putIfAbsent('account_id', () => null);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_time', '09:00');
    }

    data.putIfAbsent('lended_people', () => <dynamic>[]);
    final peopleRows = _rows(data, 'lended_people');
    final lendedRows = _rows(data, 'lended_money');
    final needsBackfill =
        lendedRows.isNotEmpty && lendedRows.any((r) => r['person_id'] == null);
    if (needsBackfill) {
      final nameToId = <String, String>{};
      for (final r in peopleRows) {
        final name = (r['name'] as String?)?.trim();
        final id = r['id'] as String?;
        if (name != null && name.isNotEmpty && id != null) {
          nameToId[name] = id;
        }
      }
      var colorIdx = 0;
      const palette = [
        0xFF1E88E5,
        0xFF43A047,
        0xFFE53935,
        0xFFFB8C00,
        0xFF8E24AA,
        0xFF00ACC1,
        0xFF3949AB,
        0xFFD81B60,
      ];
      for (final row in lendedRows) {
        if (row['person_id'] != null) continue;
        final rawName = (row['person_name'] as String?)?.trim();
        final name =
            (rawName != null && rawName.isNotEmpty) ? rawName : 'Unknown';
        var personId = nameToId[name];
        if (personId == null) {
          personId =
              'migrated_${DateTime.now().microsecondsSinceEpoch}_$colorIdx';
          nameToId[name] = personId;
          peopleRows.add({
            'id': personId,
            'name': name,
            'color_value': palette[colorIdx % palette.length],
            'notes': '',
            'created_at': nowIso,
          });
          colorIdx++;
        }
        row['person_id'] = personId;
      }
    }

    for (final row in _rows(data, 'lended_people')) {
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'color_value', 0xFF1E88E5);
      _ensureDefault(row, 'created_at', nowIso);
    }

    final accCurrencyById = <String, String>{
      for (final a in _rows(data, 'accounts'))
        if (a['id'] is String && a['currency'] is String && (a['currency'] as String).isNotEmpty)
          a['id'] as String: a['currency'] as String,
    };

    for (final row in _rows(data, 'lended_money')) {
      final rawCur = row['currency'];
      if (rawCur is! String || rawCur.isEmpty) {
        final accId = row['account_id'] is String
            ? row['account_id'] as String
            : null;
        row['currency'] = (accId != null ? accCurrencyById[accId] : null) ??
            fallbackCurrency;
      }
    }

    for (final row in _rows(data, 'assets')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'created_at', nowIso);
    }

    for (final row in _rows(data, 'budgets')) {
      _ensureDefault(row, 'period', 'monthly');
      _ensureDefault(row, 'created_at', nowIso);
      _ensureDefault(row, 'allow_rollover', 0);
    }

    for (final row in _rows(data, 'savings_goals')) {
      _ensureDefault(row, 'current_amount', 0);
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'is_completed', 0);
      _ensureDefault(row, 'color_value', 0xFF2E7D32);
      _ensureDefault(row, 'created_at', nowIso);
      row.putIfAbsent('wishlist_item_id', () => null);
    }

    for (final row in _rows(data, 'savings_contributions')) {
      _ensureDefault(row, 'note', '');
    }

    for (final row in _rows(data, 'loans')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'reminder_enabled', 0);
      _ensureDefault(row, 'reminder_day', 1);
      _ensureDefault(row, 'reminder_time', '09:00');
      _ensureDefault(row, 'is_settled', 0);
      _ensureDefault(row, 'notes', '');
      _ensureDefault(row, 'created_at', nowIso);
    }

    for (final row in _rows(data, 'loan_payments')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'notes', '');
    }

    for (final row in _rows(data, 'net_worth_snapshots')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
    }

    for (final row in _rows(data, 'lended_payments')) {
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'note', '');
      _ensureDefault(row, 'date', nowIso);
    }

    for (final row in _rows(data, 'invoices')) {
      _ensureDefault(row, 'vendor', '');
      _ensureDefault(row, 'amount', 0.0);
      _ensureDefault(row, 'currency', fallbackCurrency);
      _ensureDefault(row, 'purchase_date', nowIso);
      _ensureDefault(row, 'warranty_reminder_enabled', 0);
      _ensureDefault(row, 'category_tag', '');
      _ensureDefault(row, 'notes', '');
      if (row['file_paths'] is List) {
        row['file_paths'] = jsonEncode(
          (row['file_paths'] as List).map((e) => e.toString()).toList(),
        );
      } else {
        _ensureDefault(row, 'file_paths', '[]');
      }
      _ensureDefault(row, 'mime_type', 'image/jpeg');
      _ensureDefault(row, 'created_at', nowIso);
    }

    // Coerce JSON booleans (true/false) to SQLite integer flags (1/0).
    for (final entry in _intFlagColumns.entries) {
      for (final row in _rows(data, entry.key)) {
        for (final col in entry.value) {
          final v = row[col];
          if (v is bool) {
            row[col] = v ? 1 : 0;
          }
        }
      }
    }
    return data;
  }

  static List<Map<String, dynamic>> _rows(
      Map<String, dynamic> data, String table) {
    final rawList = data[table] as List?;
    if (rawList == null) return <Map<String, dynamic>>[];
    return rawList.whereType<Map<String, dynamic>>().toList();
  }
}
