// lib/screens/financial_calendar_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';
import 'add_transaction_screen.dart';
import '../widgets/split_transaction_sheet.dart';

class FinancialCalendarScreen extends StatefulWidget {
  final DateTime? initialDate;
  const FinancialCalendarScreen({super.key, this.initialDate});

  @override
  State<FinancialCalendarScreen> createState() => _FinancialCalendarScreenState();
}

class _FinancialCalendarScreenState extends State<FinancialCalendarScreen> {
  late DateTime _selectedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = widget.initialDate ?? DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  void _prevMonth() {
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
      final daysInNewMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
      final clampedDay = _selectedDay.day.clamp(1, daysInNewMonth);
      _selectedDay = DateTime(_selectedMonth.year, _selectedMonth.month, clampedDay);
    });
  }

  void _nextMonth() {
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
      final daysInNewMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
      final clampedDay = _selectedDay.day.clamp(1, daysInNewMonth);
      _selectedDay = DateTime(_selectedMonth.year, _selectedMonth.month, clampedDay);
    });
  }

  void _goToToday() {
    AppHaptics.tap(context, HapticStrength.light);
    final now = DateTime.now();
    setState(() {
      _selectedMonth = DateTime(now.year, now.month, 1);
      _selectedDay = DateTime(now.year, now.month, now.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final okColor = successColor(brightness);
    final errColor = dangerColor(brightness);
    final warnColor = warningColor(brightness);
    final assetCol = assetsColor(brightness);
    final cur = app.settings.currency;
    final hide = app.settings.hideBalance;
    final now = DateTime.now();

    // Single-pass memoized month data (cuts ~67 full scans -> 1!)
    final monthData = app.calendarMonthData(_selectedMonth);
    final totalSpentMonth = monthData.totalExpense;
    final totalIncomeMonth = monthData.totalIncome;
    final zeroSpendDays = monthData.zeroSpendDays(now);

    final daysInMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    final isCurrentMonth =
        _selectedMonth.year == now.year && _selectedMonth.month == now.month;
    final elapsedDays =
        isCurrentMonth ? now.day.clamp(1, daysInMonth) : daysInMonth;
    final avgDailyExpense =
        elapsedDays > 0 ? totalSpentMonth / elapsedDays : 0.0;

    // Weekday alignment
    final startDayOffset = app.settings.weekStart == 'sunday'
        ? _selectedMonth.weekday % 7
        : (_selectedMonth.weekday - 1) % 7;

    final localeName = Localizations.localeOf(context).toString();
    final weekdayBase =
        app.settings.weekStart == 'sunday' ? DateTime(2024, 1, 7) : DateTime(2024, 1, 1);
    final weekdayNames = List.generate(
      7,
      (i) => DateFormat.E(localeName).format(weekdayBase.add(Duration(days: i))),
    );

    // Selected day calculations (reuse monthData for expense/income)
    final selectedDayExpense = monthData.dayExpenses[_selectedDay.day] ?? 0.0;
    final selectedDayIncome = monthData.dayIncomes[_selectedDay.day] ?? 0.0;
    final selectedDayTxs = app.transactionsForDay(_selectedDay);
    final selectedDayRecurring = app.recurringDueOnDay(_selectedDay);
    final selectedDayLoans = app.loansDueOnDay(_selectedDay);
    final selectedDayLended = app.lendedDueOnDay(_selectedDay);
    final selectedDayCertificates = app.certificatesDueOnDay(_selectedDay);
    final selectedDayCards = app.creditCardsDueOnDay(_selectedDay);

    final isSelectedDayPastOrToday = !_selectedDay.isAfter(DateTime(now.year, now.month, now.day));
    final isZeroSpendDay = isSelectedDayPastOrToday && selectedDayExpense <= 0.001;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendar_title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l10n.calendar_today,
            icon: const Icon(Icons.today_rounded),
            onPressed: _goToToday,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Month Navigation Header (RTL-safe) ───────────────────────────
            PeriodNavigatorBar(
              label: DateFormat.yMMMM(localeName).format(_selectedMonth),
              onPrevious: _prevMonth,
              onNext: _nextMonth,
            ),
            const SizedBox(height: 12),

            // ── Month Summary Strip ──────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _SummaryPill(
                    label: l10n.home_expenses,
                    amount: formatAmountMasked(totalSpentMonth, cur, hide),
                    color: errColor,
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryPill(
                    label: l10n.home_income,
                    amount: formatAmountMasked(totalIncomeMonth, cur, hide),
                    color: okColor,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryPill(
                    label: l10n.calendar_zeroSpendDays(zeroSpendDays.toString()),
                    amount: l10n.common_daysShort(zeroSpendDays),
                    color: kCertificateColor,
                    icon: Icons.star_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Calendar Card & Heatmap ──────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hairlineBorderColor(cs),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Weekday headers
                    Row(
                      children: weekdayNames.map((d) {
                        return Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),

                    // Calendar Days Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: startDayOffset + daysInMonth,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                        childAspectRatio: 0.9,
                      ),
                      itemBuilder: (context, index) {
                        if (index < startDayOffset) {
                          return const SizedBox.shrink();
                        }
                        final dayNumber = index - startDayOffset + 1;
                        final cellDate = DateTime(_selectedMonth.year, _selectedMonth.month, dayNumber);
                        final isSelected = cellDate.year == _selectedDay.year &&
                            cellDate.month == _selectedDay.month &&
                            cellDate.day == _selectedDay.day;
                        final isToday = cellDate.year == now.year &&
                            cellDate.month == now.month &&
                            cellDate.day == now.day;
                        final isPastOrToday = !cellDate.isAfter(DateTime(now.year, now.month, now.day));

                        final expense = monthData.dayExpenses[dayNumber] ?? 0.0;
                        final hasBills = app.recurringDueOnDay(cellDate).isNotEmpty;
                        final hasLoans = app.loansDueOnDay(cellDate).isNotEmpty;
                        final hasLended = app.lendedDueOnDay(cellDate).isNotEmpty;
                        final hasCerts = app.certificatesDueOnDay(cellDate).isNotEmpty;
                        final hasCards = app.creditCardsDueOnDay(cellDate).isNotEmpty;

                        // Density tint
                        Color cellBg = Colors.transparent;
                        Color? borderCol;
                        if (isSelected) {
                          borderCol = cs.primary;
                        }

                        if (isPastOrToday) {
                          if (expense <= 0.001) {
                            cellBg = okColor.withValues(alpha: isDark ? 0.2 : 0.1);
                          } else if (expense > (avgDailyExpense * 1.5) && avgDailyExpense > 0) {
                            cellBg = errColor.withValues(alpha: isDark ? 0.25 : 0.15);
                          } else {
                            cellBg = cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.45);
                          }
                        }

                        return InkWell(
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            setState(() {
                              _selectedDay = cellDate;
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            decoration: BoxDecoration(
                              color: cellBg,
                              borderRadius: BorderRadius.circular(8),
                              border: borderCol != null
                                  ? Border.all(color: borderCol, width: 2)
                                  : (isToday
                                      ? Border.all(color: cs.primary.withValues(alpha: 0.5), width: 1.2)
                                      : null),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isToday || isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isToday
                                        ? cs.primary
                                        : cs.onSurface.withValues(alpha: isPastOrToday ? 0.9 : 0.4),
                                  ),
                                ),
                                if (isPastOrToday && expense <= 0.001) ...[
                                  Icon(Icons.star_rounded, size: 9, color: okColor),
                                ] else if (isPastOrToday && expense > 0) ...[
                                  Text(
                                    hide ? '•••' : formatAmount(expense, cur),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      color: expense > (avgDailyExpense * 1.5)
                                          ? errColor
                                          : cs.onSurface.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ] else ...[
                                  // Future day dots
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (hasBills)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: assetCol,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (hasLoans)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: warnColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (hasLended)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: const BoxDecoration(
                                            color: kCertificateColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (hasCerts)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: okColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (hasCards)
                                        Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: errColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Selected Day Ledger & Breakdown ──────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hairlineBorderColor(cs),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat.yMMMMEEEEd(localeName)
                                .format(_selectedDay),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                        ),
                        Text(
                          l10n.calendar_dayTransactions(selectedDayTxs.length.toString()),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.add_transaction_addTransaction,
                          icon: Icon(Icons.add_circle_outline_rounded,
                              color: cs.primary, size: 22),
                          onPressed: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            Navigator.push(
                              context,
                              ExpensySlideUpRoute(
                                builder: (_) => AddTransactionScreen(
                                  initialDate: _selectedDay,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Day mini stats
                    Row(
                      children: [
                        Text(
                          '${l10n.home_expenses}: ${formatAmountMasked(selectedDayExpense, cur, hide)}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: errColor),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${l10n.home_income}: ${formatAmountMasked(selectedDayIncome, cur, hide)}',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: okColor),
                        ),
                      ],
                    ),
                    const Divider(height: 20),

                    // Zero-Spend Celebration Card
                    if (isZeroSpendDay) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: okColor.withValues(alpha: isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: okColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.celebration_rounded, color: okColor, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.calendar_zeroSpendDayTitle,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: okColor,
                                    ),
                                  ),
                                  Text(
                                    l10n.calendar_zeroSpendDayDesc,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: cs.onSurface.withValues(alpha: 0.75),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Upcoming Bills Due
                    if (selectedDayRecurring.isNotEmpty) ...[
                      Text(
                        l10n.calendar_billsDue,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: assetCol),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayRecurring.map((r) {
                        final rAcc = app.accountById(r.accountId);
                        final rToAcc = r.toAccountId != null
                            ? app.accountById(r.toAccountId!)
                            : null;
                        final rCur = rAcc?.currency ?? cur;
                        final avatarBg = r.isTransfer ? cs.primary : assetCol;
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: avatarBg,
                            child: Icon(
                              r.isTransfer
                                  ? Icons.swap_horiz_rounded
                                  : Icons.repeat_rounded,
                              size: 14,
                              color: onColorFor(avatarBg),
                            ),
                          ),
                          title: Text(r.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: r.isTransfer && rAcc != null && rToAcc != null
                              ? Text(
                                  '${rAcc.name} → ${rToAcc.name}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: cs.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              : null,
                          trailing: Text(formatAmountMasked(r.amount, rCur, hide),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 13)),
                        );
                      }),
                      const SizedBox(height: 10),
                    ],

                    // Certificates Payouts / Maturities Due
                    if (selectedDayCertificates.isNotEmpty) ...[
                      Text(
                        l10n.certificates_title,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: okColor),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayCertificates.map((c) {
                        final isMaturity = c.endDate.year == _selectedDay.year &&
                            c.endDate.month == _selectedDay.month &&
                            c.endDate.day == _selectedDay.day;
                        final displayAmt = isMaturity
                            ? c.amount + c.periodicPayout
                            : c.periodicPayout;
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: kCertificateColor,
                            child: Icon(
                              isMaturity
                                  ? Icons.event_available_rounded
                                  : Icons.workspace_premium_outlined,
                              size: 14,
                              color: onColorFor(kCertificateColor),
                            ),
                          ),
                          title: Text(c.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: Text(
                            isMaturity
                                ? l10n.calendar_certMaturity
                                : l10n.calendar_certPayout,
                            style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurface.withValues(alpha: 0.6)),
                          ),
                          trailing: Text(
                            formatAmountMasked(displayAmt, c.currency, hide, showSign: true),
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: okColor),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                    ],

                    // Credit Card Due Dates
                    if (selectedDayCards.isNotEmpty) ...[
                      Text(
                        l10n.calendar_creditCardsDue,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: errColor),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayCards.map((entry) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 14,
                              backgroundColor: errColor,
                              child: Icon(
                                Icons.credit_card_rounded,
                                size: 14,
                                color: onColorFor(errColor),
                              ),
                            ),
                            title: Text(entry.account.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13)),
                            trailing: Text(
                              formatAmountMasked(
                                  entry.statement.statementBalance > 0
                                      ? entry.statement.statementBalance
                                      : entry.statement.totalOutstandingDebt,
                                  entry.account.currency,
                                  hide),
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: errColor),
                            ),
                          )),
                      const SizedBox(height: 10),
                    ],

                    // Loans Due
                    if (selectedDayLoans.isNotEmpty) ...[
                      Text(
                        l10n.calendar_loansDue,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: warnColor),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayLoans.map((l) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 14,
                              backgroundColor: warnColor,
                              child: Icon(Icons.account_balance_outlined,
                                  size: 14, color: onColorFor(warnColor)),
                            ),
                            title: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            trailing: Text(formatAmountMasked(l.monthlyPayment, l.currency, hide), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          )),
                      const SizedBox(height: 10),
                    ],

                    // Expected Repayments Due
                    if (selectedDayLended.isNotEmpty) ...[
                      Text(
                        l10n.calendar_lendedDue,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kCertificateColor),
                      ),
                      const SizedBox(height: 6),
                      ...selectedDayLended.map((m) {
                        final person = app.personById(m.personId);
                        final remaining = app.lendedRemainingAmount(m);
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: kCertificateColor,
                            child: Icon(Icons.handshake_outlined,
                                size: 14, color: onColorFor(kCertificateColor)),
                          ),
                          title: Text(person?.name ?? l10n.calendar_repayment, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          trailing: Text(formatAmountMasked(remaining, app.lendedCurrency(m), hide), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        );
                      }),
                      const SizedBox(height: 10),
                    ],

                    // Transactions List
                    if (selectedDayTxs.isNotEmpty) ...[
                      ...selectedDayTxs.map((t) {
                        final cat = app.categoryById(t.categoryId);
                        final acc = app.accountById(t.paidViaAccountId ?? t.accountId);
                        final isExpense = t.type == 'expense';
                        final isTransfer = t.isTransfer;
                        final isSplit = app.isTransactionSplit(t.id);
                        final amtColor = isTransfer
                            ? cs.primary
                            : (isExpense ? errColor : okColor);
                        final amtPrefix = isTransfer
                            ? ''
                            : (isExpense ? '-' : '+');

                        return Material(
                          color: Colors.transparent,
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            onTap: () {
                              if (isSplit) {
                                SplitTransactionSheet.show(
                                  context,
                                  transaction: t,
                                  splits: app.getSplits(t.id),
                                  app: app,
                                );
                              } else if (t.isTransfer) {
                                showTransferTransactionDialog(context, t);
                              } else if (t.isInvestment) {
                                showCertificateTransactionDialog(context, t);
                              } else {
                                Navigator.push(
                                  context,
                                  ExpensySlideUpRoute(
                                    builder: (_) => AddTransactionScreen(existing: t),
                                  ),
                                );
                              }
                            },
                            leading: CategoryDot(category: cat, size: 34),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.description.isNotEmpty
                                        ? t.description
                                        : (cat != null
                                            ? app.localizedCategoryName(cat, l10n)
                                            : l10n.transactions_transactions),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                  ),
                                ),
                                if (isSplit) ...[
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: cs.primaryContainer,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      l10n.common_splitCaps,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Text(
                              '${acc?.name ?? ''}${t.note.isNotEmpty ? ' • ${t.note}' : ''}',
                              style: TextStyle(fontSize: 10.5, color: cs.onSurface.withValues(alpha: 0.5)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Text(
                              hide
                                  ? kMaskedBalance
                                  : '$amtPrefix${formatAmount(t.amount, app.txCurrency(t))}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: amtColor,
                              ),
                            ),
                          ),
                        );
                      }),
                    ] else if (!isZeroSpendDay &&
                        selectedDayRecurring.isEmpty &&
                        selectedDayCertificates.isEmpty &&
                        selectedDayCards.isEmpty &&
                        selectedDayLoans.isEmpty &&
                        selectedDayLended.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Text(
                            l10n.calendar_noActivity,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label, amount;
  final Color color;
  final IconData icon;

  const _SummaryPill({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
