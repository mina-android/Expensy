// note: Backup & restore center supporting encrypted (.enc) archives, merge/selective/full restore, SAF scheduled auto-backup, and third-party CSV imports.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/backup_screen.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../utils/haptics.dart';
import '../theme/app_theme.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';

/// Shared prerequisite dependency map so both Selective Backup and Selective
/// Restore keep parent tables coupled with dependent child tables.
const Map<String, List<String>> _kBackupGroupDependencies = {
  'transactions': ['accounts', 'categories'],
  'budgets': ['categories'],
  'recurring': ['accounts', 'categories'],
  'certificates': ['accounts'],
  'loans': ['accounts'],
  'lent_money': ['accounts'],
  'wishlist_goals': ['accounts', 'categories'],
};

String _groupDisplayName(AppLocalizations l10n, String groupKey) {
  switch (groupKey) {
    case 'accounts':
      return l10n.backup_accounts;
    case 'transactions':
      return l10n.backup_entityTxSplitsPresets;
    case 'categories':
      return l10n.backup_categories;
    case 'recurring':
      return l10n.backup_entityRecurringHistory;
    case 'loans':
      return l10n.backup_entityLoansPayments;
    case 'lent_money':
      return l10n.backup_entityLentContacts;
    case 'certificates':
      return l10n.certificates_title;
    case 'invoices':
      return l10n.backup_invoicesVault;
    case 'budgets':
      return l10n.backup_budgets;
    case 'assets':
      return l10n.backup_entityAssetsValuables;
    case 'wishlist_goals':
      return l10n.backup_entityWishlistGoals;
    case 'net_worth':
      return l10n.netWorth_title;
    case 'settings':
      return l10n.backup_settings;
    default:
      return groupKey;
  }
}

/// Counts delimiters on the first line outside of double-quoted fields.
String _detectCsvDelimiter(String raw) {
  int comma = 0;
  int semi = 0;
  int tab = 0;
  bool inQuotes = false;
  for (int i = 0; i < raw.length; i++) {
    final ch = raw[i];
    if (ch == '"') {
      if (inQuotes && i + 1 < raw.length && raw[i + 1] == '"') {
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (!inQuotes) {
      if (ch == '\r' || ch == '\n') break;
      if (ch == ',') comma++;
      if (ch == ';') semi++;
      if (ch == '\t') tab++;
    }
  }
  if (semi > comma && semi >= tab) return ';';
  if (tab > comma) return '\t';
  return ',';
}

// ── class BackupScreen ────────────────────────────────────────────────────────
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});
  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

// ── class _BackupScreenState ──────────────────────────────────────────────────
class _BackupScreenState extends State<BackupScreen> {
  bool _backingUp = false;
  bool _restoring = false;
  bool _pickingCsv = false;
  bool _encryptManual = false;
  String? _msg;
  bool _msgOk = true;
  bool _showWhatsIncluded = false;
  Timer? _msgTimer;

  bool get _busy => _backingUp || _restoring || _pickingCsv;

  @override
  void dispose() {
    _msgTimer?.cancel();
    super.dispose();
  }

