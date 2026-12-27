import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import 'loans_screen.dart';

class LoanDetailScreen extends StatefulWidget {
  final Loan loan;
  const LoanDetailScreen({super.key, required this.loan});

  @override
  State<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends State<LoanDetailScreen> {
  late Loan _loan;

  @override
  void initState() {
    super.initState();
    _loan = widget.loan;
  }

  void _openLogPaymentSheet(BuildContext context, double remaining) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LogPaymentSheet(loan: _loan, remaining: remaining),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final successCol = successColor(brightness);
    final dangerCol = dangerColor(brightness);
    final hideBalance = app.settings.hideBalance;

    // Refresh local loan reference in case it was edited
    _loan = app.loans.firstWhere((l) => l.id == _loan.id, orElse: () => _loan);

    final payments = app.loanPaymentsFor(_loan.id);
    final totalPaid = payments.fold<double>(0.0, (s, p) => s + p.amount);
    final remaining = (_loan.totalPayable - totalPaid).clamp(0.0, double.infinity);
    final progress = _loan.totalPayable > 0
        ? (totalPaid / _loan.totalPayable).clamp(0.0, 1.0)
        : 0.0;
    final cur = _loan.currency;
    final bottomPad = 110.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(_loan.name),
        actions: [
          IconButton(
            tooltip: l10n.loans_editLoan,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => LoanSheet(existing: _loan),
              );
            },
          ),
          IconButton(
            tooltip: l10n.loans_deleteLoan,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDeleteConfirm(
                context,
                _loan.name,
                l10n.loans_confirmDeleteLoan,
              );
              if (!ok || !context.mounted) return;
              final msg = l10n.common_itemDeleted(_loan.name);
              final undo = await app.deleteLoanWithUndo(_loan.id);
              if (context.mounted) {
                Navigator.pop(context);
                showAppSnackbar(context, msg, onUndo: undo);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Summary Card
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: hairlineBorderColor(cs)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.loans_remaining,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        if (_loan.isSettled)
                          StatusBadge(
                            label: l10n.loans_settled.toUpperCase(),
                            color: successCol,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatAmountMasked(remaining, cur, hideBalance),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: remaining > 0 ? cs.primary : successCol,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${l10n.loans_paid}: ${formatAmountMasked(totalPaid, cur, hideBalance)}',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressCard(
                      value: progress,
                      color: _loan.isSettled ? successCol : cs.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Loan Metadata Stats Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: hairlineBorderColor(cs)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.loans_principal,
                            formatAmountMasked(
                                _loan.principal, cur, hideBalance),
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.loans_interestRate,
                            _loan.interestRate != null && _loan.interestRate! > 0
                                ? '${_loan.interestRate}%'
                                : '0%',
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: DetailStatCell(
                            l10n.loans_duration,
                            l10n.loans_durationMonths(_loan.durationMonths),
                          ),
                        ),
                        Expanded(
                          child: DetailStatCell(
                            l10n.loans_totalPayable,
                            formatAmountMasked(
                                _loan.totalPayable, cur, hideBalance),
                          ),
                        ),
                      ],
                    ),
                    if (_loan.accountId != null) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        children: [
                          Expanded(
                            child: DetailStatCell(
                              l10n.recurring_linkedAccount,
                              app.accountById(_loan.accountId!)?.name ??
                                  l10n.recurring_deletedAccount,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_loan.notes.trim().isNotEmpty) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.loans_notes,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _loan.notes,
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

          // Payment History Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: [
                Text(
                  l10n.loans_paymentHistory,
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

          // Payment History List
          Expanded(
            child: payments.isEmpty
                ? Center(
                    child: Text(
                      l10n.loans_noPayments,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(14, 4, 14, bottomPad),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final p = payments[index];
                      final acc = p.accountId != null
                          ? app.accountById(p.accountId!)
                          : null;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainer
                              .withValues(alpha: isDark ? 0.35 : 0.55),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: hairlineBorderColor(cs)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Dismissible(
                            key: Key(p.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: AlignmentDirectional.centerEnd,
                              padding:
                                  const EdgeInsetsDirectional.only(end: 20),
                              decoration: BoxDecoration(
                                color: dangerCol,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.delete,
                                color: onColorFor(dangerCol),
                              ),
                            ),
                            confirmDismiss: (dir) => showDeleteConfirm(
                              context,
                              formatAmount(p.amount, p.currency),
                              l10n.loans_confirmDeletePayment,
                            ),
                            onDismissed: (dir) async {
                              final undo =
                                  await app.deleteLoanPaymentWithUndo(p.id);
                              if (context.mounted) {
                                showAppSnackbar(
                                  context,
                                  l10n.loans_paymentDeleted,
                                  onUndo: undo,
                                );
                              }
                            },
                            child: ListTile(
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: cs.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  p.amount > 0
                                      ? Icons.payment
                                      : Icons.skip_next_rounded,
                                  color: p.amount > 0
                                      ? cs.primary
                                      : skipWarningColor(brightness),
                                  size: 18,
                                ),
                              ),
                              title: Text(
                                p.amount > 0
                                    ? formatAmountMasked(
                                        p.amount, p.currency, hideBalance)
                                    : l10n.loans_skippedEntry,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              subtitle: Text(
                                [
                                  formatAppDate(p.date),
                                  if (acc != null) acc.name,
                                  if (p.notes.trim().isNotEmpty) p.notes
                                ].join('  ·  '),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: !_loan.isSettled
          ? FintechExtendedFab(
              onPressed: () => _openLogPaymentSheet(context, remaining),
              icon: Icons.add_rounded,
              label: l10n.loans_logPayment,
            )
          : null,
    );
  }
}

class _LogPaymentSheet extends StatefulWidget {
  final Loan loan;
  final double remaining;
  const _LogPaymentSheet({required this.loan, required this.remaining});

  @override
  State<_LogPaymentSheet> createState() => _LogPaymentSheetState();
}

class _LogPaymentSheetState extends State<_LogPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  late double _amount;
  String? _accountId;
  String _notes = '';

  @override
  void initState() {
    super.initState();
    _amount = widget.remaining > 0
        ? math.min(widget.loan.monthlyPayment, widget.remaining)
        : widget.loan.monthlyPayment;
    _accountId = widget.loan.accountId;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final warningCol = warningColor(Theme.of(context).brightness);
    final accountsList = app.spendableAccounts;
    final isOverpayment =
        widget.remaining > 0 && _amount > widget.remaining + 0.01;

    return Form(
      key: _formKey,
      child: SheetShell(
        showHandle: true,
        title: l10n.loans_logPayment,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Amount Form Field
              TextFormField(
                initialValue: _amount.toStringAsFixed(2),
                decoration: InputDecoration(
                  labelText: l10n.loans_amount,
                  suffixText: widget.loan.currency,
                  isDense: true,
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.error_required;
                  }
                  final num = double.tryParse(val);
                  if (num == null || num <= 0) return l10n.common_invalid;
                  return null;
                },
                onChanged: (val) =>
                    setState(() => _amount = double.tryParse(val) ?? 0.0),
              ),
              if (isOverpayment) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: warningCol.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: warningCol.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          size: 16, color: warningCol),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.loans_overpaymentWarning(
                            formatAmount(widget.remaining, widget.loan.currency),
                          ),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: warningCol,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Account Picker
              Text(
                l10n.loans_account,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              AccountCardPicker(
                accounts: accountsList,
                selectedId: _accountId,
                allowNone: true,
                onSelected: (id) => setState(() => _accountId = id),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                decoration: InputDecoration(
                  labelText: l10n.loans_notes,
                ),
                maxLines: 2,
                onChanged: (val) => setState(() => _notes = val),
              ),
              const SizedBox(height: 20),

              // Log Button
              FilledButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final msg = l10n.loans_loggedPayment(
                    formatAmount(_amount, widget.loan.currency),
                  );

                  try {
                    await app.payLoanInstallment(
                      widget.loan,
                      amount: _amount,
                      accountId: _accountId,
                      notes: _notes,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                      showAppSnackbar(context, msg);
                    }
                  } on RatesUnavailableException catch (e) {
                    if (context.mounted) {
                      showAppSnackbar(context, e.message);
                    }
                  }
                },
                child: Text(l10n.loans_logPayment),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
