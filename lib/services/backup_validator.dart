// lib/services/backup_validator.dart
// note: Safety validator that inspects backup payloads, generates preview summaries, and detects orphans.

import '../database/app_database.dart';

class RestorePreview {
  final bool isValid;
  final int schemaVersion;
  final bool isSelective;
  final Map<String, int> tableCounts;
  final List<String> warnings;
  final int orphanCount;
  final String? exportedAt;
  final String? errorMessage;

  const RestorePreview({
    required this.isValid,
    required this.schemaVersion,
    required this.isSelective,
    required this.tableCounts,
    required this.warnings,
    required this.orphanCount,
    this.exportedAt,
    this.errorMessage,
  });
}

class BackupValidator {
  static const int currentSchemaVersion = AppDatabase.currentSchemaVersion;

  static const Set<String> knownTables = {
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
  };

  /// Inspects a raw decoded backup map and returns a RestorePreview report.
  static RestorePreview validate(Map<String, dynamic> data) {
    final version = (data['version'] as num?)?.toInt() ?? 1;
    if (version > currentSchemaVersion) {
      return RestorePreview(
        isValid: false,
        schemaVersion: version,
        isSelective: false,
        tableCounts: {},
        warnings: [],
        orphanCount: 0,
        errorMessage: 'Backup version $version is newer than current app version ($currentSchemaVersion).',
      );
    }

    final isSelective = data['selective'] == true;
    final exportedAt = data['exported_at'] as String?;
    final tableCounts = <String, int>{};
    final warnings = <String>[];
    int orphanCount = 0;

    for (final table in knownTables) {
      if (data.containsKey(table) && data[table] is List) {
        final list = data[table] as List;
        tableCounts[table] = list.length;
      }
    }
    if (data['settings'] is Map) {
      tableCounts['settings'] = 1;
    }
    if (data['_invoice_files_bytes'] is Map) {
      tableCounts['invoice_files'] =
          (data['_invoice_files_bytes'] as Map).length;
    } else if (data['invoice_files'] is Map) {
      tableCounts['invoice_files'] = (data['invoice_files'] as Map).length;
    }

    // Check orphan lended_payments
    if (data.containsKey('lended_payments') && data.containsKey('lended_money')) {
      final lendedIds = (data['lended_money'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map((l) => l['id'] as String?)
              .whereType<String>()
              .toSet() ??
          <String>{};
      final pays =
          (data['lended_payments'] as List?)?.whereType<Map<String, dynamic>>() ?? [];
      int orphanPays = 0;
      for (final pay in pays) {
        final lid = pay['lended_id'] as String?;
        if (lid != null && !lendedIds.contains(lid)) {
          orphanPays++;
        }
      }
      if (orphanPays > 0) {
        orphanCount += orphanPays;
        warnings.add('Found $orphanPays partial repayment records without a parent lent/borrowed entry.');
      }
    }

    // Check orphan transaction splits
    if (data.containsKey('transaction_splits') && data.containsKey('transactions')) {
      final txIds = (data['transactions'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map((t) => t['id'] as String?)
              .whereType<String>()
              .toSet() ??
          <String>{};
      final splits = (data['transaction_splits'] as List?)?.whereType<Map<String, dynamic>>() ?? [];
      int orphanSplits = 0;
      for (final s in splits) {
        final txId = s['transaction_id'] as String?;
        if (txId != null && !txIds.contains(txId)) {
          orphanSplits++;
        }
      }
      if (orphanSplits > 0) {
        orphanCount += orphanSplits;
        warnings.add('Found $orphanSplits transaction splits without a parent transaction.');
      }
    }

    // Check orphan recurring history
    if (data.containsKey('recurring_history') && data.containsKey('recurring_payments')) {
      final recIds = (data['recurring_payments'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map((r) => r['id'] as String?)
              .whereType<String>()
              .toSet() ??
          <String>{};
      final history = (data['recurring_history'] as List?)?.whereType<Map<String, dynamic>>() ?? [];
      int orphanHistory = 0;
      for (final h in history) {
        final recId = h['recurring_id'] as String?;
        if (recId != null && !recIds.contains(recId)) {
          orphanHistory++;
        }
      }
      if (orphanHistory > 0) {
        orphanCount += orphanHistory;
        warnings.add('Found $orphanHistory recurring history records without a parent recurring payment.');
      }
    }

    // Check account references in transactions, recurring_payments, and transaction_presets
    if (data.containsKey('accounts')) {
      final accIds = (data['accounts'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map((a) => a['id'] as String?)
              .whereType<String>()
              .toSet() ??
          <String>{};
      if (data.containsKey('transactions')) {
        final txs = (data['transactions'] as List?)
                ?.whereType<Map<String, dynamic>>() ??
            [];
        int missingAccTxs = 0;
        for (final t in txs) {
          final accId = t['account_id'] as String?;
          if (accId != null && !accIds.contains(accId)) {
            missingAccTxs++;
          }
        }
        if (missingAccTxs > 0) {
          warnings.add(
              '$missingAccTxs transactions reference accounts not in this backup.');
        }
      }

      if (data.containsKey('recurring_payments')) {
        final recs = (data['recurring_payments'] as List?)?.whereType<Map<String, dynamic>>() ?? [];
        int missingRecAcc = 0;
        for (final r in recs) {
          final accId = r['account_id'] as String?;
          final toAccId = r['to_account_id'] as String?;
          if ((accId != null && accId.isNotEmpty && !accIds.contains(accId)) ||
              (toAccId != null && toAccId.isNotEmpty && !accIds.contains(toAccId))) {
            missingRecAcc++;
          }
        }
        if (missingRecAcc > 0) {
          warnings.add('$missingRecAcc recurring rules reference accounts not in this backup.');
        }
      }

      if (data.containsKey('transaction_presets')) {
        final presets = (data['transaction_presets'] as List?)?.whereType<Map<String, dynamic>>() ?? [];
        int missingPresetAcc = 0;
        for (final p in presets) {
          final accId = p['account_id'] as String?;
          final toAccId = p['to_account_id'] as String?;
          if ((accId != null && accId.isNotEmpty && !accIds.contains(accId)) ||
              (toAccId != null && toAccId.isNotEmpty && !accIds.contains(toAccId))) {
            missingPresetAcc++;
          }
        }
        if (missingPresetAcc > 0) {
          warnings.add('$missingPresetAcc presets reference accounts not in this backup.');
        }
      }
    }

    // Check subcategory parent references
    if (data.containsKey('categories')) {
      final cats = (data['categories'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
      final catIds = cats.map((c) => c['id'] as String?).whereType<String>().toSet();
      int orphanSubs = 0;
      for (final c in cats) {
        final pid = c['parent_id'] as String?;
        if (pid != null && pid.isNotEmpty && !catIds.contains(pid)) {
          orphanSubs++;
        }
      }
      if (orphanSubs > 0) {
        warnings.add('$orphanSubs subcategories reference a missing parent category and will be promoted on restore.');
      }
    }

    return RestorePreview(
      isValid: true,
      schemaVersion: version,
      isSelective: isSelective,
      tableCounts: tableCounts,
      warnings: warnings,
      orphanCount: orphanCount,
      exportedAt: exportedAt,
    );
  }
}
