import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/notification_core.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../utils/notification_permissions.dart';
import 'loan_detail_screen.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  static void _openSheet(BuildContext context, {Loan? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => LoanSheet(existing: existing),
    );
  }

  Color _barColor(double pct, Brightness b) {
    if (pct >= 0.8) return successColor(b);
    if (pct >= 0.4) return warningColor(b);
    return dangerColor(b);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final loanAccent = loanAccentColor(brightness);
    final hideBalance = app.settings.hideBalance;
    final cur = app.settings.currency;

    final activeLoans = app.loans.where((l) => !l.isSettled).toList();
    final settledLoans = app.loans.where((l) => l.isSettled).toList();

    // Flatten into a single lazy ListView.builder model:
    // items are either Loan or null (settled section header).
    final entries = <({Loan? loan, bool isSettled})>[
      for (final l in activeLoans) (loan: l, isSettled: false),
      if (settledLoans.isNotEmpty) (loan: null, isSettled: true),
      for (final l in settledLoans) (loan: l, isSettled: true),
    ];

    final bottomPad = 110.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.loans_title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          if (app.loans.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 8),
              child: Row(
                children: [
                  FintechSummaryChip(
                    label: l10n.loans_outstandingDebt,
                    value: formatAmountMasked(
                      app.totalOutstandingLoanDebt,
                      cur,
                      hideBalance,
                    ),
                    color: loanAccent,
                  ),
                  const SizedBox(width: 8),
                  FintechSummaryChip(
                    label: l10n.loans_monthlyObligation,
                    value: formatAmountMasked(
                      app.totalMonthlyLoanObligation,
                      cur,
                      hideBalance,
                    ),
                    color: cs.primary,
                  ),
                ],
              ),
            ),
          Expanded(
            child: app.loans.isEmpty
                ? EmptyState(
                    icon: Icons.account_balance_outlined,
                    message: l10n.loans_noLoans,
                    subMessage: l10n.loans_noLoansSub,
                  )
                : ListView.builder(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(14, 6, 14, bottomPad),
                    itemCount: entries.length,
                    itemBuilder: (ctx, i) {
                      final entry = entries[i];
                      final l = entry.loan;
                      if (l == null) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 4),
                          child: Text(
                            l10n.loans_settled,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface.withValues(alpha: 0.4),
                              letterSpacing: 0.5,
                            ),
                          ),
                        );
                      }
                      final payments = app.loanPaymentsFor(l.id);
                      final paidCount =
                          payments.where((p) => p.amount > 0).length;
                      final paidSum =
                          payments.fold<double>(0.0, (s, p) => s + p.amount);
                      final remaining =
                          (l.totalPayable - paidSum).clamp(0.0, double.infinity);
                      final progress = l.totalPayable > 0
                          ? (paidSum / l.totalPayable).clamp(0.0, 1.0)
                          : 0.0;

                      final card = _LoanCard(
                        loan: l,
                        app: app,
                        paidCount: paidCount,
                        remaining: remaining,
                        progress: progress,
                        hideBalance: hideBalance,
                        barColor: entry.isSettled
                            ? successColor(brightness)
                            : _barColor(progress, brightness),
                        onTap: () => Navigator.push(
                          context,
                          ExpensyRoute(
                              builder: (_) => LoanDetailScreen(loan: l)),
                        ),
                        onLongPress: () => _openSheet(context, existing: l),
                      );
                      return entry.isSettled
                          ? Opacity(opacity: 0.6, child: card)
                          : card;
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FintechFab(
        tooltip: l10n.loans_addLoan,
        color: loanAccent,
        onPressed: () => _openSheet(context),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Loan loan;
  final AppProvider app;
  final int paidCount;
  final double remaining;
  final double progress;
  final bool hideBalance;
  final Color barColor;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _LoanCard({
    required this.loan,
    required this.app,
    required this.paidCount,
    required this.remaining,
    required this.progress,
    required this.hideBalance,
    required this.barColor,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final cur = loan.currency;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loan.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatAppDate(loan.startDate)} - ${formatAppDate(loan.endDate)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatAmountMasked(
                            loan.monthlyPayment,
                            cur,
                            hideBalance,
                          ),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 15),
                        ),
                        Text(
                          l10n.loans_monthlyPayment,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressCard(value: progress, color: barColor),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.recurring_paidPayments(
                          paidCount.toString(),
                          loan.durationMonths.toString(),
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${l10n.loans_remaining}: ${formatAmountMasked(remaining, cur, hideBalance)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: remaining > 0
                              ? cs.primary
                              : successColor(brightness),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (!loan.isSettled) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1, thickness: 0.5),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (loan.reminderEnabled)
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.notifications_active_outlined,
                                  size: 12, color: cs.primary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  l10n.loans_dueDayTime(
                                    loan.reminderDay,
                                    loan.reminderTime,
                                  ),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: cs.primary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ActionPill(
                            icon: Icons.skip_next_outlined,
                            label: l10n.recurring_skipBtn,
                            color: skipWarningColor(brightness),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            onTap: () async {
                              final ok = await FintechDialog.show(
                                context,
                                title: l10n.recurring_skipNextPayment,
                                content: l10n.loans_skipInstallment,
                                cancelText: l10n.recurring_cancel,
                                confirmText: l10n.recurring_skip,
                              );
                              if (ok == true && context.mounted) {
                                await app.skipLoanInstallment(loan);
                                if (context.mounted) {
                                  showAppSnackbar(
                                      context, l10n.loans_skippedInstallment);
                                }
                              }
                            },
                          ),
                          const SizedBox(width: 6),
                          ActionPill(
                            icon: Icons.check_circle_outline,
                            label: l10n.recurring_pay,
                            color: cs.primary,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            onTap: () async {
                              try {
                                await app.payLoanInstallment(loan);
                                if (context.mounted) {
                                  showAppSnackbar(
                                    context,
                                    l10n.loans_loggedPayment(
                                      formatAmount(loan.monthlyPayment, cur),
                                    ),
                                  );
                                }
                              } on RatesUnavailableException catch (e) {
                                if (context.mounted) {
                                  showAppSnackbar(context, e.message);
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoanSheet extends StatefulWidget {
  final Loan? existing;
  const LoanSheet({super.key, this.existing});

  @override
  State<LoanSheet> createState() => _LoanSheetState();
}

class _LoanSheetState extends State<LoanSheet> {
  static final _maxDate = DateTime(2100, 12, 31);
  static final _minDate = DateTime(2000, 1, 1);

  final _formKey = GlobalKey<FormState>();
  late String _name;
  late double _principal;
  late String _currency;
  late DateTime _startDate;
  late DateTime _endDate;
  double? _interestRate;
  String? _accountId;
  String? _transferAccountId;
  late bool _reminderEnabled;
  late int _reminderDay;
  late String _reminderTime;
  late String _notes;

  DateTime _clampDate(DateTime d, DateTime min, DateTime max) {
    if (d.isBefore(min)) return min;
    if (d.isAfter(max)) return max;
    return d;
  }

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final ex = widget.existing;
    final now = DateTime.now();

    _name = ex?.name ?? '';
    _principal = ex?.principal ?? 0.0;
    _currency = ex?.currency ?? app.settings.currency;
    _startDate = _clampDate(ex?.startDate ?? now, _minDate, _maxDate);
    _endDate = _clampDate(
      ex?.endDate ?? now.add(const Duration(days: 365)),
      _startDate,
      _maxDate,
    );
    _interestRate = ex?.interestRate;
    _accountId = ex?.accountId;
    _transferAccountId = ex?.transferAccountId;
    _reminderEnabled = ex?.reminderEnabled ?? false;
    _reminderDay = ex?.reminderDay ?? 1;
    _reminderTime = ex?.reminderTime ?? '09:00';
    _notes = ex?.notes ?? '';
  }

  int get _durationMonths {
    final months = (_endDate.year - _startDate.year) * 12 +
        (_endDate.month - _startDate.month);
    return months < 1 ? 1 : months;
  }

  double get _totalPayable {
    if (_interestRate == null || _interestRate == 0) return _principal;
    final years = _durationMonths / 12.0;
    final totalInterest = _principal * (_interestRate! / 100) * years;
    return _principal + totalInterest;
  }

  double get _monthlyPayment => _totalPayable / _durationMonths;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final loanAccent = loanAccentColor(Theme.of(context).brightness);
    final accountsList = app.spendableAccounts;

    return Form(
      key: _formKey,
      child: SheetShell(
        showHandle: true,
        title:
            widget.existing == null ? l10n.loans_addLoan : l10n.loans_editLoan,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Loan Name
              TextFormField(
                initialValue: _name,
                decoration: InputDecoration(
                  labelText: l10n.loans_loanName,
                  prefixIcon: const Icon(Icons.label_outline),
                ),
                textInputAction: TextInputAction.next,
                validator: (val) => val == null || val.trim().isEmpty
                    ? l10n.error_required
                    : null,
                onChanged: (val) => setState(() => _name = val),
              ),
              const SizedBox(height: 12),

              // Amount
              TextFormField(
                initialValue: _principal > 0 ? _principal.toString() : '',
                decoration: InputDecoration(
                  labelText: l10n.loans_amount,
                  prefixIcon:
                      const Icon(Icons.account_balance_wallet_outlined),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.error_required;
                  }
                  final num = double.tryParse(val);
                  if (num == null || num <= 0) return l10n.common_invalid;
                  return null;
                },
                onChanged: (val) =>
                    setState(() => _principal = double.tryParse(val) ?? 0.0),
              ),
              const SizedBox(height: 16),

              // Currency Picker
              FintechCurrencyField(
                currencyCode: _currency,
                labelText: l10n.accounts_currency,
                compact: true,
                showName: true,
                onChanged: (picked) => setState(() => _currency = picked),
              ),
              const SizedBox(height: 16),

              // Duration Dates Row
              Row(
                children: [
                  Expanded(
                    child: FintechDateField(
                      label: l10n.loans_startDate,
                      value: _clampDate(_startDate, _minDate, _maxDate),
                      firstDate: _minDate,
                      lastDate: _maxDate,
                      prefixIcon: Icons.calendar_today_outlined,
                      onDateSelected: (res) {
                        if (!mounted) return;
                        setState(() {
                          _startDate = res;
                          if (_endDate.isBefore(_startDate)) {
                            final bumped =
                                _startDate.add(const Duration(days: 30));
                            _endDate = bumped.isAfter(_maxDate)
                                ? _maxDate
                                : bumped;
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FintechDateField(
                      label: l10n.loans_endDate,
                      value: _clampDate(
                        _endDate,
                        _clampDate(_startDate, _minDate, _maxDate),
                        _maxDate,
                      ),
                      firstDate: _clampDate(_startDate, _minDate, _maxDate),
                      lastDate: _maxDate,
                      prefixIcon: Icons.event_outlined,
                      onDateSelected: (res) {
                        if (!mounted) return;
                        setState(() => _endDate = res);
                      },
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 4, start: 4),
                child: Text(
                  '${l10n.loans_duration}: ${l10n.loans_durationMonths(_durationMonths)}',
                  style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.6)),
                ),
              ),
              const SizedBox(height: 12),

              // Interest Rate (Optional)
              TextFormField(
                initialValue:
                    _interestRate != null ? _interestRate.toString() : '',
                decoration: InputDecoration(
                  labelText: l10n.loans_interestRateOptional,
                  prefixIcon: const Icon(Icons.percent_outlined),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final num = double.tryParse(val);
                    if (num == null || num < 0) return l10n.common_invalid;
                  }
                  return null;
                },
                onChanged: (val) {
                  setState(() => _interestRate = double.tryParse(val));
                },
              ),
              const SizedBox(height: 16),

              // Transfer Account Card Picker
              Text(
                l10n.loans_transferTo,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              AccountCardPicker(
                accounts: accountsList,
                selectedId: _transferAccountId,
                allowNone: true,
                onSelected: (id) => setState(() => _transferAccountId = id),
              ),
              const SizedBox(height: 16),

              // Installment Account Card Picker
              Text(
                l10n.loans_payFrom,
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

              // Live Monthly Preview Card
              if (_principal > 0)
                Card(
                  color: cs.primaryContainer.withValues(alpha: 0.3),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side:
                        BorderSide(color: cs.primary.withValues(alpha: 0.25)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l10n.loans_monthlyPayment,
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w600)),
                            Text(formatAmount(_monthlyPayment, _currency),
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: cs.primary)),
                          ],
                        ),
                        if (_interestRate != null && _interestRate! > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(l10n.loans_totalPayable,
                                  style: const TextStyle(fontSize: 11)),
                              Text(formatAmount(_totalPayable, _currency),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),

              // Reminder Toggle
              FintechReminderToggle(
                value: _reminderEnabled,
                title: l10n.loans_paymentReminder,
                activeColor: loanAccent,
                onChanged: (val) async {
                  if (val) {
                    final granted =
                        await NotificationPermissions.ensure(context);
                    if (!granted) {
                      if (context.mounted) {
                        showAppSnackbar(
                            context, l10n.loans_notificationsPermissionRequired);
                      }
                      return;
                    }
                  }
                  if (mounted) setState(() => _reminderEnabled = val);
                },
                expandedContent: Row(
                  children: [
                    Expanded(
                      child: AppDropdownFormField<int>(
                        value: _reminderDay,
                        labelText: l10n.loans_reminderDay,
                        prefixIcon: const Icon(Icons.today_rounded),
                        items: List.generate(31, (i) => i + 1)
                            .map((day) => DropdownMenuItem(
                                value: day, child: Text(day.toString())))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _reminderDay = val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Builder(builder: (context) {
                        final hm = NotificationCore.parseHourMinute(
                          _reminderTime,
                          defaultHour: 9,
                          defaultMinute: 0,
                        );
                        return FintechTimeField(
                          labelText: l10n.settings_reminderTime,
                          icon: Icons.access_time,
                          value: TimeOfDay(hour: hm.hour, minute: hm.minute),
                          formatOverride: _reminderTime,
                          onChanged: (res) {
                            if (!mounted) return;
                            setState(() {
                              _reminderTime =
                                  '${res.hour.toString().padLeft(2, '0')}:${res.minute.toString().padLeft(2, '0')}';
                            });
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Notes
              TextFormField(
                initialValue: _notes,
                decoration: InputDecoration(
                  labelText: l10n.loans_notes,
                  prefixIcon: const Icon(Icons.notes),
                ),
                textInputAction: TextInputAction.done,
                maxLines: 2,
                onChanged: (val) => setState(() => _notes = val),
              ),
              const SizedBox(height: 24),

              // Save Button
              FilledButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final loan = Loan(
                    id: widget.existing?.id ?? app.newId(),
                    name: _name.trim(),
                    principal: _principal,
                    currency: _currency,
                    startDate: _startDate,
                    endDate: _endDate,
                    interestRate: _interestRate,
                    accountId: _accountId,
                    transferAccountId: _transferAccountId,
                    reminderEnabled: _reminderEnabled,
                    reminderDay: _reminderDay,
                    reminderTime: _reminderTime,
                    isSettled: widget.existing?.isSettled ?? false,
                    notes: _notes,
                    createdAt: widget.existing?.createdAt,
                  );

                  try {
                    if (widget.existing == null) {
                      await app.addLoan(loan);
                    } else {
                      await app.updateLoan(loan);
                    }
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  } on RatesUnavailableException catch (e) {
                    if (context.mounted) {
                      showAppSnackbar(context, e.message);
                    }
                  }
                },
                child: Text(l10n.loans_saveLoan),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
