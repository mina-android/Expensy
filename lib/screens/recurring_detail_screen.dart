// lib/screens/recurring_detail_screen.dart
// note: Detail screen for a recurring payment or subscription displaying schedule metadata, payment history, and manual pay/skip controls.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../l10n/app_localizations.dart';
import '../widgets/shared_widgets.dart';
import '../utils/snackbar.dart';
import '../theme/app_theme.dart';
import '../widgets/installment_completed_dialog.dart';
import 'recurring_screen.dart'; // To access openRecurringSheet

// ── class RecurringDetailScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for RecurringDetailScreen.
class RecurringDetailScreen extends StatefulWidget {
  final RecurringPayment recurring;
  final String Function(double) fmt;
  const RecurringDetailScreen({super.key, required this.recurring, required this.fmt});

  @override
  State<RecurringDetailScreen> createState() => _RecurringDetailScreenState();
}

// ── class _RecurringDetailScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _RecurringDetailScreenState.
class _RecurringDetailScreenState extends State<RecurringDetailScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;
  List<RecurringHistoryEntry>? _history;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    _loadHistory();
  }

  // Helper method `_loadHistory`: handles user action or computes derived UI state.
  Future<void> _loadHistory() async {
    final h = await context.read<AppProvider>().getHistoryFor(widget.recurring.id);
    if (mounted) setState(() => _history = h);
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    
    // Attempt to find the up-to-date recurring payment in case it was edited
    final r = app.recurring.firstWhere(
      (x) => x.id == widget.recurring.id,
      orElse: () => widget.recurring,
    );

    final cat = app.categoryById(r.categoryId);
    final acc = app.accountById(r.accountId);
    final toAcc =
        r.toAccountId != null ? app.accountById(r.toAccountId!) : null;
    final nativeCur = acc?.currency ?? app.settings.currency;
    String nativeFmt(double v) => formatAmount(v, nativeCur);
    final catColor =
        r.isTransfer ? cs.primary : (cat != null ? Color(cat.colorValue) : cs.primary);
    final total = r.totalPayments;
    final progress = (total != null && total > 0)
        ? (r.paidPayments / total).clamp(0.0, 1.0)
        : null;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextDay = DateTime(r.nextDate.year, r.nextDate.month, r.nextDate.day);
    final days = nextDay.difference(today).inDays;
    final overdue = !r.isEnded && !r.isInstallmentEnded && days < 0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final upcoming = r.upcomingPaymentDates;

    // Render Scaffold layout container.
    return Scaffold(
      appBar: AppBar(
        title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              openRecurringSheet(context, existing: r);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  icon: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: cs.error.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.delete_outline_rounded,
                        color: cs.error, size: 26),
                  ),
                  title:
                      Text(l10n.recurring_del, textAlign: TextAlign.center),
                  content: Text(l10n.recurring_confirmDelete,
                      textAlign: TextAlign.center),
                  actionsAlignment: MainAxisAlignment.center,
                  actions: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(46),
                              side: BorderSide(
                                  color: cs.outlineVariant
                                      .withValues(alpha: 0.6)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => Navigator.pop(c),
                            child: Text(l10n.shared_widgets_cancel),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.error,
                              foregroundColor: cs.onError,
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final deletedMsg = l10n.common_itemDeleted(r.name);
                              Navigator.pop(c); // close dialog
                              final undo =
                                  await app.deleteRecurringWithUndo(r.id);
                              if (context.mounted) {
                                Navigator.pop(context); // close screen
                                showAppSnackbar(
                                  context,
                                  deletedMsg,
                                  onUndo: undo,
                                );
                              } else {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(deletedMsg),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: undo,
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Text(l10n.shared_widgets_delete_),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Header Summary Card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.5 : 0.7),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.recurring_paymentDetails,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (r.isEnded || r.isInstallmentEnded)
                              ? kSuccessColor.withValues(alpha: 0.12)
                              : (overdue
                                  ? kDangerColor.withValues(alpha: 0.12)
                                  : kSuccessColor.withValues(alpha: 0.12)),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: (r.isEnded || r.isInstallmentEnded)
                                ? kSuccessColor.withValues(alpha: 0.25)
                                : (overdue
                                    ? kDangerColor.withValues(alpha: 0.25)
                                    : kSuccessColor.withValues(alpha: 0.25)),
                          ),
                        ),
                        child: Text(
                          (r.isEnded || r.isInstallmentEnded)
                              ? 'COMPLETED'
                              : (overdue
                                  ? l10n.recurring_overdue.toUpperCase()
                                  : (days == 0
                                      ? l10n.recurring_dueToday.toUpperCase()
                                      : l10n.recurring_dueInDays(days.toString()).toUpperCase())),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: (r.isEnded || r.isInstallmentEnded)
                                ? kSuccessColor
                                : (overdue
                                    ? kDangerColor
                                    : kSuccessColor),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${nativeFmt(r.amount)} · ${r.localizedFrequencyLabel(l10n)}',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (total != null && total > 0) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.recurring_paidPayments(r.paidPayments.toString(), total.toString()),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                        Text(
                          '${(progress! * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressCard(
                      value: progress,
                      color: catColor,
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          // Recurring Metadata Stats Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (r.isTransfer) ...[
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_fromAccount,
                              acc?.name ?? l10n.recurring_deletedAccount,
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_toAccount,
                              toAcc?.name ?? l10n.recurring_deletedAccount,
                            ),
                          ),
                        ] else ...[
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_linkedAccount,
                              acc?.name ?? l10n.recurring_deletedAccount,
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_category,
                              app.categoryDisplayName(
                                r.categoryId,
                                fallback: l10n.common_none,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (r.isTransfer && r.toAmount != null && toAcc != null) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        children: [
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_targetAmount(toAcc.currency),
                              formatAmount(r.toAmount!, toAcc.currency),
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_category,
                              l10n.recurring_transfer,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_frequency,
                            r.localizedFrequencyLabel(l10n),
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_type,
                            r.isTransfer
                                ? l10n.recurring_transferCaps
                                : (r.paymentType == 'income'
                                    ? l10n.recurring_income
                                    : l10n.recurring_expense.toUpperCase()),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_startDate,
                            DateFormat('MMM dd, yyyy').format(r.startDate),
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_nextDueDate,
                            DateFormat('MMM dd, yyyy').format(r.nextDate),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_autoPay,
                            r.autoPayEnabled
                                ? l10n.common_enabledAt(r.autoPayTime)
                                : l10n.common_disabled,
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.recurring_reminder,
                            r.reminderEnabled
                                ? l10n.common_enabledAt(r.reminderTime)
                                : l10n.common_disabled,
                          ),
                        ),
                      ],
                    ),
                    if (r.endDate != null) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        children: [
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_endDate,
                              DateFormat('MMM dd, yyyy').format(r.endDate!),
                            ),
                          ),
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_totalValue,
                              nativeFmt(r.totalAmount),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (r.notes.trim().isNotEmpty) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.recurring_notes,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r.notes,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Quick Pay / Skip action bar for ongoing subscriptions (no endDate)
          if (r.endDate == null && !r.isEnded && !r.isInstallmentEnded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        foregroundColor: skipWarningColor(Theme.of(context).brightness),
                        side: BorderSide(
                          color: skipWarningColor(Theme.of(context).brightness)
                              .withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.skip_next_rounded, size: 18),
                      label: Text(l10n.recurring_skipBtn),
                      onPressed: () async {
                        final res = await app.skipNextRecurring(r);
                        if (!context.mounted) return;
                        showAppSnackbar(
                          context,
                          l10n.recurring_paymentSkipped,
                          onUndo: res.undo == null
                              ? null
                              : () async {
                                  await res.undo!();
                                  await _loadHistory();
                                },
                        );
                        await _loadHistory();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                      label: Text(l10n.recurring_pay),
                      onPressed: () async {
                        try {
                          await app.markRecurringPaid(r);
                          await _loadHistory();
                        } on RatesUnavailableException catch (e) {
                          if (context.mounted) {
                            showAppSnackbar(context, e.message);
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),

          // Upcoming Payments Section (Installment Schedule)
          if (r.endDate != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recurring_upcomingPayments,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface.withValues(alpha: 0.6),
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (upcoming.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.recurring_remainingCount(upcoming.length),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (upcoming.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
                    ),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline_rounded,
                            size: 18, color: kSuccessColor),
                        const SizedBox(width: 8),
                        Text(
                          l10n.recurring_allInstallmentsCompleted,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    for (int i = 0; i < upcoming.length; i++)
                      _UpcomingRow(
                        index: i,
                        dueDate: upcoming[i],
                        recurring: r,
                        fmt: nativeFmt,
                        isFirst: i == 0,
                        onPay: () async {
                          try {
                            final celebration = await app.markRecurringPaid(r);
                            if (celebration != null && context.mounted) {
                              await InstallmentCompletedDialog.show(context, celebration);
                              if (context.mounted) Navigator.pop(context);
                              return;
                            }
                            await _loadHistory();
                          } on RatesUnavailableException catch (e) {
                            if (context.mounted) {
                              showAppSnackbar(context, e.message);
                            }
                          }
                        },
                        onSkip: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              icon: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: skipWarningColor(Theme.of(context).brightness).withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.skip_next_rounded,
                                    color: skipWarningColor(Theme.of(context).brightness), size: 26),
                              ),
                              title: Text(l10n.recurring_skipNextPayment, textAlign: TextAlign.center),
                              content: Text(
                                l10n.recurring_nextDate(DateFormat('d MMM yyyy').format(r.calcNextDate())),
                                textAlign: TextAlign.center,
                              ),
                              actionsAlignment: MainAxisAlignment.center,
                              actions: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size.fromHeight(46),
                                          side: BorderSide(
                                              color: cs.outlineVariant.withValues(alpha: 0.6)),
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(14)),
                                        ),
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: Text(l10n.recurring_cancel),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: skipWarningColor(Theme.of(context).brightness),
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size.fromHeight(46),
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(14)),
                                        ),
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: Text(l10n.recurring_skip),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                          if (ok == true && context.mounted) {
                            final res = await app.skipNextRecurring(r);
                            if (!context.mounted) return;
                            if (res.celebration != null) {
                              await InstallmentCompletedDialog.show(
                                  context, res.celebration!);
                              if (context.mounted) Navigator.pop(context);
                              return;
                            }
                            showAppSnackbar(
                              context,
                              l10n.recurring_paymentSkipped,
                              onUndo: res.undo == null
                                  ? null
                                  : () async {
                                      await res.undo!();
                                      await _loadHistory();
                                    },
                            );
                            await _loadHistory();
                          }
                        },
                      ),
                  ],
                ),
              ),
          ],

          // Payment History Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Row(
              children: [
                Text(
                  l10n.recurring_paymentHistory,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface.withValues(alpha: 0.6),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          if (_history == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_history!.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  l10n.recurring_noHistoryYet,
                  style: TextStyle(
                    fontSize: 14,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  for (int i = 0; i < _history!.length; i++)
                    _HistoryRow(
                      entry: _history![i],
                      canUndoSkip: i == 0 && _history![i].action == 'skipped',
                      onUndoSkip: () async {
                        await app.undoSkippedRecurring(r, _history![i]);
                        await _loadHistory();
                        if (context.mounted) {
                          showAppSnackbar(context, 'Skipped payment restored.');
                        }
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── class _UpcomingRow ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _UpcomingRow.
class _UpcomingRow extends StatelessWidget {
  final int index;
  final DateTime dueDate;
  final RecurringPayment recurring;
  final String Function(double) fmt;
  final bool isFirst;
  final VoidCallback onPay;
  final VoidCallback onSkip;

  const _UpcomingRow({
    required this.index,
    required this.dueDate,
    required this.recurring,
    required this.fmt,
    required this.isFirst,
    required this.onPay,
    required this.onSkip,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final installmentNum = recurring.paidPayments + index + 1;
    final total = recurring.totalPayments;
    final installmentLabel = total != null && total > 0
        ? l10n.recurring_installmentOf(installmentNum, total)
        : '#$installmentNum';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final days = dueDay.difference(today).inDays;
    final overdue = days < 0;

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isFirst
            ? (overdue
                ? kDangerColor.withValues(alpha: isDark ? 0.08 : 0.04)
                : cs.primary.withValues(alpha: isDark ? 0.08 : 0.04))
            : cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFirst
              ? (overdue
                  ? kDangerColor.withValues(alpha: 0.35)
                  : cs.primary.withValues(alpha: 0.35))
              : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05)),
          width: isFirst ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isFirst
                        ? (overdue
                            ? kDangerColor.withValues(alpha: 0.15)
                            : cs.primary.withValues(alpha: 0.15))
                        : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '#$installmentNum',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isFirst
                            ? (overdue ? kDangerColor : cs.primary)
                            : cs.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            DateFormat('MMM dd, yyyy').format(dueDate),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          if (isFirst) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: overdue
                                    ? kDangerColor.withValues(alpha: 0.12)
                                    : kSuccessColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                overdue
                                    ? l10n.recurring_overdue
                                    : (days == 0
                                        ? l10n.recurring_dueToday
                                        : l10n.recurring_dueInDays(days.toString())),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: overdue
                                      ? kDangerColor
                                      : kSuccessColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        installmentLabel,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  fmt(recurring.amount),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
            if (isFirst) ...[
              const SizedBox(height: 10),
              Divider(
                height: 1,
                thickness: 0.5,
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: const Size(0, 34),
                      side: BorderSide(
                        color: skipWarningColor(Theme.of(context).brightness).withValues(alpha: 0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(Icons.skip_next_rounded, size: 16, color: skipWarningColor(Theme.of(context).brightness)),
                    label: Text(
                      l10n.recurring_skip,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: skipWarningColor(Theme.of(context).brightness),
                      ),
                    ),
                    onPressed: onSkip,
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      minimumSize: const Size(0, 34),
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                    label: Text(
                      l10n.recurring_pay,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: onPay,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── class _HistoryRow ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _HistoryRow.
class _HistoryRow extends StatelessWidget {
  final RecurringHistoryEntry entry;
  final bool canUndoSkip;
  final VoidCallback? onUndoSkip;
  const _HistoryRow({
    required this.entry,
    this.canUndoSkip = false,
    this.onUndoSkip,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPaid = entry.action == 'paid';
    final color = isPaid ? kSuccessColor : skipWarningColor(Theme.of(context).brightness);

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isPaid ? Icons.check_rounded : Icons.skip_next_rounded,
            size: 18,
            color: color,
          ),
        ),
        title: Text(
          isPaid ? l10n.recurring_paymentPaid : l10n.recurring_paymentSkipped,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        subtitle: Text(
          DateFormat('MMM dd, yyyy · HH:mm').format(entry.date),
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canUndoSkip && onUndoSkip != null)
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: onUndoSkip,
                child: const Text(
                  'Undo',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            Text(
              formatAmount(entry.amount, entry.currency),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
