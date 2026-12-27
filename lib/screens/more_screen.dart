// note: Secondary navigation hub providing quick access to financial tools, analytics, debt trackers, and app settings.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/more_screen.dart
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../utils/nav_metrics.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';
import 'statistics_screen.dart';
import 'insights_screen.dart';
import 'net_worth_screen.dart';
import 'yearly_analysis_screen.dart';
import 'financial_calendar_screen.dart';

import 'currency_converter_screen.dart';
import 'wishlist_screen.dart';
import 'lended_screen.dart';
import 'assets_screen.dart';
import 'categories_screen.dart';
import 'loans_screen.dart';
import 'certificates_screen.dart';
import 'invoices_screen.dart';
import 'export_screen.dart';
import 'backup_screen.dart';
import 'settings_screen.dart';

// ── class MoreScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for MoreScreen.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final app = context.watch<AppProvider>();

    final tabTeal = tabAccentColor(5, brightness);

    final wishlistLen = app.wishlist.where((w) => !w.isPurchased).length;
    final lendedLen = app.lended.where((l) => !l.isSettled).length;
    final assetsLen = app.assets.length;
    final categoriesLen = app.userCategories.length;
    final loansLen = app.loans.where((l) => !l.isSettled).length;

    final sections = [
      // ── Section 1: Financial Tools ─────────────────────────────────────────
      _Section(
        title: l10n.more_sectionTools,
        items: [
          _Item(
            icon: Icons.currency_exchange_rounded,
            label: l10n.more_currencyConverter,
            sub: l10n.more_currencyConverterSub,
            color: wrappedAccentColor(brightness),
            screen: const CurrencyConverterScreen(),
          ),
          _Item(
            icon: Icons.star_outline_rounded,
            label: l10n.more_wishlist,
            sub: l10n.more_wishlistSub(wishlistLen),
            color: wishlistAccentColor(brightness),
            screen: const WishlistScreen(),
          ),
          _Item(
            icon: Icons.handshake_outlined,
            label: l10n.more_lentMoney,
            sub: l10n.more_lentMoneySub(lendedLen),
            color: lendedAccentColor(brightness),
            screen: const LendedScreen(),
          ),
          _Item(
            icon: Icons.inventory_2_outlined,
            label: l10n.more_assets,
            sub: l10n.more_assetsSub(assetsLen),
            color: assetsColor(brightness),
            screen: const AssetsScreen(),
          ),
          _Item(
            icon: Icons.account_balance_outlined,
            label: l10n.more_loans,
            sub: l10n.more_loansSub(loansLen),
            color: loanAccentColor(brightness),
            screen: const LoansScreen(),
          ),
          _Item(
            icon: Icons.card_membership_rounded,
            label: l10n.certificates_title,
            sub: l10n.more_activeCount(
              app.certificates.where((c) => !c.isSettled).length,
            ),
            color: tabTeal,
            screen: const CertificatesScreen(),
          ),
          _Item(
            icon: Icons.document_scanner_outlined,
            label: l10n.invoices_navLabel,
            sub: l10n.invoices_navSub(app.invoices.length),
            color: invoiceAccentColor(brightness),
            screen: const InvoicesScreen(),
          ),
        ],
      ),

      // ── Section 2: Analytics & Insights ────────────────────────────────────
      _Section(
        title: l10n.more_sectionAnalytics,
        items: [
          _Item(
            icon: Icons.account_balance_rounded,
            label: l10n.netWorth_title,
            sub: l10n.netWorth_subtitle,
            color: tabTeal,
            screen: const NetWorthScreen(),
          ),
          _Item(
            icon: Icons.bar_chart_outlined,
            label: l10n.more_statistics,
            sub: l10n.more_statisticsSub,
            color: assetsColor(brightness),
            screen: const StatisticsScreen(),
          ),
          _Item(
            icon: Icons.insights_outlined,
            label: l10n.more_insights,
            sub: l10n.more_insightsSub,
            color: isDark ? const Color(0xFF4DD0E1) : const Color(0xFF00838F),
            screen: const InsightsScreen(),
          ),
          _Item(
            icon: Icons.calendar_month_outlined,
            label: l10n.more_yearlyAnalysis,
            sub: l10n.more_yearlyAnalysisSub,
            color: successColor(brightness),
            screen: const YearlyAnalysisScreen(),
          ),
          _Item(
            icon: Icons.calendar_today_rounded,
            label: l10n.calendar_title,
            sub: l10n.calendar_subtitle,
            color: warningColor(brightness),
            screen: const FinancialCalendarScreen(),
          ),
        ],
      ),

      // ── Section 3: Preferences & Data ──────────────────────────────────────
      _Section(
        title: l10n.more_sectionPreferences,
        items: [
          _Item(
            icon: Icons.label_outline_rounded,
            label: l10n.more_categories,
            sub: l10n.more_categoriesSub(categoriesLen),
            color: tabTeal,
            screen: const CategoriesScreen(),
          ),
          _Item(
            icon: Icons.save_alt_outlined,
            label: l10n.more_exportTransactions,
            sub: l10n.more_exportTransactionsSub,
            color: isDark ? const Color(0xFF4DD0E1) : const Color(0xFF00838F),
            screen: const ExportScreen(),
          ),
          _Item(
            icon: Icons.backup_outlined,
            label: l10n.more_backupRestore,
            sub: l10n.more_backupRestoreSub,
            color: isDark ? const Color(0xFF90A4AE) : const Color(0xFF37474F),
            screen: const BackupScreen(),
          ),
        ],
      ),
    ];

    final totalTools = sections.fold<int>(0, (sum, s) => sum + s.items.length);

    // Render Scaffold layout container.
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            FintechHeader(
              title: l10n.more_more,
              subtitle: l10n.more_toolsSubtitle(totalTools),
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 16, 8),
              actions: [
                FintechCircleButton(
                  icon: Icons.settings_outlined,
                  tooltip: l10n.more_settings,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    Navigator.push(context, ExpensyRoute(builder: (_) => const SettingsScreen()));
                  },
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: _buildNetWorthHero(context, app, tabTeal, isDark),
                    ),
                  ),
                  if (app.shouldShowBackupNudge)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                        child: _buildBackupNudgeCard(context, app, brightness),
                      ),
                    ),
                  for (final section in sections) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 16, 10),
                        child: Text(
                          section.title.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: tabTeal,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.36,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildCard(context, section.items[index], isDark),
                          childCount: section.items.length,
                        ),
                      ),
                    ),
                  ],
                  SliverToBoxAdapter(
                    child: SizedBox(height: NavMetrics.scrollBottomPadding(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackupNudgeCard(
    BuildContext context,
    AppProvider app,
    Brightness brightness,
  ) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final accent = warningColor(brightness);
    final isNever = app.settings.lastManualBackupMs <= 0;

    return FintechCard(
      borderColor: accent.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: brightness == Brightness.dark ? 0.2 : 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(Icons.backup_outlined, color: accent, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isNever
                          ? l10n.more_backupNudgeNeverTitle
                          : l10n.more_backupNudgeOldTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.more_backupNudgeBody,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  final dismissUntil = DateTime.now()
                      .add(const Duration(days: 7))
                      .millisecondsSinceEpoch;
                  app.updateSetting('backupNudgeDismissedUntilMs', dismissUntil);
                },
                child: Text(l10n.more_dismiss),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: onColorFor(accent),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.selection);
                  Navigator.push(
                    context,
                    ExpensyRoute(builder: (_) => const BackupScreen()),
                  );
                },
                child: Text(l10n.backup_backUpNow),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper method `_buildNetWorthHero`: handles user action or computes derived UI state.
  Widget _buildNetWorthHero(BuildContext context, AppProvider app, Color tabTeal, bool isDark) {
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final wealth = app.wealthSummary;
    final cur = app.settings.currency;
    final hide = app.settings.hideBalance;

    return FintechHeroCard(
      accentColor: tabTeal,
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        Navigator.push(context, ExpensyRoute(builder: (_) => const NetWorthScreen()));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(
                label: l10n.more_totalWealthCaps,
                color: tabTeal,
                icon: Icons.account_balance_rounded,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.netWorth_title,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tabTeal,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    size: 16,
                    color: tabTeal,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatAmountMasked(wealth.netWorth, cur, hide),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 3),
          Text(
            l10n.more_liveNetWorthSub,
            style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.55)),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: successColor(brightness),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.more_assetsAmount(
                            formatAmountMasked(wealth.totalAssets, cur, hide),
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 12,
                  width: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: dangerColor(brightness),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.more_liabilitiesAmount(
                            formatAmountMasked(wealth.totalLiabilities, cur, hide),
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method `_buildCard`: handles user action or computes derived UI state.
  Widget _buildCard(BuildContext context, _Item item, bool isDark) {
    final cs = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // Render Container layout container.
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hairlineBorderColor(cs),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            AppHaptics.tap(context, HapticStrength.selection);
            Navigator.push(context, ExpensyRoute(builder: (_) => item.screen));
          },
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: isDark ? 0.2 : 0.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(item.icon, color: item.color, size: 20),
                    ),
                    const Spacer(),
                    Icon(
                      isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                      size: 18,
                      color: cs.onSurface.withValues(alpha: 0.3),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── class _Section ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _Section.
class _Section {
  final String title;
  final List<_Item> items;
  const _Section({required this.title, required this.items});
}

// ── class _Item ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _Item.
class _Item {
  final IconData icon;
  final String label, sub;
  final Color color;
  final Widget screen;
  const _Item({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
    required this.screen,
  });
}