  void _setMsg(String m, {bool ok = true}) {
    if (!mounted) return;
    setState(() {
      _msg = m;
      _msgOk = ok;
    });
    _msgTimer?.cancel();
    _msgTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() => _msg = null);
      }
    });
  }

  Future<void> _backup() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    String? password;
    if (_encryptManual) {
      final entered = await showCreateBackupPasswordDialog(context);
      if (!mounted || entered == null || entered.isEmpty) return;
      password = entered;
    }
    setState(() {
      _backingUp = true;
      _msg = null;
    });
    try {
      final savedPath = await app.createBackup(
        dialogTitle: l10n.backup_createBackup,
        password: password,
      );
      if (!mounted) return;
      if (savedPath != null) {
        _setMsg(l10n.backup_backupSavedSuccessfully(savedPath));
      }
    } catch (e) {
      if (mounted) _setMsg(l10n.backup_backupFailed(e.toString()), ok: false);
    } finally {
      if (mounted) setState(() => _backingUp = false);
    }
  }

  void _showSelectiveBackupSheet() {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SelectiveBackupSheet(
        onExported: () => _setMsg(l10n.backup_selectiveSaved),
        onError: (err) => _setMsg(l10n.backup_exportFailed(err), ok: false),
      ),
    );
  }

  Future<void> _restore() async {
    if (_busy || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();

    setState(() {
      _restoring = true;
      _msg = null;
    });

    Map<String, dynamic>? backupData;
    try {
      final picked = await app.pickBackupFileBytes();
      if (picked == null || !mounted) return;

      String? password;
      String? retryError;
      while (mounted) {
        try {
          backupData = await app.parseBackupBytesWithPassword(
            picked.bytes,
            picked.name,
            password,
            extension: picked.extension,
          );
          break;
        } on FormatException catch (e) {
          if (e.message == 'NEEDS_PASSWORD') {
            if (!mounted) return;
            final entered = await showBackupPasswordDialog(
              context,
              errorText: retryError,
            );
            if (!mounted || entered == null) return;
            password = entered;
            retryError = null;
            continue;
          }
          if (password != null &&
              e.message == l10n.backup_encWrongPassword) {
            if (!mounted) return;
            final entered = await showBackupPasswordDialog(
              context,
              errorText: l10n.backup_wrongPasswordRetry,
            );
            if (!mounted || entered == null) return;
            password = entered;
            continue;
          }
          if (mounted) _setMsg(l10n.backup_restoreFailed(e.message), ok: false);
          return;
        }
      }
    } catch (_) {
      if (mounted) _setMsg(l10n.backup_restoreFailedCorrupted, ok: false);
      return;
    } finally {
      if (mounted) setState(() => _restoring = false);
    }

    if (backupData == null || !mounted) return;
    final resolved = backupData;
    if (resolved['selective'] == true) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => SelectiveRestoreSheet(
          data: resolved,
          onRestored: () => _setMsg(l10n.backup_selectedRestoredSuccess),
        ),
      );
      return;
    }
    _showRestoreModeSheet(context, app, resolved);
  }

  void _showRestoreModeSheet(
    BuildContext context,
    AppProvider app,
    Map<String, dynamic> data,
  ) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final chevron = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SheetShell(
        showHandle: true,
        title: l10n.backup_chooseRestoreMode,
        subtitle: l10n.backup_chooseRestoreModeDesc,
        children: [
          const SizedBox(height: 4),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: cs.tertiary.withValues(alpha: 0.4)),
            ),
            tileColor: cs.tertiaryContainer.withValues(alpha: 0.25),
            leading: Icon(Icons.merge_type_rounded, color: cs.tertiary, size: 28),
            title: Text(l10n.backup_mergeRestore,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.backup_mergeRestoreDesc),
            trailing: Icon(chevron),
            onTap: () async {
              Navigator.pop(ctx);
              if (!mounted) return;
              setState(() => _restoring = true);
              try {
                final res = await app.mergeBackupData(data);
                if (mounted) {
                  _setMsg(
                    l10n.backup_mergeRestoredSummary(
                      res.totalInserted,
                      res.totalSkipped,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  _setMsg(l10n.backup_restoreFailed(e.toString()), ok: false);
                }
              } finally {
                if (mounted) setState(() => _restoring = false);
              }
            },
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: cs.primary.withValues(alpha: 0.4)),
            ),
            tileColor: cs.primaryContainer.withValues(alpha: 0.25),
            leading: Icon(Icons.checklist_rounded, color: cs.primary, size: 28),
            title: Text(l10n.backup_selectiveRestore,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.backup_selectiveRestoreDesc),
            trailing: Icon(chevron),
            onTap: () {
              Navigator.pop(ctx);
              if (!mounted) return;
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => SelectiveRestoreSheet(
                  data: data,
                  onRestored: () =>
                      _setMsg(l10n.backup_selectedRestoredSuccess),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: cs.error.withValues(alpha: 0.3)),
            ),
            tileColor: cs.errorContainer.withValues(alpha: 0.2),
            leading: Icon(Icons.restore_outlined, color: cs.error, size: 28),
            title: Text(l10n.backup_fullRestore,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.backup_fullRestoreDesc),
            trailing: Icon(chevron),
            onTap: () async {
              Navigator.pop(ctx);
              if (!mounted) return;
              final confirmed = await FintechDialog.show(
                context,
                title: l10n.backup_restoreBackup,
                content: l10n.backup_replaceDataWarning,
                cancelText: l10n.backup_cancel,
                confirmText: l10n.backup_replaceData,
                isDestructive: true,
              );
              if (confirmed == true && mounted) {
                setState(() => _restoring = true);
                try {
                  final originalVersion = await app.restoreBackupData(data);
                  if (mounted) {
                    final vLabel = originalVersion < app.schemaVersion
                        ? l10n.backup_upgradedFrom(
                            originalVersion.toString(),
                            app.schemaVersion.toString(),
                          )
                        : '';
                    _setMsg(l10n.backup_dataRestoredSuccessfully(vLabel));
                  }
                } catch (e) {
                  if (mounted) {
                    _setMsg(l10n.backup_restoreFailed(e.toString()), ok: false);
                  }
                } finally {
                  if (mounted) setState(() => _restoring = false);
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _undoRestore(AppProvider app) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _restoring = true);
    try {
      final ok = await app.undoLastRestore();
      if (mounted && ok) {
        _setMsg(l10n.backup_dataRestoredSuccessfully(''));
      }
    } catch (e) {
      if (mounted) {
        _setMsg(l10n.backup_restoreFailed(e.toString()), ok: false);
      }
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _pickGenericCsv() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _pickingCsv = true;
      _msg = null;
    });
    try {
      final picked = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
      );
      if (picked.isEmpty || !mounted) return;
      final file = picked.first;
      Uint8List bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (_) {
        if (file.path != null) {
          bytes = await File(file.path!).readAsBytes();
        } else {
          rethrow;
        }
      }

      String raw;
      try {
        raw = AppProvider.decodeTextBytes(bytes);
      } on FormatException {
        if (mounted) _setMsg(l10n.backup_csvEncodingHint, ok: false);
        return;
      }

      final delim = _detectCsvDelimiter(raw);
      final parsed = AppProvider.parseCsvRows(raw, delimiter: delim);
      if (parsed.length < 2) {
        if (mounted) _setMsg(l10n.backup_csvNeedsRows, ok: false);
        return;
      }

      final headers = parsed.first.map((h) => h.trim()).toList();
      final dataRows = parsed.skip(1).toList();
      if (!mounted) return;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => _CsvColumnMapSheet(
          fileName: file.name,
          delimiter: delim,
          headers: headers,
          rows: dataRows,
          onImported: (res) {
            _setMsg(
              l10n.backup_csvImportSummary(
                res.imported,
                res.skipped,
                res.duplicates,
              ),
              ok: res.imported > 0,
            );
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        _setMsg(l10n.backup_csvReadFailed(e.toString()), ok: false);
      }
    } finally {
      if (mounted) setState(() => _pickingCsv = false);
    }
  }

  Future<void> _downloadCsvTemplate() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      final path = await context.read<AppProvider>().saveGenericCsvTemplate();
      if (path != null && mounted) {
        _setMsg(l10n.backup_csvTemplateSaved);
      }
    } catch (e) {
      if (mounted) {
        _setMsg(l10n.backup_csvTemplateFailed(e.toString()), ok: false);
      }
    }
  }

  Future<void> _restoreExternal(String source) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    setState(() {
      _restoring = true;
      _msg = null;
    });
    try {
      final success = await app.restoreExternalBackup(source);
      if (mounted && success) {
        final res = app.lastImportResult;
        if (source == 'greenstash' && res != null) {
          _setMsg(
            l10n.backup_greenStashImportedSummary(
              res.imported,
              res.contributions,
            ),
            ok: res.imported > 0 || res.contributions > 0,
          );
        } else if (source == 'trackwallet' && res != null) {
          _setMsg(
            l10n.backup_trackWalletImportedSummary(
              res.imported,
              res.skipped,
              res.duplicates,
            ),
            ok: res.imported > 0,
          );
        } else {
          _setMsg(l10n.backup_dataRestoredSuccessfully(''));
        }
      }
    } on FormatException catch (e) {
      if (mounted) _setMsg(l10n.backup_restoreFailed(e.message), ok: false);
    } catch (_) {
      if (mounted) _setMsg(l10n.backup_restoreFailedCorrupted, ok: false);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  BoxDecoration _cardDecoration(ColorScheme cs, bool isDark) => BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairlineBorderColor(cs)),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    // Live counts for the "what's included" breakdown, synced with all 20
    // backed-up tables plus app settings.
    final counts = [
      _CountRow(Icons.account_balance_wallet_outlined, l10n.backup_accounts,
          app.accounts.length),
      _CountRow(Icons.receipt_long_outlined, l10n.backup_transactions,
          app.transactions.length),
      _CountRow(Icons.call_split_rounded, l10n.split_transactions_title,
          app.splits.length),
      _CountRow(Icons.repeat_rounded, l10n.backup_recurringPayments,
          app.recurring.length),
      _CountRow(Icons.bolt_rounded, l10n.presets_quickLog, app.presets.length),
      _CountRow(Icons.history_rounded, l10n.backup_recurringHistory,
          app.recurringHistoryCount),
      _CountRow(Icons.pie_chart_outline_rounded, l10n.backup_budgets,
          app.budgets.length),
      _CountRow(Icons.savings_outlined, l10n.backup_savingsGoals,
          app.savingsGoals.length),
      _CountRow(Icons.payments_outlined, l10n.backup_savingsContributions,
          app.savingsContributions.length),
      _CountRow(Icons.star_outline_rounded, l10n.backup_wishlist,
          app.wishlist.length),
      _CountRow(Icons.people_alt_outlined, l10n.backup_lentPeople,
          app.lendedPeople.length),
      _CountRow(
          Icons.handshake_outlined, l10n.backup_lentRecords, app.lended.length),
      _CountRow(Icons.payments_outlined, l10n.backup_lentRepayments,
          app.lendedPayments.length),
      _CountRow(
          Icons.inventory_2_outlined, l10n.backup_assets, app.assets.length),
      _CountRow(Icons.card_membership_rounded, l10n.certificates_title,
          app.certificates.length),
      _CountRow(Icons.document_scanner_outlined, l10n.backup_invoicesVault,
          app.invoices.length),
      _CountRow(
          Icons.account_balance_outlined, l10n.backup_loans, app.loans.length),
      _CountRow(Icons.payments_outlined, l10n.backup_loanPayments,
          app.loanPayments.length),
      _CountRow(Icons.label_outline_rounded, l10n.backup_categories,
          app.userCategories.length),
      _CountRow(Icons.account_balance_rounded, l10n.netWorth_title,
          app.netWorthSnapshots.length),
      _CountRow(Icons.settings_outlined, l10n.backup_settings, -1),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.backup_backupRestore,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Persistent Undo Restore Banner ─────────────────────────────
          if (app.canUndoRestore) ...[
            Builder(builder: (context) {
              final accent = warningColor(brightness);
              return Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.14 : 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.history_rounded, color: accent, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.backup_undoAvailableBanner,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _busy ? null : () => _undoRestore(app),
                      child: Text(
                        l10n.backup_undoRestoreBtn,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          // ── Create backup ──────────────────────────────────────────────
          Text(l10n.backup_createBackup,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1,
                  color: cs.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 8),
          Container(
            decoration: _cardDecoration(cs, isDark),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.backup_outlined, color: cs.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.backup_saveAsJson,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                        Text(l10n.backup_exportsAllAppDataToA,
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  secondary: Icon(
                    _encryptManual
                        ? Icons.lock_rounded
                        : Icons.lock_open_rounded,
                    size: 20,
                    color: _encryptManual ? cs.primary : cs.onSurfaceVariant,
                  ),
                  title: Text(
                    l10n.backup_encryptEnc,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  value: _encryptManual,
                  onChanged:
                      _busy ? null : (v) => setState(() => _encryptManual = v),
                ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: _busy ? null : _backup,
                  icon: _backingUp
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: cs.onPrimary))
                      : const Icon(Icons.save_outlined),
                  label: Text(
                      _backingUp ? l10n.backup_saving : l10n.backup_saveBackup),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _showSelectiveBackupSheet,
                  icon: const Icon(Icons.checklist_rounded),
                  label: Text(l10n.backup_selectiveBackupBtn),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),

          // ── Daily Auto Backup ──────────────────────────────────────────
          _AutoBackupSection(parentBusy: _busy),
          const SizedBox(height: 20),

          // ── Restore backup ─────────────────────────────────────────────
          Text(l10n.backup_restoreBackup_,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1,
                  color: cs.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 8),
          Container(
            decoration: _cardDecoration(cs, isDark),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.restore_outlined, color: cs.error),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.backup_loadFromJson,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                        Text(l10n.backup_picksABackupFileAndR,
                            style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cs.errorContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cs.error.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: cs.error, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.backup_thisOverwritesAllCur,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onErrorContainer)),
                            const SizedBox(height: 2),
                            Text(
                              l10n.backup_restoreWarningText,
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onErrorContainer
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _restore,
                  icon: _restoring
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: cs.error))
                      : const Icon(Icons.upload_file_outlined),
                  label: Text(_restoring
                      ? l10n.backup_restoring
                      : l10n.backup_restoreBackupBtn),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: cs.error,
                    side: BorderSide(color: cs.error),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),

          // ── Import from Other Apps ─────────────────────────────────────
          Text(l10n.backup_importFromOtherApps,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1,
                  color: cs.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 8),
          Container(
            decoration: _cardDecoration(cs, isDark),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.download_outlined, color: cs.secondary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.backup_importFromOtherApps,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                        Text(l10n.backup_importDescription,
                            style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _pickGenericCsv,
                  icon: _pickingCsv
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: cs.primary))
                      : const Icon(Icons.table_rows_outlined),
                  label: Text(l10n.backup_importGenericCsv),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed:
                      _busy ? null : () => _restoreExternal('greenstash'),
                  icon: const Icon(Icons.savings),
                  label: Text(l10n.backup_importFromGreenStash),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed:
                      _busy ? null : () => _restoreExternal('trackwallet'),
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: Text(l10n.backup_importFromTrackWallet),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),

          // ── CSV Import Template ────────────────────────────────────────
          Text(l10n.backup_csvTemplateHeader,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1,
                  color: cs.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 8),
          Container(
            decoration: _cardDecoration(cs, isDark),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.description_outlined, color: cs.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.backup_downloadCsvTemplate,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(
                            l10n.backup_csvTemplateDesc,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _downloadCsvTemplate,
                    icon: const Icon(Icons.download_for_offline_outlined),
                    label: Text(l10n.backup_downloadCsvTemplate),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── What's included (collapsible) ─────────────────────────────
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              AppHaptics.tap(context, HapticStrength.selection);
              setState(() => _showWhatsIncluded = !_showWhatsIncluded);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: Row(children: [
                Expanded(
                    child: Text(l10n.backup_whatsIncluded,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            letterSpacing: 1,
                            color: cs.onSurface.withValues(alpha: 0.6)))),
                Text(l10n.backup_everythingAlways,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: cs.primary)),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: _showWhatsIncluded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _showWhatsIncluded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              decoration: _cardDecoration(cs, isDark),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  children: counts
                      .map((r) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(children: [
                              Icon(r.icon,
                                  size: 18,
                                  color: cs.primary.withValues(alpha: 0.8)),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Text(r.label,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13))),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: cs.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  r.count == -1
                                      ? l10n.backup_included
                                      : '${r.count}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: cs.primary),
                                ),
                              ),
                            ]),
                          ))
                      .toList(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.backup_backupDescription,
              style: TextStyle(
                  fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.55)),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
      bottomNavigationBar: _msg != null
          ? SafeArea(
              child: Builder(builder: (context) {
                final accent =
                    _msgOk ? successColor(brightness) : dangerColor(brightness);
                final bg = accent.withValues(alpha: isDark ? 0.15 : 0.12);
                return Container(
                  margin: const EdgeInsets.all(20).copyWith(top: 0),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        _msgOk
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        color: accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _msg!,
                          style: TextStyle(fontSize: 13, color: accent),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            )
          : null,
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _CountRow {
  final IconData icon;
  final String label;

  /// Negative sentinel values render as "included" instead of a raw number.
  final int count;
  const _CountRow(this.icon, this.label, this.count);
}

// ── class _AutoBackupSection ──────────────────────────────────────────────────
class _AutoBackupSection extends StatefulWidget {
  final bool parentBusy;
  const _AutoBackupSection({required this.parentBusy});

  @override
  State<_AutoBackupSection> createState() => _AutoBackupSectionState();
}

class _AutoBackupSectionState extends State<_AutoBackupSection> {
  bool _runningNow = false;
  bool _updating = false;

  Future<void> _toggleAutoBackup(bool val, AppProvider app) async {
    if (_updating || widget.parentBusy) return;
    final l10n = AppLocalizations.of(context)!;
    if (!val) {
      final confirmed = await FintechDialog.show(
        context,
        title: l10n.backup_confirmDisableAutoTitle,
        content: l10n.backup_confirmDisableAutoBody,
        cancelText: l10n.backup_cancel,
        confirmText: l10n.backup_disableAction,
        isDestructive: true,
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _updating = true);
    try {
      await app.setAutoBackupEnabled(val);
    } catch (e) {
      if (mounted) {
        showAppSnackbar(context, l10n.backup_failedError(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _chooseFolder(AppProvider app) async {
    if (_updating || widget.parentBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _updating = true);
    try {
      await app.chooseAutoBackupFolder();
    } catch (e) {
      if (mounted) {
        showAppSnackbar(context, l10n.backup_folderSelectFailed(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _setRetention(int count, AppProvider app) async {
    if (_updating || widget.parentBusy) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      await app.setAutoBackupRetention(count);
    } catch (e) {
      if (mounted) {
        showAppSnackbar(context, l10n.backup_failedError(e.toString()));
      }
    }
  }

  Future<void> _toggleEncryption(AppProvider app) async {
    if (_updating || widget.parentBusy) return;
    final l10n = AppLocalizations.of(context)!;
    if (app.autoBackup.encrypted) {
      final confirmed = await FintechDialog.show(
        context,
        title: l10n.backup_confirmDisableEncTitle,
        content: l10n.backup_confirmDisableEncBody,
        cancelText: l10n.backup_cancel,
        confirmText: l10n.backup_disableAction,
        isDestructive: true,
      );
      if (confirmed != true || !mounted) return;
      setState(() => _updating = true);
      try {
        await app.setAutoBackupEncryption(on: false);
        if (mounted) showAppSnackbar(context, l10n.backup_encryptionDisabled);
      } catch (e) {
        if (mounted) {
          showAppSnackbar(context, l10n.backup_failedError(e.toString()));
        }
      } finally {
        if (mounted) setState(() => _updating = false);
      }
      return;
    }

    final entered = await showCreateBackupPasswordDialog(
      context,
      title: l10n.backup_encryptAutoTitle,
      message: l10n.backup_encryptAutoDesc,
      actionLabel: l10n.backup_setPassword,
    );
    if (entered == null || entered.isEmpty || !mounted) return;
    setState(() => _updating = true);
    try {
      await app.setAutoBackupEncryption(on: true, password: entered);
      if (mounted) showAppSnackbar(context, l10n.backup_encryptionEnabled);
    } catch (e) {
      if (mounted) {
        showAppSnackbar(context, l10n.backup_encryptionFailed(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _runNow(AppProvider app) async {
    if (_runningNow || _updating || widget.parentBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _runningNow = true);
    AppHaptics.tap(context, HapticStrength.medium);
    try {
      final res = await app.runAutoBackupNow();
      if (!mounted) return;
      if (res.success && !res.skipped) {
        showAppSnackbar(context, l10n.backup_autoCreated(res.fileName ?? ''));
      } else if (res.skipped) {
        showAppSnackbar(context, l10n.backup_autoSkipped(res.error ?? ''));
      } else {
        showAppSnackbar(context, l10n.backup_autoFailed(res.error ?? ''));
      }
    } catch (e) {
      if (mounted) {
        showAppSnackbar(context, l10n.backup_failedError(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _runningNow = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final auto = app.autoBackup;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final busy = _runningNow || _updating || app.autoBackupRunning || widget.parentBusy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.backup_automaticBackup,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                letterSpacing: 1,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: hairlineBorderColor(cs)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  secondary: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.tertiary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.schedule_rounded, color: cs.tertiary),
                  ),
                  title: Text(
                    l10n.backup_dailyAutoBackup,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    l10n.backup_nightlySchedule,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: auto.enabled,
                  onChanged: busy
                      ? null
                      : (val) {
                          AppHaptics.tap(context, HapticStrength.light);
                          _toggleAutoBackup(val, app);
                        },
                ),
                if (auto.enabled) ...[
                  const Divider(height: 24),
                  // Destination Folder
                  Row(
                    children: [
                      Icon(
                        Icons.folder_open_rounded,
                        size: 20,
                        color: auto.folderName.isEmpty
                            ? warningColor(brightness)
                            : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          auto.folderName.isNotEmpty
                              ? auto.folderName
                              : l10n.backup_noFolderSelected,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: auto.folderName.isEmpty
                                ? warningColor(brightness)
                                : cs.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: busy ? null : () => _chooseFolder(app),
                        child: Text(l10n.backup_changeFolder),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Retention (Wrap prevents overflow on narrow screens / long translations)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: Text(
                          l10n.backup_keepCopies,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ...[3, 7, 14, 30].map((count) {
                        final isSel = auto.retention == count;
                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: busy
                              ? null
                              : () {
                                  AppHaptics.tap(context, HapticStrength.light);
                                  _setRetention(count, app);
                                },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? cs.primary
                                  : cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSel ? cs.onPrimary : cs.onSurface,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Encryption Row
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      auto.encrypted
                          ? Icons.lock_rounded
                          : Icons.lock_open_rounded,
                      size: 18,
                      color: auto.encrypted ? cs.primary : cs.onSurfaceVariant,
                    ),
                    title: Text(
                      l10n.backup_encryptAes,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    value: auto.encrypted,
                    onChanged: busy ? null : (_) => _toggleEncryption(app),
                  ),
                  // Status & Error
                  if (auto.lastError.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.errorContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: cs.error.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline_rounded,
                              size: 16, color: cs.error),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.backup_failedError(auto.lastError),
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (auto.lastSuccessMs > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.backup_lastSuccess(
                        DateFormat('yyyy-MM-dd HH:mm').format(
                          DateTime.fromMillisecondsSinceEpoch(
                              auto.lastSuccessMs),
                        ),
                        (auto.lastSize / 1024).toStringAsFixed(1),
                      ),
                      style:
                          TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.backup_autoPending,
                      style:
                          TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                  ],
                  if (auto.nextRunMs > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.backup_autoNextRun(
                        DateFormat('yyyy-MM-dd HH:mm').format(
                          DateTime.fromMillisecondsSinceEpoch(auto.nextRunMs),
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  FilledButton.tonalIcon(
                    onPressed: busy ? null : () => _runNow(app),
                    icon: (_runningNow || app.autoBackupRunning)
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text((_runningNow || app.autoBackupRunning)
                        ? l10n.backup_backingUp
                        : l10n.backup_backUpNow),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.backup_androidIdleNote,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.5),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── class _SelectiveBackupSheet ───────────────────────────────────────────────
class _SelectiveBackupSheet extends StatefulWidget {
  final VoidCallback onExported;
  final ValueChanged<String> onError;

  const _SelectiveBackupSheet({
    required this.onExported,
    required this.onError,
  });

  @override
  State<_SelectiveBackupSheet> createState() => _SelectiveBackupSheetState();
}

class _SelectiveBackupSheetState extends State<_SelectiveBackupSheet> {
  final Set<String> _selected = {
    'accounts',
    'transactions',
    'categories',
    'recurring',
    'loans',
    'lent_money',
    'certificates',
    'invoices',
    'budgets',
    'assets',
    'wishlist_goals',
    'net_worth',
    'settings',
  };
  bool _exporting = false;
  bool _encrypt = false;

  void _toggleGroup(String groupKey, bool select) {
    setState(() {
      if (select) {
        _selected.add(groupKey);
        final deps = _kBackupGroupDependencies[groupKey] ?? const [];
        _selected.addAll(deps);
      } else {
        _selected.remove(groupKey);
        for (final entry in _kBackupGroupDependencies.entries) {
          if (entry.value.contains(groupKey)) {
            _selected.remove(entry.key);
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    // Counts aligned with AppProvider.entityGroupTables.
    final entities = [
      (
        'accounts',
        l10n.backup_accounts,
        Icons.account_balance_wallet_outlined,
        app.accounts.length,
      ),
      (
        'transactions',
        l10n.backup_entityTxSplitsPresets,
        Icons.receipt_long_outlined,
        app.transactions.length + app.splits.length + app.presets.length,
      ),
      (
        'categories',
        l10n.backup_categories,
        Icons.label_outline_rounded,
        app.userCategories.length,
      ),
      (
        'recurring',
        l10n.backup_entityRecurringHistory,
        Icons.repeat_rounded,
        app.recurring.length + app.recurringHistoryCount,
      ),
      (
        'loans',
        l10n.backup_entityLoansPayments,
        Icons.account_balance_outlined,
        app.loans.length + app.loanPayments.length,
      ),
      (
        'lent_money',
        l10n.backup_entityLentContacts,
        Icons.handshake_outlined,
        app.lendedPeople.length +
            app.lended.length +
            app.lendedPayments.length,
      ),
      (
        'certificates',
        l10n.certificates_title,
        Icons.card_membership_rounded,
        app.certificates.length,
      ),
      (
        'invoices',
        l10n.backup_invoicesVault,
        Icons.document_scanner_outlined,
        app.invoices.length,
      ),
      (
        'budgets',
        l10n.backup_budgets,
        Icons.pie_chart_outline_rounded,
        app.budgets.length,
      ),
      (
        'assets',
        l10n.backup_entityAssetsValuables,
        Icons.inventory_2_outlined,
        app.assets.length,
      ),
      (
        'wishlist_goals',
        l10n.backup_entityWishlistGoals,
        Icons.star_outline_rounded,
        app.wishlist.length +
            app.savingsGoals.length +
            app.savingsContributions.length,
      ),
      (
        'net_worth',
        l10n.netWorth_title,
        Icons.account_balance_rounded,
        app.netWorthSnapshots.length,
      ),
      ('settings', l10n.backup_settings, Icons.settings_outlined, 1),
    ];

    return SheetShell(
      showHandle: true,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.backup_selectiveBackup,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  if (_selected.length == entities.length) {
                    _selected.clear();
                  } else {
                    _selected.addAll(entities.map((e) => e.$1));
                  }
                });
              },
              child: Text(_selected.length == entities.length
                  ? l10n.backup_deselectAll
                  : l10n.backup_selectAll),
            ),
          ],
        ),
        Text(
          l10n.backup_selectiveBackupDesc,
          style: TextStyle(
            fontSize: 13,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: entities.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, i) {
              final item = entities[i];
              final isChecked = _selected.contains(item.$1);
              return InkWell(
                onTap: () => _toggleGroup(item.$1, !isChecked),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isChecked
                        ? cs.primaryContainer.withValues(alpha: 0.3)
                        : cs.surfaceContainerHigh.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isChecked
                          ? cs.primary.withValues(alpha: 0.4)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.$3,
                        size: 22,
                        color: isChecked
                            ? cs.primary
                            : cs.onSurface.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.$2,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: cs.onSurface.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.$1 == 'settings'
                              ? l10n.backup_included
                              : '${item.$4}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Checkbox(
                        value: isChecked,
                        onChanged: (v) => _toggleGroup(item.$1, v == true),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          dense: true,
          secondary: Icon(
            _encrypt ? Icons.lock_rounded : Icons.lock_open_rounded,
            size: 20,
            color: _encrypt ? cs.primary : cs.onSurfaceVariant,
          ),
          title: Text(
            l10n.backup_encryptEnc,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          value: _encrypt,
          onChanged: _exporting ? null : (v) => setState(() => _encrypt = v),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: (_selected.isEmpty || _exporting)
              ? null
              : () async {
                  String? password;
                  if (_encrypt) {
                    final entered =
                        await showCreateBackupPasswordDialog(context);
                    if (!context.mounted || entered == null || entered.isEmpty) {
                      return;
                    }
                    password = entered;
                  }
                  setState(() => _exporting = true);
                  try {
                    final path = await app.createSelectiveBackup(
                      Set<String>.from(_selected),
                      dialogTitle: l10n.backup_selectiveBackup,
                      password: password,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    if (path != null) {
                      widget.onExported();
                    }
                  } catch (e) {
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    widget.onError(e.toString());
                  } finally {
                    if (mounted) setState(() => _exporting = false);
                  }
                },
          icon: _exporting
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.onPrimary,
                  ),
                )
              : const Icon(Icons.file_upload_outlined),
          label: Text(l10n.backup_exportSelected(_selected.length)),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }
}

// ── class SelectiveRestoreSheet ───────────────────────────────────────────────
/// Public modal sheet for selectively restoring groups from a backup archive.
/// Shared by `BackupScreen` and `OnboardingScreen`.
class SelectiveRestoreSheet extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback onRestored;

  const SelectiveRestoreSheet({
    super.key,
    required this.data,
    required this.onRestored,
  });

  @override
  State<SelectiveRestoreSheet> createState() => _SelectiveRestoreSheetState();
}

class _SelectiveRestoreSheetState extends State<SelectiveRestoreSheet> {
  final Set<String> _selected = {};
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    for (final key in AppProvider.entityGroupTables.keys) {
      if (_countForGroup(key) > 0) {
        _selected.add(key);
      }
    }
  }

  void _toggleGroupSelection(String groupKey, bool select) {
    setState(() {
      if (select) {
        _selected.add(groupKey);
        final deps = _kBackupGroupDependencies[groupKey] ?? const [];
        for (final dep in deps) {
          if (_countForGroup(dep) > 0) {
            _selected.add(dep);
          }
        }
      } else {
        _selected.remove(groupKey);
        for (final entry in _kBackupGroupDependencies.entries) {
          if (entry.value.contains(groupKey)) {
            _selected.remove(entry.key);
          }
        }
      }
    });
  }

  int _countForGroup(String group) {
    if (group == 'settings') {
      return widget.data['settings'] is Map ? 1 : 0;
    }
    int count = 0;
    final tables = AppProvider.entityGroupTables[group] ?? [];
    for (final t in tables) {
      final list = widget.data[t];
      if (list is List) count += list.length;
    }
    return count;
  }

  Set<String> _missingPrerequisites() {
    final missing = <String>{};
    for (final group in _selected) {
      final deps = _kBackupGroupDependencies[group] ?? const [];
      for (final dep in deps) {
        if (_countForGroup(dep) == 0) {
          missing.add(dep);
        }
      }
    }
    return missing;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final warnColor = warningColor(brightness);

    final availableEntities = [
      ('accounts', l10n.backup_accounts, Icons.account_balance_wallet_outlined),
      (
        'transactions',
        l10n.backup_entityTxSplitsPresets,
        Icons.receipt_long_outlined,
      ),
      ('categories', l10n.backup_categories, Icons.label_outline_rounded),
      ('recurring', l10n.backup_entityRecurringHistory, Icons.repeat_rounded),
      (
        'loans',
        l10n.backup_entityLoansPayments,
        Icons.account_balance_outlined,
      ),
      (
        'lent_money',
        l10n.backup_entityLentContacts,
        Icons.handshake_outlined,
      ),
      (
        'certificates',
        l10n.certificates_title,
        Icons.card_membership_rounded,
      ),
      (
        'invoices',
        l10n.backup_invoicesVault,
        Icons.document_scanner_outlined,
      ),
      ('budgets', l10n.backup_budgets, Icons.pie_chart_outline_rounded),
      (
        'assets',
        l10n.backup_entityAssetsValuables,
        Icons.inventory_2_outlined,
      ),
      (
        'wishlist_goals',
        l10n.backup_entityWishlistGoals,
        Icons.star_outline_rounded,
      ),
      ('net_worth', l10n.netWorth_title, Icons.account_balance_rounded),
      ('settings', l10n.backup_settings, Icons.settings_outlined),
    ].where((e) => _countForGroup(e.$1) > 0).toList();

    final missingDeps = _missingPrerequisites();

    return SheetShell(
      showHandle: true,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.backup_selectiveRestore,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            if (availableEntities.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    if (_selected.length == availableEntities.length) {
                      _selected.clear();
                    } else {
                      _selected.addAll(availableEntities.map((e) => e.$1));
                    }
                  });
                },
                child: Text(_selected.length == availableEntities.length
                    ? l10n.backup_deselectAll
                    : l10n.backup_selectAll),
              ),
          ],
        ),
        if (availableEntities.isEmpty) ...[
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: warnColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: warnColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: warnColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.backup_emptyBackupMessage,
                    style: TextStyle(fontSize: 13, color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 20, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.backup_selectiveRestoreNote,
                    style: TextStyle(fontSize: 12, color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
          if (missingDeps.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warnColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: warnColor.withValues(alpha: 0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18, color: warnColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.backup_missingPrereqWarning(
                        missingDeps
                            .map((k) => _groupDisplayName(l10n, k))
                            .join(', '),
                      ),
                      style: TextStyle(fontSize: 12, color: cs.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: availableEntities.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, i) {
                final item = availableEntities[i];
                final count = _countForGroup(item.$1);
                final isChecked = _selected.contains(item.$1);
                return InkWell(
                  onTap: () => _toggleGroupSelection(item.$1, !isChecked),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isChecked
                          ? cs.primaryContainer.withValues(alpha: 0.3)
                          : cs.surfaceContainerHigh.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isChecked
                            ? cs.primary.withValues(alpha: 0.4)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.$3,
                          size: 22,
                          color: isChecked
                              ? cs.primary
                              : cs.onSurface.withValues(alpha: 0.5),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: cs.onSurface.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item.$1 == 'settings'
                                ? l10n.backup_included
                                : l10n.backup_countInBackup(count),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Checkbox(
                          value: isChecked,
                          onChanged: (v) =>
                              _toggleGroupSelection(item.$1, v == true),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: (_selected.isEmpty || _restoring)
              ? null
              : () async {
                  setState(() => _restoring = true);
                  final app = context.read<AppProvider>();
                  try {
                    await app.restoreSelective(
                      widget.data,
                      Set<String>.from(_selected),
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    widget.onRestored();
                  } catch (e) {
                    if (!context.mounted) return;
                    showAppSnackbar(
                        context, l10n.backup_restoreFailed(e.toString()));
                  } finally {
                    if (mounted) setState(() => _restoring = false);
                  }
                },
          icon: _restoring
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.onPrimary,
                  ),
                )
              : const Icon(Icons.restore_page_outlined),
          label: Text(l10n.backup_restoreSelected(_selected.length)),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }
}

// ── class _CsvColumnMapSheet ──────────────────────────────────────────────────
class _CsvColumnMapSheet extends StatefulWidget {
  final String fileName;
  final String delimiter;
  final List<String> headers;
  final List<List<String>> rows;
  final ValueChanged<ImportResult> onImported;

  const _CsvColumnMapSheet({
    required this.fileName,
    required this.delimiter,
    required this.headers,
    required this.rows,
    required this.onImported,
  });

  @override
  State<_CsvColumnMapSheet> createState() => _CsvColumnMapSheetState();
}

class _CsvPreviewStats {
  final int valid;
  final int skipped;
  final int duplicates;
  final List<String> samples;
  const _CsvPreviewStats({
    required this.valid,
    required this.skipped,
    required this.duplicates,
    required this.samples,
  });
}

class _CsvColumnMapSheetState extends State<_CsvColumnMapSheet> {
  int? _dateCol;
  int? _amountCol;
  int? _typeCol;
  int? _descCol;
  int? _accountCol;
  int? _categoryCol;
  int? _subcategoryCol;
  int? _currencyCol;
  int? _noteCol;
  String _dateFormat = 'auto';
  String? _fallbackAccountId;
  bool _importing = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();

    _fallbackAccountId = app.accounts.where((a) => !a.isGold).firstOrNull?.id;

    int? guess(List<String> keys, {Set<int> exclude = const {}}) {
      final normKeys = keys.map((k) => k.trim().toLowerCase()).toList();
      // Pass 1: exact match priority (handles Category vs Subcategory, etc.)
      for (int i = 0; i < widget.headers.length; i++) {
        if (exclude.contains(i)) continue;
        final h = widget.headers[i].trim().toLowerCase();
        if (h.isNotEmpty && normKeys.contains(h)) return i;
      }
      // Pass 2: substring fallback
      for (int i = 0; i < widget.headers.length; i++) {
        if (exclude.contains(i)) continue;
        final h = widget.headers[i].trim().toLowerCase();
        if (h.isNotEmpty && normKeys.any((k) => k.length >= 2 && h.contains(k))) {
          return i;
        }
      }
      return null;
    }

    _dateCol = guess([l10n.export_headerDate, 'date', 'time', 'day']);
    _amountCol = guess(
      [l10n.export_headerAmount, 'amount', 'value', 'sum', 'price', 'total'],
      exclude: {if (_dateCol != null) _dateCol!},
    );
    _typeCol = guess([
      l10n.export_headerType,
      l10n.backup_mapperTypeLabel,
      'type',
      'kind',
      'flow',
      'dr/cr',
    ]);
    _descCol = guess([
      l10n.export_headerDescription,
      'description',
      'desc',
      'title',
      'name',
      'merchant',
      'payee',
    ]);
    _accountCol = guess([
      l10n.export_headerAccount,
      'account',
      'wallet',
      'card',
      'bank',
    ]);
    _subcategoryCol = guess([
      l10n.export_headerSubcategory,
      'subcategory',
      'sub-category',
      'sub_category',
      'subcat',
    ]);
    _categoryCol = guess(
      [l10n.export_headerCategory, 'category', 'cat', 'group'],
      exclude: {if (_subcategoryCol != null) _subcategoryCol!},
    );
    _currencyCol = guess([
      l10n.export_headerCurrency,
      'currency',
      'cur',
      'iso',
    ]);
    _noteCol = guess([
      l10n.export_headerNote,
      'note',
      'memo',
      'comment',
      'remark',
    ]);
  }

  DateTime? _previewParseDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(s);
    if (iso != null) {
      final y = int.tryParse(iso.group(1)!);
      final m = int.tryParse(iso.group(2)!);
      final d = int.tryParse(iso.group(3)!);
      if (y != null && m != null && d != null) {
        final dt = DateTime(y, m, d);
        if (dt.year == y && dt.month == m && dt.day == d) return dt;
      }
      return null;
    }
    final m = RegExp(r'^(\d{1,2})[-/\.](\d{1,2})[-/\.](\d{2,4})').firstMatch(s);
    if (m != null) {
      final a = int.tryParse(m.group(1)!);
      final b = int.tryParse(m.group(2)!);
      var y = int.tryParse(m.group(3)!);
      if (a == null || b == null || y == null) return null;
      if (y < 100) y += 2000;
      int day;
      int month;
      if (_dateFormat == 'mdy') {
        month = a;
        day = b;
      } else if (_dateFormat == 'dmy' || _dateFormat == 'auto') {
        if (a > 12 && b <= 12) {
          day = a;
          month = b;
        } else if (b > 12 && a <= 12) {
          month = a;
          day = b;
        } else {
          day = a;
          month = b;
        }
      } else {
        return null;
      }
      final dt = DateTime(y, month, day);
      if (dt.year == y && dt.month == month && dt.day == day) return dt;
    }
    return DateTime.tryParse(s);
  }

  double? _previewParseAmount(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return null;
    final neg = (s.startsWith('(') && s.endsWith(')')) || s.endsWith('-');
    s = s.replaceAll(RegExp(r'[^\d\.,\-]'), '');
    if (s.endsWith('-')) s = s.substring(0, s.length - 1);
    if (s.isEmpty) return null;
    final lastComma = s.lastIndexOf(',');
    final lastDot = s.lastIndexOf('.');
    if (lastComma != -1 && lastDot != -1) {
      s = lastComma > lastDot
          ? s.replaceAll('.', '').replaceAll(',', '.')
          : s.replaceAll(',', '');
    } else if (lastComma != -1) {
      final after = s.length - lastComma - 1;
      s = (after == 1 || after == 2)
          ? s.replaceAll(',', '.')
          : s.replaceAll(',', '');
    }
    final v = double.tryParse(s);
    if (v == null || !v.isFinite) return null;
    return neg ? -v.abs() : v;
  }

  _CsvPreviewStats _computePreview(AppProvider app) {
    if (_dateCol == null || _amountCol == null || _dateCol == _amountCol) {
      return _CsvPreviewStats(
        valid: 0,
        skipped: widget.rows.length,
        duplicates: 0,
        samples: const [],
      );
    }
    final nonGoldAccounts = app.accounts.where((a) => !a.isGold).toList();
    if (nonGoldAccounts.isEmpty) {
      return _CsvPreviewStats(
        valid: 0,
        skipped: widget.rows.length,
        duplicates: 0,
        samples: const [],
      );
    }
    final fallbackAcc = nonGoldAccounts
            .where((a) => a.id == _fallbackAccountId)
            .firstOrNull ??
        nonGoldAccounts.first;
    final existingFp = <String>{};
    for (final tx in app.transactions) {
      final day =
          '${tx.date.year.toString().padLeft(4, '0')}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}';
      existingFp.add(
        '$day|${tx.amount.toStringAsFixed(2)}|${tx.accountId}|${tx.description.trim().toLowerCase()}',
      );
    }

    int valid = 0;
    int skipped = 0;
    int duplicates = 0;
    final samples = <String>[];
    String cell(List<String> row, int? idx) =>
        (idx != null && idx < row.length) ? row[idx].trim() : '';

    for (final row in widget.rows) {
      final dt = _previewParseDate(cell(row, _dateCol));
      final amt = _previewParseAmount(cell(row, _amountCol));
      if (dt == null || amt == null || amt == 0) {
        skipped++;
        continue;
      }
      final accName = cell(row, _accountCol).toLowerCase();
      final acc = nonGoldAccounts
              .where((a) => a.name.toLowerCase() == accName)
              .firstOrNull ??
          fallbackAcc;
      final balId = app.balanceAccountIdFor(acc.id);
      final desc = cell(row, _descCol);
      final day =
          '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      final fp =
          '$day|${amt.abs().toStringAsFixed(2)}|$balId|${desc.toLowerCase()}';
      if (existingFp.contains(fp)) {
        duplicates++;
        continue;
      }
      existingFp.add(fp);
      valid++;
      if (samples.length < 3) {
        final label = desc.isNotEmpty ? desc : (cell(row, _categoryCol));
        samples.add('$day · ${amt.abs().toStringAsFixed(2)} · $label');
      }
    }
    return _CsvPreviewStats(
      valid: valid,
      skipped: skipped,
      duplicates: duplicates,
      samples: samples,
    );
  }

  Widget _mapper(
    AppLocalizations l10n,
    String label,
    int? value,
    ValueChanged<int?> onChanged, {
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppDropdownFormField<int?>(
        value: value,
        labelText: required ? '$label *' : label,
        items: [
          DropdownMenuItem<int?>(
            value: null,
            child: Text(l10n.backup_mapperSkip),
          ),
          for (int i = 0; i < widget.headers.length; i++)
            DropdownMenuItem<int?>(
              value: i,
              child: Text(widget.headers[i].isEmpty
                  ? l10n.backup_mapperColumn(i + 1)
                  : widget.headers[i]),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final nonGoldAccounts = app.accounts.where((a) => !a.isGold).toList();
    final delimLabel =
        widget.delimiter == '\t' ? l10n.backup_mapperTab : widget.delimiter;
    final preview = _computePreview(app);
    final successAccent = successColor(brightness);
    final warnAccent = warningColor(brightness);
    final hasDuplicateReq =
        _dateCol != null && _amountCol != null && _dateCol == _amountCol;

    return SheetShell(
      showHandle: true,
      title: l10n.backup_mapperTitle,
      subtitle: l10n.backup_mapperSubtitle(
        widget.fileName,
        widget.rows.length,
        delimLabel,
      ),
      children: [
        if (nonGoldAccounts.isEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: warnAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: warnAccent.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 18, color: warnAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.backup_csvNoAccountError,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        if (hasDuplicateReq)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.errorContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.backup_csvDuplicateColError,
              style: TextStyle(fontSize: 12, color: cs.onErrorContainer),
            ),
          ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.45,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                _mapper(
                  l10n,
                  l10n.export_headerDate,
                  _dateCol,
                  (v) => setState(() => _dateCol = v),
                  required: true,
                ),
                _mapper(
                  l10n,
                  l10n.export_headerAmount,
                  _amountCol,
                  (v) => setState(() => _amountCol = v),
                  required: true,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppDropdownFormField<String>(
                    value: _dateFormat,
                    labelText: l10n.backup_csvDateFormat,
                    items: [
                      DropdownMenuItem(
                        value: 'auto',
                        child: Text(l10n.backup_csvDateAuto),
                      ),
                      DropdownMenuItem(
                        value: 'dmy',
                        child: Text(l10n.backup_csvDateDmy),
                      ),
                      DropdownMenuItem(
                        value: 'mdy',
                        child: Text(l10n.backup_csvDateMdy),
                      ),
                      DropdownMenuItem(
                        value: 'ymd',
                        child: Text(l10n.backup_csvDateYmd),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _dateFormat = v);
                    },
                  ),
                ),
                if (nonGoldAccounts.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppDropdownFormField<String>(
                      value: _fallbackAccountId ?? nonGoldAccounts.first.id,
                      labelText: l10n.backup_csvFallbackAccount,
                      items: nonGoldAccounts
                          .map((a) => DropdownMenuItem(
                                value: a.id,
                                child: Text('${a.name} (${a.currency})'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _fallbackAccountId = v);
                      },
                    ),
                  ),
                _mapper(
                  l10n,
                  l10n.backup_mapperTypeLabel,
                  _typeCol,
                  (v) => setState(() => _typeCol = v),
                ),
                _mapper(
                  l10n,
                  l10n.export_headerDescription,
                  _descCol,
                  (v) => setState(() => _descCol = v),
                ),
                _mapper(
                  l10n,
                  l10n.export_headerAccount,
                  _accountCol,
                  (v) => setState(() => _accountCol = v),
                ),
                _mapper(
                  l10n,
                  l10n.export_headerCategory,
                  _categoryCol,
                  (v) => setState(() => _categoryCol = v),
                ),
                _mapper(
                  l10n,
                  l10n.export_headerSubcategory,
                  _subcategoryCol,
                  (v) => setState(() => _subcategoryCol = v),
                ),
                _mapper(
                  l10n,
                  l10n.export_headerCurrency,
                  _currencyCol,
                  (v) => setState(() => _currencyCol = v),
                ),
                _mapper(
                  l10n,
                  l10n.export_headerNote,
                  _noteCol,
                  (v) => setState(() => _noteCol = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHigh.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: hairlineBorderColor(cs)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.backup_csvPreviewHeader(
                  preview.valid,
                  preview.skipped,
                  preview.duplicates,
                ),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
              for (final s in preview.samples)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    s,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: successAccent,
            foregroundColor: onColorFor(successAccent),
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: (_importing || nonGoldAccounts.isEmpty)
              ? null
              : () async {
                  if (_dateCol == null || _amountCol == null) {
                    showAppSnackbar(context, l10n.backup_mapperRequiredError);
                    return;
                  }
                  if (_dateCol == _amountCol) {
                    showAppSnackbar(context, l10n.backup_csvDuplicateColError);
                    return;
                  }
                  setState(() => _importing = true);
                  try {
                    final res = await app.importGenericCsv(
                      rows: widget.rows,
                      dateCol: _dateCol!,
                      amountCol: _amountCol!,
                      typeCol: _typeCol,
                      descCol: _descCol,
                      accountCol: _accountCol,
                      categoryCol: _categoryCol,
                      subcategoryCol: _subcategoryCol,
                      currencyCol: _currencyCol,
                      noteCol: _noteCol,
                      dateFormat: _dateFormat,
                      fallbackAccountId:
                          _fallbackAccountId ?? nonGoldAccounts.first.id,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    widget.onImported(res);
                  } catch (e) {
                    if (context.mounted) {
                      showAppSnackbar(
                        context,
                        l10n.backup_mapperImportFailed(e.toString()),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _importing = false);
                  }
                },
          child: _importing
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: onColorFor(successAccent),
                  ),
                )
              : Text(l10n.backup_mapperImportRows(widget.rows.length)),
        ),
      ],
    );
  }
}
