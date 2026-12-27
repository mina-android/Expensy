// lib/screens/statistics_screen.dart
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../providers/aggregations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../widgets/fintech_components.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  String? _filterAccountId; // null = all accounts
  bool _bySubcategory = false;
  bool? _cachedBySubcategory;

  List<AppTransaction>? _cachedTxs;
  int _cachedTxCount = -1;
  String? _cachedFirstTxId;
  DateTime? _cachedMonth;
  String? _cachedFilterAccountId;
  Map<String, double>? _cachedRates;
  String? _cachedCurrency;
  List<TransactionSplit>? _cachedSplits;
  List<AppCategory>? _cachedCategories;
  List<Account>? _cachedAccounts;
  String? _cachedLocale;

  List<AppTransaction> _mTxs = [];
  double _income = 0;
  double _expense = 0;
  List<BarChartGroupData> _barGroups = [];
  Map<String, double> _expBycat = {};
  Map<String, String> _expBycatId = {};
  List<DateTime> _months = [];

  void _computeData(AppProvider app, AppLocalizations l10n, Brightness b) {
    final localeName = l10n.localeName;
    if (identical(_cachedTxs, app.transactions) &&
        _cachedTxCount == app.transactions.length &&
        _cachedFirstTxId == app.transactions.firstOrNull?.id &&
        _cachedMonth == _month &&
        _cachedFilterAccountId == _filterAccountId &&
        _cachedBySubcategory == _bySubcategory &&
        identical(_cachedRates, app.exchangeRates) &&
        _cachedCurrency == app.settings.currency &&
        identical(_cachedSplits, app.splits) &&
        identical(_cachedCategories, app.categories) &&
        identical(_cachedAccounts, app.accounts) &&
        _cachedLocale == localeName) {
      return;
    }
    _cachedTxs = app.transactions;
    _cachedTxCount = app.transactions.length;
    _cachedFirstTxId = app.transactions.firstOrNull?.id;
    _cachedMonth = _month;
    _cachedFilterAccountId = _filterAccountId;
    _cachedBySubcategory = _bySubcategory;
    _cachedRates = app.exchangeRates;
    _cachedCurrency = app.settings.currency;
    _cachedSplits = app.splits;
    _cachedCategories = app.categories;
    _cachedAccounts = app.accounts;
    _cachedLocale = localeName;

    final okCol = successColor(b);
    final errCol = dangerColor(b);

    // Half-open [start, nextMonth) window so final-second transactions are never dropped.
    final mStart = DateTime(_month.year, _month.month, 1);
    final mEndExclusive = DateTime(_month.year, _month.month + 1, 1);

    _months = List.generate(6, (i) => DateTime(_month.year, _month.month - 5 + i, 1));
    final rangeStart = _months.first;
    final rangeEndExclusive = mEndExclusive;
    final incByMonth = List<double>.filled(6, 0.0);
    final expByMonth = List<double>.filled(6, 0.0);
    final firstMonthKey = rangeStart.year * 12 + rangeStart.month;

    _mTxs = [];
    for (final t in app.transactions) {
      if (t.date.isBefore(rangeStart) || !t.date.isBefore(rangeEndExclusive)) {
        continue;
      }
      if (_filterAccountId != null &&
          t.accountId != _filterAccountId &&
          t.paidViaAccountId != _filterAccountId) {
        continue;
      }
      final slot = (t.date.year * 12 + t.date.month) - firstMonthKey;
      if (slot >= 0 && slot < 6 && !FinancialAggregations.isExcludedFromTotals(t)) {
        final amt = app.convertToMain(t.amount, app.txCurrency(t));
        if (t.type == 'income') {
          incByMonth[slot] += amt;
        } else if (t.type == 'expense') {
          expByMonth[slot] += amt;
        }
      }
      if (!t.date.isBefore(mStart) && t.date.isBefore(mEndExclusive)) {
        _mTxs.add(t);
      }
    }

    _income = incByMonth[5];
    _expense = expByMonth[5];

    _barGroups = List.generate(6, (idx) {
      return BarChartGroupData(
          x: idx,
          barRods: [
            BarChartRodData(
                toY: incByMonth[idx],
                color: okCol,
                width: 9,
                borderRadius: BorderRadius.circular(4)),
            BarChartRodData(
                toY: expByMonth[idx],
                color: errCol,
                width: 9,
                borderRadius: BorderRadius.circular(4)),
          ],
          barsSpace: 2);
    });

    _expBycat = {};
    _expBycatId = {};
    final totalsByCatId = FinancialAggregations.categoryTotals(
      _mTxs,
      type: 'expense',
      resolveCurrency: app.txCurrency,
      convert: app.convertToMain,
      resolveCategoryBucket: _bySubcategory ? null : app.rootCategoryIdOf,
      getSplits: (txId) => app.isTransactionSplit(txId)
          ? app.getSplits(txId)
          : const <TransactionSplit>[],
    );
    final sorted = totalsByCatId.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final entry in sorted) {
      final cat = app.categoryById(entry.key);
      final label = _bySubcategory
          ? app.categoryDisplayName(
              entry.key,
              l10n: l10n,
              fallback: l10n.statistics_other,
            )
          : (cat != null
              ? app.localizedCategoryName(cat, l10n)
              : l10n.statistics_other);
      _expBycat[label] = (_expBycat[label] ?? 0) + entry.value;
      _expBycatId[label] = entry.key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context)!;
    final hide = app.settings.hideBalance;
    String fmt(double v) => formatAmountMasked(v, app.settings.currency, hide);

    // Guard stale account filter (account deleted while selected)
    if (_filterAccountId != null &&
        app.accountById(_filterAccountId!) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _filterAccountId = null);
      });
    }

    _computeData(app, l10n, brightness);

    // Non-gold accounts for filter chips
    final filterableAccounts = app.accounts.where((a) => !a.isGold).toList();

    final isDark = brightness == Brightness.dark;
    final okCol = successColor(brightness);
    final errCol = dangerColor(brightness);
    final warnCol = warningColor(brightness);
    final netCol = assetsColor(brightness);
    final localeName = Localizations.localeOf(context).toString();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statistics_statistics,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Account filter pills ─────────────────────────────────────
          if (filterableAccounts.length > 1) ...[
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  FilterPill(
                    label: l10n.statistics_allAccounts,
                    color: cs.primary,
                    selected: _filterAccountId == null,
                    onTap: () {
                      AppHaptics.tap(context, HapticStrength.selection);
                      setState(() => _filterAccountId = null);
                    },
                  ),
                  ...filterableAccounts.map((a) => Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: FilterPill(
                          label: a.name,
                          color: Color(a.colorValue),
                          selected: _filterAccountId == a.id,
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.selection);
                            setState(() => _filterAccountId = a.id);
                          },
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── Month nav (RTL-safe) ─────────────────────────────────────
          PeriodNavigatorBar(
            label: DateFormat.yMMMM(localeName).format(_month),
            onPrevious: () {
              AppHaptics.tap(context, HapticStrength.selection);
              setState(() => _month = DateTime(_month.year, _month.month - 1));
            },
            onNext: () {
              AppHaptics.tap(context, HapticStrength.selection);
              setState(() => _month = DateTime(_month.year, _month.month + 1));
            },
          ),
          const SizedBox(height: 12),

          // ── Summary cards ─────────────────────────────────────────────
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_income,
                    value: fmt(_income),
                    color: okCol,
                    isDark: isDark)),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_expenses,
                    value: fmt(_expense),
                    color: errCol,
                    isDark: isDark)),
            const SizedBox(width: 8),
            Expanded(
                child: _StatCard(
                    label: l10n.statistics_net,
                    value: fmt(_income - _expense),
                    color: _income >= _expense ? netCol : warnCol,
                    isDark: isDark)),
          ]),
          const SizedBox(height: 16),

          // ── 6-month bar chart ─────────────────────────────────────────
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
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  _filterAccountId != null
                      ? l10n.statistics_6MonthOverviewAccount(
                          app.accountById(_filterAccountId!)?.name ?? '')
                      : l10n.statistics_6MonthOverview,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 4),
              Row(children: [
                _Legend(
                    color: okCol,
                    label: l10n.statistics_income),
                const SizedBox(width: 12),
                _Legend(
                    color: errCol,
                    label: l10n.statistics_expense),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                height: 160,
                child: RepaintBoundary(
                  child: BarChart(BarChartData(
                    barGroups: _barGroups,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 22,
                          getTitlesWidget: (val, _) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= _months.length) {
                              return const SizedBox();
                            }
                            return Text(
                              DateFormat.MMM(localeName).format(_months[idx]),
                              style: const TextStyle(fontSize: 10),
                            );
                          },
                        ),
                      ),
                    ),
                  )),
                ),
              ),
            ]),
          )),
          const SizedBox(height: 16),

          // ── Expense pie ───────────────────────────────────────────────
          if (_expBycat.isNotEmpty)
            Builder(builder: (context) {
              final entries = _expBycat.entries.toList();
              final chartColors = exactCategoryChartColors(
                entries
                    .map((e) =>
                        app.categoryById(_expBycatId[e.key] ?? '')?.colorValue)
                    .toList(),
              );
              return Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainer
                      .withValues(alpha: isDark ? 0.45 : 0.65),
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.statistics_expensesByCategory,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14)),
                            const SizedBox(height: 10),
                            FintechSegmentedControl<bool>(
                              selectedValue: _bySubcategory,
                              activeColor: cs.primary,
                              activeTextColor: onColorFor(cs.primary),
                              onValueChanged: (v) {
                                AppHaptics.tap(
                                    context, HapticStrength.selection);
                                setState(() => _bySubcategory = v);
                              },
                              items: [
                                FintechSegmentItem<bool>(
                                  value: false,
                                  label: l10n.statistics_byCategory,
                                ),
                                FintechSegmentItem<bool>(
                                  value: true,
                                  label: l10n.statistics_bySubcategory,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 200,
                          child: RepaintBoundary(
                            child: PieChart(PieChartData(
                              sections: entries.asMap().entries.map((e) {
                                final color = chartColors[e.key];
                                final pct = _expense > 0
                                    ? (e.value.value / _expense * 100)
                                    : 0.0;
                                return PieChartSectionData(
                                  value: e.value.value,
                                  color: color,
                                  radius: 60,
                                  title: '${pct.toStringAsFixed(0)}%',
                                  titleStyle: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: onColorFor(color)),
                                );
                              }).toList(),
                              sectionsSpace: 2,
                              centerSpaceRadius: 32,
                            )),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Legend with category-matched color bars
                        ...entries.asMap().entries.map((e) {
                          final color = chartColors[e.key];
                          final pct = _expense > 0
                              ? (e.value.value / _expense * 100)
                              : 0.0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(e.value.key,
                                          style: const TextStyle(fontSize: 11)),
                                    ),
                                    Text(
                                      '${fmt(e.value.value)} · ${pct.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: color,
                                      ),
                                    ),
                                  ]),
                                  const SizedBox(height: 3),
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                        start: 16),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: LinearProgressIndicator(
                                        value: (pct / 100).clamp(0.0, 1.0),
                                        minHeight: 3,
                                        backgroundColor:
                                            color.withValues(alpha: 0.14),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                color),
                                      ),
                                    ),
                                  ),
                                ]),
                          );
                        }),
                      ]),
                ),
              );
            }),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool isDark;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.isDark});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.16 : 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: isDark ? 0.35 : 0.2))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: color, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w800, color: color)),
        ]),
      );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ]);
}
