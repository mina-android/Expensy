// lib/services/backup_validator.dart
// note: Safety validator that inspects backup payloads, generates preview summaries, and detects orphans.

import '../database/app_database.dart';
import '../utils/service_localizations.dart';
import 'backup_builder.dart';
import 'invoice_storage_service.dart';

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

  static const Set<String> _systemCategoryIds = {
    'sys_transfer',
    'sys_investment',
  };

  static List<Map<String, dynamic>> _safeRows(dynamic raw) {
    if (raw is! List) return const [];
    final out = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        out.add(item);
      } else if (item is Map) {
        out.add(Map<String, dynamic>.from(item));
      }
    }
    return out;
  }

  static String? _asNonEmptyString(dynamic val) {
    if (val is String && val.isNotEmpty) return val;
    return null;
  }

  static Set<String> _collectIds(List<Map<String, dynamic>> rows) {
    final ids = <String>{};
    for (final row in rows) {
      final id = _asNonEmptyString(row['id']);
      if (id != null) ids.add(id);
    }
    return ids;
  }

  static bool _isPresentList(Map<String, dynamic> data, String table) =>
      data.containsKey(table) && data[table] is List;

  static RestorePreview _invalid(String message, {int schemaVersion = 0, bool isSelective = false}) =>
      RestorePreview(
        isValid: false,
        schemaVersion: schemaVersion,
        isSelective: isSelective,
        tableCounts: const {},
        warnings: const [],
        orphanCount: 0,
        errorMessage: message,
      );

  /// Inspects a raw decoded backup map and returns a RestorePreview report.
  static RestorePreview validate(Map<String, dynamic> data) {
    final isSelective = data['selective'] == true;

    // Validate schema version safely (reject strings, floats, <= 0, and > current).
    final rawVersion = data['version'];
    int version = 1;
    if (rawVersion != null) {
      if (rawVersion is! num) {
        return _invalid(
          'Invalid backup file: schema version must be a number.',
          isSelective: isSelective,
        );
      }
      if (!rawVersion.isFinite || rawVersion is double && rawVersion % 1 != 0) {
        return _invalid(
          'Invalid backup file: schema version must be an integer.',
          isSelective: isSelective,
        );
      }
      version = rawVersion.toInt();
      if (version <= 0) {
        return _invalid(
          'Invalid backup file: schema version must be positive (got $version).',
          schemaVersion: version,
          isSelective: isSelective,
        );
      }
      if (version > currentSchemaVersion) {
        return _invalid(
          ServiceLocalizations.current
              .backup_valNewerVersion(version, currentSchemaVersion),
          schemaVersion: version,
          isSelective: isSelective,
        );
      }
    }

    final exportedAt = data['exported_at'] is String
        ? data['exported_at'] as String
        : null;
    final tableCounts = <String, int>{};
    final warnings = <String>[];
    int orphanCount = 0;

    for (final table in knownTables) {
      if (!data.containsKey(table) || data[table] == null) continue;
      final value = data[table];
      if (value is! List) {
        return _invalid(
          'Invalid backup file: table "$table" must be a list.',
          schemaVersion: version,
          isSelective: isSelective,
        );
      }
      tableCounts[table] = value.length;
    }

    final hasAnyDataTable = tableCounts.isNotEmpty;
    if (data['settings'] is Map) {
      tableCounts['settings'] = 1;
    } else if (data.containsKey('settings') && data['settings'] != null) {
      warnings.add('Backup "settings" section is malformed and will be ignored.');
    }

    Map<dynamic, dynamic>? invoiceFilesMap;
    if (data['_invoice_files_bytes'] is Map) {
      invoiceFilesMap = data['_invoice_files_bytes'] as Map;
      tableCounts['invoice_files'] = invoiceFilesMap.length;
    } else if (data['invoice_files'] is Map) {
      invoiceFilesMap = data['invoice_files'] as Map;
      tableCounts['invoice_files'] = invoiceFilesMap.length;
    }

    // Reject empty / metadata-only non-selective payloads so a corrupt stub
    // can never wipe all 20 DB tables on Full Restore.
    if (!isSelective && !hasAnyDataTable) {
      return _invalid(
        'Invalid backup file: no data tables found for full restore.',
        schemaVersion: version,
        isSelective: false,
      );
    }

    if (!isSelective) {
      if (!tableCounts.containsKey('accounts')) {
        warnings.add('Backup is missing the "accounts" table.');
      }
      if (!tableCounts.containsKey('transactions')) {
        warnings.add('Backup is missing the "transactions" table.');
      }
    }

    // Helper for checking child -> parent foreign keys without falsely flagging
    // mass orphans when the parent table is absent/null in selective backups.
    void checkParentFk({
      required String childTable,
      required String parentTable,
      required List<String> fkColumns,
      required String Function(int count) warningBuilder,
      Set<String> ignoreValues = const {},
      bool checkMissingParent = false,
      bool incrementOrphans = true,
    }) {
      if (!_isPresentList(data, childTable)) return;
      final children = _safeRows(data[childTable]);
      if (children.isEmpty) return;
      if (!_isPresentList(data, parentTable)) {
        if (checkMissingParent && isSelective) {
          warnings.add(
            'Selective backup includes "$childTable" without prerequisite table "$parentTable".',
          );
        }
        return;
      }
      final parentIds = _collectIds(_safeRows(data[parentTable]));
      int missing = 0;
      for (final row in children) {
        bool rowHasMissing = false;
        for (final col in fkColumns) {
          final fk = _asNonEmptyString(row[col]);
          if (fk == null || ignoreValues.contains(fk)) continue;
          if (!parentIds.contains(fk)) {
            rowHasMissing = true;
            break;
          }
        }
        if (rowHasMissing) missing++;
      }
      if (missing > 0) {
        if (incrementOrphans) orphanCount += missing;
        warnings.add(warningBuilder(missing));
      }
    }

    // Core orphan checks (preserving existing localized warning strings).
    checkParentFk(
      childTable: 'lended_payments',
      parentTable: 'lended_money',
      fkColumns: const ['lended_id'],
      warningBuilder: ServiceLocalizations.current.backup_valOrphanPayments,
      checkMissingParent: true,
    );
    checkParentFk(
      childTable: 'lended_money',
      parentTable: 'lended_people',
      fkColumns: const ['person_id'],
      warningBuilder: (n) => '$n lended record(s) reference missing people.',
      checkMissingParent: true,
    );
    checkParentFk(
      childTable: 'transaction_splits',
      parentTable: 'transactions',
      fkColumns: const ['transaction_id'],
      warningBuilder: ServiceLocalizations.current.backup_valOrphanSplits,
      checkMissingParent: true,
    );
    checkParentFk(
      childTable: 'recurring_history',
      parentTable: 'recurring_payments',
      fkColumns: const ['recurring_id'],
      warningBuilder: ServiceLocalizations.current.backup_valOrphanHistory,
      checkMissingParent: true,
    );
    checkParentFk(
      childTable: 'recurring_history',
      parentTable: 'transactions',
      fkColumns: const ['transaction_id'],
      warningBuilder: (n) =>
          '$n recurring history entry(ies) reference missing transactions.',
    );
    checkParentFk(
      childTable: 'loan_payments',
      parentTable: 'loans',
      fkColumns: const ['loan_id'],
      warningBuilder: (n) => '$n loan payment(s) reference missing loans.',
      checkMissingParent: true,
    );
    checkParentFk(
      childTable: 'savings_contributions',
      parentTable: 'savings_goals',
      fkColumns: const ['goal_id'],
      warningBuilder: (n) =>
          '$n savings contribution(s) reference missing savings goals.',
      checkMissingParent: true,
    );

    // Account reference checks (consistent non-empty FK semantics + transfer to_account_id).
    checkParentFk(
      childTable: 'transactions',
      parentTable: 'accounts',
      fkColumns: const ['account_id', 'to_account_id'],
      warningBuilder: ServiceLocalizations.current.backup_valMissingTxAccounts,
    );
    checkParentFk(
      childTable: 'recurring_payments',
      parentTable: 'accounts',
      fkColumns: const ['account_id', 'to_account_id'],
      warningBuilder: ServiceLocalizations.current.backup_valMissingRecAccounts,
    );
    checkParentFk(
      childTable: 'transaction_presets',
      parentTable: 'accounts',
      fkColumns: const ['account_id', 'to_account_id'],
      warningBuilder:
          ServiceLocalizations.current.backup_valMissingPresetAccounts,
    );
    checkParentFk(
      childTable: 'certificates',
      parentTable: 'accounts',
      fkColumns: const ['account_id'],
      warningBuilder: (n) => '$n certificate(s) reference missing accounts.',
    );

    // Category reference checks (ignore system categories).
    checkParentFk(
      childTable: 'transactions',
      parentTable: 'categories',
      fkColumns: const ['category_id'],
      ignoreValues: _systemCategoryIds,
      warningBuilder: (n) => '$n transaction(s) reference missing categories.',
    );
    checkParentFk(
      childTable: 'budgets',
      parentTable: 'categories',
      fkColumns: const ['category_id'],
      ignoreValues: _systemCategoryIds,
      warningBuilder: (n) => '$n budget(s) reference missing categories.',
    );
    checkParentFk(
      childTable: 'recurring_payments',
      parentTable: 'categories',
      fkColumns: const ['category_id'],
      ignoreValues: _systemCategoryIds,
      warningBuilder: (n) =>
          '$n recurring payment(s) reference missing categories.',
    );

    // Check subcategory parent references, nesting depth > 1, and cycles.
    if (_isPresentList(data, 'categories')) {
      final cats = _safeRows(data['categories']);
      final catById = <String, Map<String, dynamic>>{};
      for (final c in cats) {
        final id = _asNonEmptyString(c['id']);
        if (id != null) catById[id] = c;
      }
      int orphanSubs = 0;
      int deepOrCyclicSubs = 0;
      for (final c in cats) {
        final pid = _asNonEmptyString(c['parent_id']);
        if (pid == null) continue;
        final parent = catById[pid];
        if (parent == null) {
          orphanSubs++;
          continue;
        }
        final selfId = _asNonEmptyString(c['id']);
        final grandParentId = _asNonEmptyString(parent['parent_id']);
        if (pid == selfId || grandParentId != null) {
          deepOrCyclicSubs++;
        }
      }
      if (orphanSubs > 0) {
        orphanCount += orphanSubs;
        warnings.add(
          ServiceLocalizations.current.backup_valOrphanSubcategories(orphanSubs),
        );
      }
      if (deepOrCyclicSubs > 0) {
        warnings.add(
          '$deepOrCyclicSubs subcategory(ies) have invalid nesting depth or cycles.',
        );
      }
    }

    // Check referenced invoice attachment files.
    if (_isPresentList(data, 'invoices')) {
      final invoices = _safeRows(data['invoices']);
      final availableFiles = invoiceFilesMap != null
          ? invoiceFilesMap.keys
              .map((k) => InvoiceStorageService.normalizeRelativePath(k.toString()))
              .toSet()
          : const <String>{};
      int missingFiles = 0;
      int totalReferenced = 0;
      for (final inv in invoices) {
        for (final rawPath in BackupBuilder.decodeInvoiceFilePaths(inv['file_paths'])) {
          totalReferenced++;
          final norm = InvoiceStorageService.normalizeRelativePath(rawPath);
          if (invoiceFilesMap == null || !availableFiles.contains(norm)) {
            missingFiles++;
          }
        }
      }
      if (totalReferenced > 0 && missingFiles > 0) {
        warnings.add(
          '$missingFiles of $totalReferenced referenced invoice attachment(s) are missing from this backup.',
        );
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
