// note: Net worth dashboard aggregating liquid accounts, certificates, physical assets, lent/borrowed balances, and historical trend charts.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/net_worth_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';
import 'assets_screen.dart';
import 'certificates_screen.dart';
import 'loans_screen.dart';
import 'lended_screen.dart';
import 'wishlist_screen.dart';

// ── class NetWorthScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for NetWorthScreen.
class NetWorthScreen extends StatefulWidget {
  const NetWorthScreen({super.key});

  @override
  State<NetWorthScreen> createState() => _NetWorthScreenState();
}

// ── class _NetWorthScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _NetWorthScreenState.
class _NetWorthScreenState extends State<NetWorthScreen> {
  String _selectedRange = '30D';
  bool _showAllHistory = false;

  void _jumpToAccountsTab(AppProvider app, {int subTab = 0}) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    app.tabIndexNotifier.value = 3;
    app.accountsTabNotifier.value = subTab;
  }

  static final DateFormat _isoFmt = DateFormat('yyyy-MM-dd');
  static final DateFormat _historyFmt = DateFormat('EEE, d MMM yyyy');

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final okColor = successColor(brightness);
    final app = context.watch<AppProvider>();

    final currency = app.settings.currency;
    final hide = app.settings.hideBalance;
    String fmt(double v) => formatAmountMasked(v, currency, hide);

    // Single-pass wealth aggregation
    final wealth = app.wealthSummary;
    final totalAssets = wealth.totalAssets;
    final totalLiabilities = wealth.totalLiabilities;
    final liveNetWorth = wealth.netWorth;
    final snapshots = app.netWorthSnapshots;

    // Filter snapshots based on selected time range
    final now = DateTime.now();
    DateTime? cutoff;
    switch (_selectedRange) {
      case '7D':
        cutoff = now.subtract(const Duration(days: 7));
        break;
      case '30D':
        cutoff = now.subtract(const Duration(days: 30));
        break;
      case '90D':
        cutoff = now.subtract(const Duration(days: 90));
        break;
      case '1Y':
        cutoff = DateTime(now.year - 1, now.month, now.day);
        break;
      case 'ALL':
      default:
        cutoff = null;
        break;
    }

    final filteredSnaps = cutoff == null
        ? snapshots.toList()
        : snapshots.where((s) {
            final d = DateTime.tryParse(s.date);
            return d != null && !d.isBefore(cutoff!);
          }).toList();

    // Chart points: filtered snapshots + live current point
    final chartPoints = <_ChartDataPoint>[];
    for (final s in filteredSnaps) {
      final converted = s.currency == currency
          ? s.netWorth
          : app.convertToMain(s.netWorth, s.currency);
      chartPoints.add(_ChartDataPoint(date: s.date, value: converted));
    }
    final todayStr = _isoFmt.format(now);
    if (chartPoints.isEmpty || chartPoints.last.date != todayStr) {
      chartPoints.add(_ChartDataPoint(date: todayStr, value: liveNetWorth));
    } else {
      // Update today's live point value in chart
      chartPoints[chartPoints.length - 1] =
          _ChartDataPoint(date: todayStr, value: liveNetWorth);
    }

    final spots = <FlSpot>[];
    for (int i = 0; i < chartPoints.length; i++) {
      spots.add(FlSpot(i.toDouble(), chartPoints[i].value));
    }

    final netWorthColor = liveNetWorth >= 0 ? cs.primary : cs.error;
    final debtRatio = totalAssets > 0
        ? ((totalLiabilities / totalAssets) * 100).clamp(0.0, 100.0)
        : (totalLiabilities > 0 ? 100.0 : 0.0);

    // Render Scaffold layout container.
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.netWorth_title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FintechCircleButton(
              icon: Icons.camera_alt_outlined,
              tooltip: l10n.netWorth_recordSnapshot,
              onPressed: () async {
                AppHaptics.tap(context, HapticStrength.light);
                await app.recordNetWorthSnapshot();
                if (context.mounted) {
                  showAppSnackbar(
                    context,
                    '${l10n.netWorth_current}: ${fmt(liveNetWorth)} (${l10n.netWorth_snapshotRecorded})',
                  );
                }
              },
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
        children: [
          // ── Hero Card: Live Net Worth ─────────────────────────────
          FintechHeroCard(
            accentColor: kCertificateColor,
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.netWorth_current.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    StatusBadge(
                      label: totalLiabilities == 0
                          ? l10n.netWorth_debtFree
                          : '${l10n.netWorth_debtRatio}: ${debtRatio.toStringAsFixed(0)}%',
                      color: totalLiabilities == 0 ? okColor : cs.error,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  fmt(liveNetWorth),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: netWorthColor,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: okColor.withValues(alpha: isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: okColor.withValues(alpha: isDark ? 0.35 : 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.arrow_upward_rounded,
                                    size: 14, color: okColor),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    l10n.netWorth_totalAssets,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          cs.onSurface.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              fmt(totalAssets),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: okColor,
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
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: cs.errorContainer.withValues(alpha: isDark ? 0.25 : 0.35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: cs.error.withValues(alpha: isDark ? 0.35 : 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.arrow_downward_rounded,
                                    size: 14, color: cs.error),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    l10n.netWorth_totalLiabilities,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          cs.onSurface.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              fmt(totalLiabilities),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: cs.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Net Worth Trend Chart Card ────────────────────────────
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
                      Text(
                        l10n.netWorth_trend,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      // Time range segmented filter chips
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: ['7D', '30D', '90D', '1Y', 'ALL'].map((r) {
                          final selected = _selectedRange == r;
                          final label = switch (r) {
                            '7D' => l10n.netWorth_range7D,
                            '30D' => l10n.netWorth_range30D,
                            '90D' => l10n.netWorth_range90D,
                            '1Y' => l10n.netWorth_range1Y,
                            _ => l10n.netWorth_rangeAll,
                          };
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(start: 4),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                AppHaptics.tap(context, HapticStrength.light);
                                setState(() => _selectedRange = r);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? cs.primary
                                      : cs.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? cs.onPrimary
                                        : cs.onSurface.withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (spots.length <= 1) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 18, color: cs.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.netWorth_noHistory,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    height: 190,
                    child: RepaintBoundary(
                      child: LineChart(
                      LineChartData(
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: spots.length > 2,
                            curveSmoothness: 0.25,
                            color: cs.primary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: spots.length < 15,
                              getDotPainter: (spot, pct, bar, index) =>
                                  FlDotCirclePainter(
                                radius: 3,
                                color: cs.surface,
                                strokeWidth: 2,
                                strokeColor: cs.primary,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  cs.primary.withValues(alpha: 0.22),
                                  cs.primary.withValues(alpha: 0.0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: cs.outlineVariant.withValues(alpha: 0.25),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        lineTouchData: LineTouchData(
                          enabled: true,
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipColor: (_) =>
                                cs.inverseSurface.withValues(alpha: 0.9),
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((tSpot) {
                                final idx = tSpot.x.toInt();
                                if (idx >= 0 && idx < chartPoints.length) {
                                  final pt = chartPoints[idx];
                                  final dateStr = pt.date;
                                  return LineTooltipItem(
                                    '$dateStr\n${fmt(pt.value)}',
                                    TextStyle(
                                      color: cs.onInverseSurface,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  );
                                }
                                return null;
                              }).toList();
                          },
                        ),
                      ),
                    ),
                    ),
                  ),
                ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Quick Navigation Shortcuts ────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: hairlineBorderColor(cs),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _QuickNavButton(
                    icon: Icons.account_balance_wallet_outlined,
                    label: l10n.backup_accounts,
                    onTap: () => _jumpToAccountsTab(app, subTab: 0),
                  ),
                  _QuickNavButton(
                    icon: Icons.inventory_2_outlined,
                    label: l10n.backup_assets,
                    onTap: () => Navigator.push(
                      context,
                      ExpensyRoute(builder: (_) => const AssetsScreen()),
                    ),
                  ),
                  _QuickNavButton(
                    icon: Icons.account_balance_outlined,
                    label: l10n.backup_loans,
                    onTap: () => Navigator.push(
                      context,
                      ExpensyRoute(builder: (_) => const LoansScreen()),
                    ),
                  ),
                  _QuickNavButton(
                    icon: Icons.handshake_outlined,
                    label: l10n.netWorth_lentDebts,
                    onTap: () => Navigator.push(
                      context,
                      ExpensyRoute(builder: (_) => const LendedScreen()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Assets Breakdown Card ─────────────────────────────────
          _SectionBreakdownCard(
            title: l10n.netWorth_assetBreakdown,
            totalFormatted: fmt(totalAssets),
            isAsset: true,
            items: [
              _BreakdownItem(
                icon: Icons.account_balance_wallet_outlined,
                color: kCertificateColor,
                label: l10n.netWorth_liquidCash,
                amountFormatted: fmt(wealth.liquidAssets),
                percentage: totalAssets > 0
                    ? wealth.liquidAssets / totalAssets
                    : 0,
                onTap: () => _jumpToAccountsTab(app, subTab: 0),
              ),
              if (wealth.goldAssets > 0)
                _BreakdownItem(
                  icon: Icons.diamond_outlined,
                  color: kGoldColor,
                  label: l10n.netWorth_goldValuation,
                  amountFormatted: fmt(wealth.goldAssets),
                  percentage: totalAssets > 0
                      ? wealth.goldAssets / totalAssets
                      : 0,
                  onTap: () => _jumpToAccountsTab(app, subTab: 0),
                ),
              _BreakdownItem(
                icon: Icons.inventory_2_outlined,
                color: kAssetsColor,
                label: l10n.netWorth_fixedAssets,
                amountFormatted: fmt(wealth.fixedAssets),
                percentage: totalAssets > 0
                    ? wealth.fixedAssets / totalAssets
                    : 0,
                onTap: () => Navigator.push(
                  context,
                  ExpensyRoute(builder: (_) => const AssetsScreen()),
                ),
              ),
              if (wealth.certificates > 0)
                _BreakdownItem(
                  icon: Icons.workspace_premium_outlined,
                  color: kCertificateColor,
                  label: l10n.certificates_title,
                  amountFormatted: fmt(wealth.certificates),
                  percentage: totalAssets > 0
                      ? wealth.certificates / totalAssets
                      : 0,
                  onTap: () => Navigator.push(
                    context,
                    ExpensyRoute(builder: (_) => const CertificatesScreen()),
                  ),
                ),
              if (wealth.savingsGoals > 0)
                _BreakdownItem(
                  icon: Icons.savings_outlined,
                  color: okColor,
                  label: l10n.backup_savingsGoals,
                  amountFormatted: fmt(wealth.savingsGoals),
                  percentage: totalAssets > 0
                      ? wealth.savingsGoals / totalAssets
                      : 0,
                  onTap: () => Navigator.push(
                    context,
                    ExpensyRoute(builder: (_) => const WishlistScreen()),
                  ),
                ),
              if (wealth.lentReceivables > 0)
                _BreakdownItem(
                  icon: Icons.handshake_outlined,
                  color: cs.primary,
                  label: l10n.netWorth_moneyLent,
                  amountFormatted: fmt(wealth.lentReceivables),
                  percentage: totalAssets > 0
                      ? wealth.lentReceivables / totalAssets
                      : 0,
                  onTap: () => Navigator.push(
                    context,
                    ExpensyRoute(builder: (_) => const LendedScreen()),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Liabilities Breakdown Card ────────────────────────────
          _SectionBreakdownCard(
            title: l10n.netWorth_liabilityBreakdown,
            totalFormatted: fmt(totalLiabilities),
            isAsset: false,
            items: totalLiabilities <= 0
                ? []
                : [
                    if (wealth.creditDebt > 0)
                      _BreakdownItem(
                        icon: Icons.credit_card_outlined,
                        color: kWarningColor,
                        label: l10n.netWorth_creditDebt,
                        amountFormatted: fmt(wealth.creditDebt),
                        percentage: totalLiabilities > 0
                            ? wealth.creditDebt / totalLiabilities
                            : 0,
                        onTap: () => _jumpToAccountsTab(app, subTab: 1),
                      ),
                    if (wealth.loanDebt > 0)
                      _BreakdownItem(
                        icon: Icons.account_balance_outlined,
                        color: const Color(0xFF7B1FA2),
                        label: l10n.netWorth_loanDebt,
                        amountFormatted: fmt(wealth.loanDebt),
                        percentage: totalLiabilities > 0
                            ? wealth.loanDebt / totalLiabilities
                            : 0,
                        onTap: () => Navigator.push(
                          context,
                          ExpensyRoute(builder: (_) => const LoansScreen()),
                        ),
                      ),
                    if (wealth.borrowedPayables > 0)
                      _BreakdownItem(
                        icon: Icons.money_off_outlined,
                        color: kDangerColor,
                        label: l10n.netWorth_moneyBorrowed,
                        amountFormatted: fmt(wealth.borrowedPayables),
                        percentage: totalLiabilities > 0
                            ? wealth.borrowedPayables / totalLiabilities
                            : 0,
                        onTap: () => Navigator.push(
                          context,
                          ExpensyRoute(builder: (_) => const LendedScreen()),
                        ),
                      ),
                  ],
          ),
          const SizedBox(height: 16),

          // ── Snapshot History ──────────────────────────────────────
          if (snapshots.isNotEmpty) ...[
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
                        Text(
                          l10n.netWorth_history,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (snapshots.length > 5)
                          TextButton(
                            onPressed: () {
                              AppHaptics.tap(context, HapticStrength.light);
                              setState(() => _showAllHistory = !_showAllHistory);
                            },
                            child: Text(
                              _showAllHistory
                                  ? l10n.netWorth_showLess
                                  : l10n.netWorth_showAll(snapshots.length),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildHistorySection(
                      snapshots.reversed.toList(),
                      _showAllHistory ? snapshots.length : 5,
                      fmt,
                      cs,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistorySection(
    List<NetWorthSnapshot> list,
    int count,
    String Function(double) fmt,
    ColorScheme cs,
  ) {
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final okColor = successColor(Theme.of(context).brightness);
    final displayCount = count.clamp(0, list.length);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayCount,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: cs.outlineVariant.withValues(alpha: 0.2),
      ),
      itemBuilder: (context, i) {
        final snap = list[i];
        final parsedDate = DateTime.tryParse(snap.date);
        final dateText =
            parsedDate != null ? _historyFmt.format(parsedDate) : snap.date;

        final convertedNw = app.convertToMain(snap.netWorth, snap.currency);
        final convertedAssets =
            app.convertToMain(snap.totalAssets, snap.currency);
        final convertedAccounts =
            app.convertToMain(snap.totalAccounts, snap.currency);

        double? delta;
        if (i + 1 < displayCount) {
          final prev = list[i + 1];
          delta = convertedNw - app.convertToMain(prev.netWorth, prev.currency);
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l10n.netWorth_snapBreakdown(
                        fmt(convertedAssets),
                        fmt(convertedAccounts),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: cs.onSurface.withValues(alpha: 0.55),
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
                    fmt(convertedNw),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: convertedNw >= 0 ? cs.primary : cs.error,
                    ),
                  ),
                  if (delta != null && delta.abs() > 0.01)
                    Text(
                      app.settings.hideBalance
                          ? kMaskedBalance
                          : '${delta >= 0 ? '+' : ''}${fmt(delta)}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: delta >= 0 ? okColor : cs.error,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── class _ChartDataPoint ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _ChartDataPoint.
class _ChartDataPoint {
  final String date;
  final double value;
  const _ChartDataPoint({required this.date, required this.value});
}

// ── class _QuickNavButton ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _QuickNavButton.
class _QuickNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickNavButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: cs.primary),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── class _BreakdownItem ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _BreakdownItem.
class _BreakdownItem {
  final IconData icon;
  final Color color;
  final String label;
  final String amountFormatted;
  final double percentage;
  final VoidCallback onTap;

  const _BreakdownItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.amountFormatted,
    required this.percentage,
    required this.onTap,
  });
}

// ── class _SectionBreakdownCard ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _SectionBreakdownCard.
class _SectionBreakdownCard extends StatelessWidget {
  final String title;
  final String totalFormatted;
  final bool isAsset;
  final List<_BreakdownItem> items;

  const _SectionBreakdownCard({
    required this.title,
    required this.totalFormatted,
    required this.isAsset,
    required this.items,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isAsset
        ? (isDark ? const Color(0xFF81C784) : kSuccessColor)
        : cs.error;

    // Render Container layout container.
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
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
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  totalFormatted,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline_rounded,
                          size: 18, color: kSuccessColor),
                      const SizedBox(width: 8),
                      Text(
                        l10n.netWorth_zeroLiabilities,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Proportional distribution bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 6,
                  child: Row(
                    children: items.map((it) {
                      final flex = (it.percentage * 1000).toInt();
                      if (flex <= 0) return const SizedBox();
                      return Expanded(
                        flex: flex,
                        child: Container(color: it.color),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ...items.map((it) {
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    it.onTap();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8, horizontal: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: it.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(it.icon, size: 18, color: it.color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            it.label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              it.amountFormatted,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${(it.percentage * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          size: 18,
                          color: cs.onSurface.withValues(alpha: 0.4),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
