// lib/screens/yearly_analysis_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';

class YearlyLineItem {
  final String name;
  final double amount;
  const YearlyLineItem(this.name, this.amount);
}

const _kTealAccent = kCertificateColor;
const _kPurpleAccent = Color(0xFF7B1FA2);

class YearlyMonthData {
  final List<YearlyLineItem> recurringIncome = [];
  final List<YearlyLineItem> recurringExpense = [];
  final List<YearlyLineItem> certificateItems = [];
  final List<YearlyLineItem> creditCardItems = [];
  final List<YearlyLineItem> loanItems = [];
  final List<YearlyLineItem> borrowedItems = [];
  final List<YearlyLineItem> lentDueItems = [];

  double get recurringIncomeTotal => _sum(recurringIncome);
  double get recurringExpenseTotal => _sum(recurringExpense);
  double get certificateTotal => _sum(certificateItems);
  double get creditCardTotal => _sum(creditCardItems);
  double get loansTotal => _sum(loanItems);
  double get borrowedTotal => _sum(borrowedItems);
  double get lentDueTotal => _sum(lentDueItems);

  double get totalInflow =>
      recurringIncomeTotal + lentDueTotal + certificateTotal;
  double get totalOutflow =>
      recurringExpenseTotal + loansTotal + borrowedTotal + creditCardTotal;
  double get netFlow => totalInflow - totalOutflow;

  bool get isEmpty =>
      recurringIncome.isEmpty &&
      recurringExpense.isEmpty &&
      certificateItems.isEmpty &&
      creditCardItems.isEmpty &&
      loanItems.isEmpty &&
      borrowedItems.isEmpty &&
      lentDueItems.isEmpty;

  static double _sum(List<YearlyLineItem> items) =>
      items.fold(0.0, (s, i) => s + i.amount);
}

/// Steps [cursor] forward by one recurring interval without allocating a model.
DateTime _stepRecurringDate(DateTime cursor, int freqVal, String freqUnit) {
  final v = freqVal <= 0 ? 1 : freqVal;
  switch (freqUnit.toLowerCase()) {
    case 'days':
    case 'day':
      return DateTime(cursor.year, cursor.month, cursor.day + v);
    case 'weeks':
    case 'week':
      return DateTime(cursor.year, cursor.month, cursor.day + v * 7);
    case 'years':
    case 'year':
      final y = cursor.year + v;
      final maxD = DateTime(y, cursor.month + 1, 0).day;
      return DateTime(y, cursor.month, cursor.day.clamp(1, maxD));
    case 'months':
    case 'month':
    default:
      final totalM = (cursor.year * 12 + (cursor.month - 1)) + v;
      final y = totalM ~/ 12;
      final m = (totalM % 12) + 1;
      final maxD = DateTime(y, m + 1, 0).day;
      return DateTime(y, m, cursor.day.clamp(1, maxD));
  }
}

Map<int, Map<int, YearlyMonthData>> buildYearlyAnalysis(AppProvider app) {
  final buckets = <int, Map<int, YearlyMonthData>>{};
  YearlyMonthData bucket(DateTime d) => buckets
      .putIfAbsent(d.year, () => {})
      .putIfAbsent(d.month, () => YearlyMonthData());

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final openEndedHorizon = DateTime(now.year + 2, now.month, now.day);

  // 1. Recurring payments — honor ended/installment-ended/paused & remainingPayments.
  for (final r in app.recurring) {
    if (r.isTransfer || r.isEnded || r.isInstallmentEnded || r.isPaused) {
      continue;
    }
    final currency =
        app.accountById(r.accountId)?.currency ?? app.settings.currency;
    final convertedAmount = app.convertToMain(r.amount, currency);
    final rawCap = r.endDate != null
        ? DateTime(r.endDate!.year, r.endDate!.month, r.endDate!.day)
        : openEndedHorizon;
    final cap = rawCap.isAfter(openEndedHorizon) ? openEndedHorizon : rawCap;
    var cursor = DateTime(r.nextDate.year, r.nextDate.month, r.nextDate.day);
    final maxCount = (r.totalPayments != null && r.totalPayments! > 0)
        ? (r.remainingPayments ?? 0)
        : 2000;
    var guard = 0;
    while (!cursor.isAfter(cap) && guard < maxCount && guard < 2000) {
      final item = YearlyLineItem(r.name, convertedAmount);
      final b = bucket(cursor);
      if (r.paymentType == 'income') {
        b.recurringIncome.add(item);
      } else {
        b.recurringExpense.add(item);
      }

      final stepped = _stepRecurringDate(cursor, r.freqVal, r.freqUnit);
      if (!stepped.isAfter(cursor)) break;
      cursor = stepped;
      guard++;
    }
  }

  // 2. Active Certificates — project periodic interest payouts & maturity principal.
  for (final c in app.certificates) {
    if (c.isSettled) continue;
    final endDay = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
    if (endDay.isBefore(today)) continue;
    final cap = endDay.isAfter(openEndedHorizon) ? openEndedHorizon : endDay;
    final payout = app.convertToMain(c.periodicPayout, c.currency);
    final principal = app.convertToMain(c.amount, c.currency);

    if (c.collectionType == 'daily') {
      // Aggregate daily yields per month to avoid 730 noisy line items.
      var cursor = today.isAfter(c.startDate) ? today : DateTime(c.startDate.year, c.startDate.month, c.startDate.day);
      final perMonth = <int, double>{};
      while (!cursor.isAfter(cap)) {
        final key = cursor.year * 100 + cursor.month;
        perMonth[key] = (perMonth[key] ?? 0) + payout;
        cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
      }
      for (final e in perMonth.entries) {
        final y = e.key ~/ 100;
        final m = e.key % 100;
        bucket(DateTime(y, m, 1))
            .certificateItems
            .add(YearlyLineItem(c.name, e.value));
      }
    } else {
      var cursor = c.nextUncollectedPeriodDate ?? c.nextCollectionDateAt(today);
      var guard = 0;
      while (cursor != null && !cursor.isAfter(cap) && guard < 60) {
        bucket(cursor).certificateItems.add(YearlyLineItem(c.name, payout));
        if (!cursor.isBefore(endDay)) break;
        final unit = c.collectionType == 'yearly' ? 'years' : 'months';
        final nextRaw = _stepRecurringDate(cursor, 1, unit);
        final maxD = DateTime(nextRaw.year, nextRaw.month + 1, 0).day;
        var next = DateTime(
            nextRaw.year, nextRaw.month, c.collectionDay.clamp(1, maxD));
        if (next.isAfter(endDay)) next = endDay;
        if (!next.isAfter(cursor)) break;
        cursor = next;
        guard++;
      }
    }

    if (!endDay.isAfter(openEndedHorizon)) {
      bucket(endDay)
          .certificateItems
          .add(YearlyLineItem('${c.name} (Maturity)', principal));
    }
  }

  // 3. Credit Cards — include upcoming due date balance.
  for (final a in app.accounts) {
    if (!a.isCredit || a.dueDay == null) continue;
    final stmt = app.getCreditCardStatement(a);
    final dueAmt = stmt.statementBalance > 0
        ? stmt.statementBalance
        : stmt.totalOutstandingDebt;
    if (dueAmt <= 0.01 || stmt.dueDate == null) continue;
    final converted = app.convertToMain(dueAmt, a.currency);
    bucket(stmt.dueDate!).creditCardItems.add(YearlyLineItem(a.name, converted));
  }

  // 4. Lent money due back (remaining balance converted to main currency).
  for (final l in app.lended
      .where((x) => x.type == 'lent' && !x.isSettled && x.dueDate != null)) {
    final rem = app.lendedRemainingAmount(l);
    if (rem <= 0.01) continue;
    final person = app.personById(l.personId)?.name ?? '';
    final convertedAmt = app.convertToMain(rem, app.lendedCurrency(l));
    bucket(l.dueDate!).lentDueItems.add(YearlyLineItem(person, convertedAmt));
  }

  // 5. Borrowed money due (remaining balance converted to main currency).
  for (final l in app.lended
      .where((x) => x.type == 'borrowed' && !x.isSettled && x.dueDate != null)) {
    final rem = app.lendedRemainingAmount(l);
    if (rem <= 0.01) continue;
    final person = app.personById(l.personId)?.name ?? '';
    final convertedAmt = app.convertToMain(rem, app.lendedCurrency(l));
    bucket(l.dueDate!).borrowedItems.add(YearlyLineItem(person, convertedAmt));
  }

  // 6. Loans (capped at remaining balance so over-projections don't occur)
  for (final loan in app.loans.where((x) => !x.isSettled)) {
    double remainingLeft = app.convertToMain(app.loanRemaining(loan), loan.currency);
    if (remainingLeft <= 0.01) continue;
    final convertedMonthly =
        app.convertToMain(loan.monthlyPayment, loan.currency);
    var cursor = DateTime(
      loan.startDate.isAfter(now) ? loan.startDate.year : now.year,
      loan.startDate.isAfter(now) ? loan.startDate.month : now.month,
    );
    final end = DateTime(loan.endDate.year, loan.endDate.month);
    while (!cursor.isAfter(end) && remainingLeft > 0.01) {
      final installment =
          convertedMonthly < remainingLeft ? convertedMonthly : remainingLeft;
      bucket(cursor).loanItems.add(YearlyLineItem(loan.name, installment));
      remainingLeft -= installment;
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
  }

  return buckets;
}

class YearlyAnalysisScreen extends StatefulWidget {
  const YearlyAnalysisScreen({super.key});

  @override
  State<YearlyAnalysisScreen> createState() => _YearlyAnalysisScreenState();
}

class _YearlyAnalysisScreenState extends State<YearlyAnalysisScreen> {
  late int _selectedYear;
  Map<int, Map<int, YearlyMonthData>>? _cachedAllData;
  List<RecurringPayment>? _cachedRecurring;
  List<Loan>? _cachedLoans;
  List<LoanPayment>? _cachedLoanPayments;
  List<LendedMoney>? _cachedLended;
  List<LendedPayment>? _cachedLendedPayments;
  List<Certificate>? _cachedCertificates;
  List<AppTransaction>? _cachedTxs;
  Map<String, double>? _cachedRates;
  String? _cachedCurrency;
  List<Account>? _cachedAccounts;
  @override
  void initState() {
    super.initState();
    _selectedYear = DateTime.now().year;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final app = context.watch<AppProvider>();
    final okColor = successColor(brightness);
    final warnColor = warningColor(brightness);
    final hide = app.settings.hideBalance;

    if (_cachedAllData == null ||
        !identical(_cachedRecurring, app.recurring) ||
        !identical(_cachedLoans, app.loans) ||
        !identical(_cachedLoanPayments, app.loanPayments) ||
        !identical(_cachedLended, app.lended) ||
        !identical(_cachedLendedPayments, app.lendedPayments) ||
        !identical(_cachedCertificates, app.certificates) ||
        !identical(_cachedTxs, app.transactions) ||
        !identical(_cachedRates, app.exchangeRates) ||
        _cachedCurrency != app.settings.currency ||
        !identical(_cachedAccounts, app.accounts)) {
      _cachedRecurring = app.recurring;
      _cachedLoans = app.loans;
      _cachedLoanPayments = app.loanPayments;
      _cachedLended = app.lended;
      _cachedLendedPayments = app.lendedPayments;
      _cachedCertificates = app.certificates;
      _cachedTxs = app.transactions;
      _cachedRates = app.exchangeRates;
      _cachedCurrency = app.settings.currency;
      _cachedAccounts = app.accounts;
      _cachedAllData = buildYearlyAnalysis(app);
    }

    final allData = _cachedAllData!;
    final yearData = allData[_selectedYear] ?? {};

    double totalInflow = 0;
    double totalOutflow = 0;
    bool hasAnyDataInApp = false;

    for (final monthData in allData.values) {
      for (final m in monthData.values) {
        if (!m.isEmpty) {
          hasAnyDataInApp = true;
          break;
        }
      }
      if (hasAnyDataInApp) break;
    }

    for (final m in yearData.values) {
      totalInflow += m.totalInflow;
      totalOutflow += m.totalOutflow;
    }
    final netCashFlow = totalInflow - totalOutflow;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.yearly_title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: !hasAnyDataInApp
          ? EmptyState(
              icon: Icons.calendar_month_outlined,
              message: l10n.yearly_noData,
              subMessage: l10n.yearly_noDataSub,
            )
          : Column(
              children: [
                // Year Navigator Row (RTL-safe)
                PeriodNavigatorBar(
                  label: '$_selectedYear',
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  onPrevious: () {
                    AppHaptics.tap(context, HapticStrength.selection);
                    setState(() => _selectedYear--);
                  },
                  onNext: () {
                    AppHaptics.tap(context, HapticStrength.selection);
                    setState(() => _selectedYear++);
                  },
                ),

                // Summary cards row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          label: l10n.yearly_totalInflow,
                          amount: totalInflow,
                          currency: app.settings.currency,
                          hideBalance: hide,
                          color: okColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryCard(
                          label: l10n.yearly_totalOutflow,
                          amount: totalOutflow,
                          currency: app.settings.currency,
                          hideBalance: hide,
                          color: cs.error,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryCard(
                          label: l10n.yearly_netCashFlow,
                          amount: netCashFlow,
                          currency: app.settings.currency,
                          hideBalance: hide,
                          color: netCashFlow >= 0 ? cs.primary : cs.error,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Month List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 60),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      final monthNum = index + 1;
                      final monthDate = DateTime(_selectedYear, monthNum);
                      final monthData = yearData[monthNum] ?? YearlyMonthData();
                      return _MonthCard(
                        month: monthDate,
                        data: monthData,
                        currency: app.settings.currency,
                        hideBalance: hide,
                        okColor: okColor,
                        warnColor: warnColor,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final String currency;
  final bool hideBalance;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.currency,
    required this.hideBalance,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hairlineBorderColor(cs),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatAmountMasked(amount, currency, hideBalance),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthCard extends StatefulWidget {
  final DateTime month;
  final YearlyMonthData data;
  final String currency;
  final bool hideBalance;
  final Color okColor;
  final Color warnColor;

  const _MonthCard({
    required this.month,
    required this.data,
    required this.currency,
    required this.hideBalance,
    required this.okColor,
    required this.warnColor,
  });

  @override
  State<_MonthCard> createState() => _MonthCardState();
}

class _MonthCardState extends State<_MonthCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isEmpty = widget.data.isEmpty;
    final monthName = DateFormat.MMMM(Localizations.localeOf(context).toString())
        .format(widget.month);
    final isDark = brightness == Brightness.dark;
    final netColor = widget.data.netFlow >= 0
        ? widget.okColor
        : dangerColor(brightness);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hairlineBorderColor(cs),
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isEmpty ? 0.5 : 1.0,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isEmpty
                ? null
                : () {
                    AppHaptics.tap(context, HapticStrength.selection);
                    setState(() => _expanded = !_expanded);
                  },
            child: Padding(
              padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Icon Container
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: isEmpty
                            ? cs.onSurface.withValues(alpha: 0.1)
                            : netColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.calendar_today_rounded,
                        color: isEmpty
                            ? cs.onSurface.withValues(alpha: 0.4)
                            : netColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Month Name & Subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            monthName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          if (!isEmpty)
                            Text(
                              _expanded ? l10n.yearly_netFlow : l10n.yearly_tapToExpand,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Net Flow
                    if (!isEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatAmountMasked(widget.data.netFlow, widget.currency, widget.hideBalance),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: netColor,
                            ),
                          ),
                          Text(
                            l10n.yearly_netFlow,
                            style: TextStyle(
                              fontSize: 11,
                              color: netColor.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    if (isEmpty)
                      Text(
                        l10n.yearly_noDataBadge,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                  ],
                ),

                // Inflow / Outflow Grid
                if (!isEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 14),
                          decoration: BoxDecoration(
                            color: widget.okColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.arrow_downward_rounded,
                                      size: 16, color: widget.okColor),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.yearly_inflow,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: widget.okColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  formatAmountMasked(widget.data.totalInflow, widget.currency, widget.hideBalance),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: widget.okColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 14),
                          decoration: BoxDecoration(
                            color: cs.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.arrow_upward_rounded,
                                      size: 16, color: cs.error),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.yearly_outflow,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: cs.error,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  formatAmountMasked(widget.data.totalOutflow, widget.currency, widget.hideBalance),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: cs.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // Expanded Breakdown List
                if (!isEmpty)
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCirc,
                    child: _expanded
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(height: 1),
                                const SizedBox(height: 16),
                                if (widget.data.recurringIncome.isNotEmpty) ...[
                                  _buildSectionTitle(l10n.yearly_recurringInc,
                                      widget.okColor, Icons.autorenew_rounded),
                                  ...widget.data.recurringIncome
                                      .map((i) => _buildLineRow(i.name, i.amount)),
                                  const SizedBox(height: 14),
                                ],
                                if (widget.data.certificateItems.isNotEmpty) ...[
                                  _buildSectionTitle(l10n.certificates_title,
                                      _kTealAccent, Icons.workspace_premium_rounded),
                                  ...widget.data.certificateItems
                                      .map((i) => _buildLineRow(i.name, i.amount)),
                                  const SizedBox(height: 14),
                                ],
                                if (widget.data.lentDueItems.isNotEmpty) ...[
                                  _buildSectionTitle(l10n.yearly_lentDue,
                                      _kTealAccent, Icons.handshake_rounded),
                                  ...widget.data.lentDueItems
                                      .map((i) => _buildLineRow(i.name, i.amount)),
                                  const SizedBox(height: 14),
                                ],
                                if (widget.data.recurringExpense.isNotEmpty) ...[
                                  _buildSectionTitle(l10n.yearly_recurringExp,
                                      widget.warnColor, Icons.autorenew_rounded),
                                  ...widget.data.recurringExpense
                                      .map((i) => _buildLineRow(i.name, i.amount)),
                                  const SizedBox(height: 14),
                                ],
                                if (widget.data.creditCardItems.isNotEmpty) ...[
                                  _buildSectionTitle(
                                      l10n.calendar_creditCardsDue,
                                      cs.error, Icons.credit_card_rounded),
                                  ...widget.data.creditCardItems
                                      .map((i) => _buildLineRow(i.name, i.amount)),
                                  const SizedBox(height: 14),
                                ],
                                if (widget.data.loanItems.isNotEmpty) ...[
                                  _buildSectionTitle(l10n.yearly_loans, cs.error,
                                      Icons.account_balance_rounded),
                                  ...widget.data.loanItems
                                      .map((i) => _buildLineRow(i.name, i.amount)),
                                  const SizedBox(height: 14),
                                ],
                                if (widget.data.borrowedItems.isNotEmpty) ...[
                                  _buildSectionTitle(l10n.yearly_borrowed,
                                      _kPurpleAccent, Icons.handshake_rounded),
                                  ...widget.data.borrowedItems
                                      .map((i) => _buildLineRow(i.name, i.amount)),
                                ],
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineRow(String name, double amount) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface.withValues(alpha: 0.85),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            formatAmountMasked(amount, widget.currency, widget.hideBalance),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
