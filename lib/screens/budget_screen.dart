// note: Category & global budget management screen with rollover tracking, pace indicators, and historical period comparisons.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/budget_screen.dart
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/savings_goal_sheet.dart';
import '../widgets/app_numeric_keypad.dart';
import 'savings_goal_detail_screen.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../utils/nav_metrics.dart';

// ── class BudgetScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for BudgetScreen.
class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  // Helper method `_openSheet`: handles user action or computes derived UI state.
  static void _openSheet(BuildContext context, {Budget? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BudgetSheet(existing: existing),
    );
  }

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

// ── class _BudgetScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _BudgetScreenState.
class _BudgetScreenState extends State<BudgetScreen> {
  int _tabIndex = 0; // 0 = Budgets, 1 = Goals

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs  = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final hide = app.settings.hideBalance;
    final tabRose = tabAccentColor(4, brightness);
    final success = successColor(brightness);
    final danger = dangerColor(brightness);
    final warning = warningColor(brightness);
    final cur = app.settings.currency;

    final nonOverlap = app.nonOverlappingBudgets;
    final overCount = app.budgets.where((b) => app.budgetStats(b).exceeded).length;
    double totalBudgeted = 0.0;
    double totalSpent = 0.0;
    double totalMonthlyBudgets = 0.0;
    for (final b in nonOverlap) {
      final st = app.budgetStats(b);
      totalBudgeted += st.effectiveAllowance;
      totalSpent += st.spent;
      totalMonthlyBudgets += b.period == 'weekly'
          ? st.effectiveAllowance * 52.0 / 12.0
          : st.effectiveAllowance;
    }
    final overallPacing = app.overallMonthlyBudgetPacing();

    // Calculate total monthly recurring income in main currency (excluding ended & paused)
    final recurringIncomes = app.recurring.where((r) =>
        !r.isTransfer &&
        r.paymentType == 'income' &&
        !r.isEnded &&
        !r.isPaused &&
        !r.isInstallmentEnded);
    double totalMonthlyIncome = 0.0;
    for (final r in recurringIncomes) {
      final accCur = app.accountById(r.accountId)?.currency ?? cur;
      totalMonthlyIncome += app.convertToMain(r.monthlyEquivalent(), accCur);
    }

    final leftToSpend = totalMonthlyIncome - totalMonthlyBudgets;

    final goals = app.savingsGoals;
    final totalSaved = app.totalSaved;
    final totalTarget = goals.fold(0.0, (s, g) => s + app.convertToMain(g.targetAmount, g.currency));
    final goalsProgress = totalTarget > 0 ? (totalSaved / totalTarget).clamp(0.0, 1.0) : 0.0;
    final budgetProgress = totalBudgeted > 0 ? (totalSpent / totalBudgeted).clamp(0.0, 1.0) : 0.0;

    // Render Scaffold layout container.
    return Scaffold(
      body: Column(
        children: [
          // ── Transparent Edge-to-Edge Header ────────────────────────
          FintechHeader(
            title: l10n.budget_budgetsAndGoals,
            subtitle: l10n.budget_goalsCountSubtitle(
              app.budgets.length,
              goals.length,
            ),
          ),

          // ── Elevated Budget & Pacing Hero Card ──────────────────────
          FintechHeroCard(
            accentColor: tabRose,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: _tabIndex == 0
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(
                            label: l10n.budget_budgets.toUpperCase(),
                            color: tabRose,
                            icon: Icons.speed_rounded,
                          ),
                          if (overallPacing != null)
                            StatusBadge(
                              label: overallPacing.isOnTrack
                                  ? l10n.pacing_onTrack
                                  : (overallPacing.isCaution
                                      ? l10n.pacing_fast
                                      : l10n.pacing_alert),
                              color: overallPacing.isOnTrack
                                  ? success
                                  : (overallPacing.isCaution
                                      ? warning
                                      : danger),
                            )
                          else if (overCount > 0)
                            StatusBadge(
                              label: l10n.budget_overLimit,
                              color: danger,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              formatAmountMasked(
                                overallPacing != null
                                    ? overallPacing.safeDailyAllowance
                                    : leftToSpend,
                                cur,
                                hide,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            overallPacing != null
                                ? l10n.common_perDay
                                : l10n.budget_leftToSpend.toLowerCase(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: budgetProgress,
                          minHeight: 6,
                          backgroundColor: cs.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            budgetProgress >= 1.0 ? danger : tabRose,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              '${l10n.budget_spent}: ${formatAmountMasked(totalSpent, cur, hide)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurface.withValues(alpha: 0.6)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${l10n.budget_budgeted}: ${formatAmountMasked(totalBudgeted, cur, hide)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurface.withValues(alpha: 0.6)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(
                            label: l10n.budget_savingsGoalsCaps,
                            color: tabRose,
                            icon: Icons.savings_outlined,
                          ),
                          Text(
                            l10n.budget_percentSaved(
                              (goalsProgress * 100).toStringAsFixed(0),
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: tabRose,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        formatAmountMasked(totalSaved, cur, hide),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.budget_ofTarget(formatAmountMasked(totalTarget, cur, hide)),
                        style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.55)),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: goalsProgress,
                          minHeight: 6,
                          backgroundColor: cs.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(success),
                        ),
                      ),
                    ],
                  ),
          ),

          // ── Pill Segmented Control (Budgets / Goals) ────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: FintechSegmentedControl<int>(
              activeColor: tabRose,
              selectedValue: _tabIndex,
              onValueChanged: (val) => setState(() => _tabIndex = val),
              items: [
                FintechSegmentItem<int>(
                  value: 0,
                  label: l10n.budget_budgets,
                  icon: Icons.pie_chart_outline_rounded,
                  badge: '${app.budgets.length}',
                ),
                FintechSegmentItem<int>(
                  value: 1,
                  label: l10n.budget_goalsTab,
                  icon: Icons.savings_outlined,
                  badge: '${goals.length}',
                ),
              ],
            ),
          ),

          // ── Tab Content ─────────────────────────────────────────────
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _tabIndex == 0
                  ? (app.budgets.isEmpty
                      ? EmptyState(
                          icon: Icons.account_balance_wallet_outlined,
                          message: l10n.budget_noBudgetsYet,
                          subMessage: l10n.budget_tapToAddBudget,
                        )
                      : ListView.builder(
                          key: const ValueKey('budgets_list'),
                          padding: EdgeInsets.fromLTRB(14, 4, 14, NavMetrics.scrollBottomPadding(context)),
                          itemCount: app.budgets.length,
                          itemBuilder: (_, i) => _BudgetCard(
                            budget: app.budgets[i],
                            app: app,
                          ),
                        ))
                  : (goals.isEmpty
                      ? EmptyState(
                          icon: Icons.savings_outlined,
                          message: l10n.savings_noGoalsYet,
                          subMessage: l10n.savings_tapToAddGoal,
                        )
                      : ListView.builder(
                          key: const ValueKey('goals_list'),
                          padding: EdgeInsets.fromLTRB(14, 4, 14, NavMetrics.scrollBottomPadding(context)),
                          itemCount: goals.length,
                          itemBuilder: (_, i) => _GoalCard(
                            goal: goals[i],
                            app: app,
                          ),
                        )),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: NavAwareFabLocation(
        bottomOffset: NavMetrics.fabBottomOffset(context),
      ),
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        color: tabRose,
        items: [
          ExpandableFabItem(
            label: l10n.budget_addBudget,
            icon: Icons.pie_chart_rounded,
            color: tabRose,
            onTap: () => BudgetScreen._openSheet(context),
          ),
          ExpandableFabItem(
            label: l10n.budget_addGoal,
            icon: Icons.savings_rounded,
            color: tabRose,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const SavingsGoalSheet(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Budget card ───────────────────────────────────────────────────────────────
class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final AppProvider app;
  const _BudgetCard({required this.budget, required this.app});

  // Helper method `_barColor`: handles user action or computes derived UI state.
  Color _barColor(double progress, ColorScheme cs, Brightness brightness) {
    if (progress >= 1.0) return dangerColor(brightness);
    if (progress >= 0.75) return warningColor(brightness);
    return cs.primary;
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs        = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final hide      = app.settings.hideBalance;
    final cat       = app.categoryById(budget.categoryId);
    final st        = app.budgetStats(budget);
    final spent     = st.spent;
    final allowance = st.effectiveAllowance;
    final rollover  = st.rollover;
    final progress  = st.progress;
    final exceeded  = st.exceeded;
    final barColor  = _barColor(progress, cs, brightness);
    final cur       = app.settings.currency;
    final pacing    = st.pacing;

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(
            alpha: brightness == Brightness.dark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hairlineBorderColor(cs),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => BudgetScreen._openSheet(context, existing: budget),
          onLongPress: () async {
            final catLabel = cat != null
                ? app.localizedCategoryName(cat, l10n)
                : l10n.budget_budget;
            if (await showDeleteConfirm(context, catLabel) &&
                context.mounted) {
              final undo = await context.read<AppProvider>().deleteBudgetWithUndo(budget.id);
              if (context.mounted) {
                showAppSnackbar(
                  context,
                  l10n.budget_deletedCategory(catLabel),
                  onUndo: undo,
                );
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CategoryDot(category: cat, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        app.categoryDisplayName(budget.categoryId,
                            fallback: l10n.budget_unknown),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Row(children: [
                      Flexible(
                        child: Text(
                          '${budget.period == 'weekly' ? l10n.budget_weeklyLabel : l10n.budget_monthlyLabel}${l10n.budget_empty}${formatAmountMasked(budget.amount, cur, hide)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurface.withValues(alpha: 0.5)),
                        ),
                      ),
                      if (budget.allowRollover) ...[
                        const SizedBox(width: 6),
                        StatusBadge(
                          label: l10n.budget_rolloverBadge,
                          color: cs.primary,
                          icon: Icons.autorenew_rounded,
                        ),
                      ],
                    ]),
                  ]),
                ),
                const SizedBox(width: 8),
                // Spent / remaining pill
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(
                    formatAmountMasked(spent, cur, hide),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: barColor),
                  ),
                  Text(
                    exceeded
                        ? l10n.budget_overAmount(formatAmountMasked(spent - allowance, cur, hide))
                        : l10n.budget_leftAmount(formatAmountMasked(allowance - spent, cur, hide)),
                    style: TextStyle(
                        fontSize: 10,
                        color: exceeded
                            ? dangerColor(brightness)
                            : cs.onSurface.withValues(alpha: 0.5)),
                  ),
                ]),
              ]),
              const SizedBox(height: 10),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: barColor.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              ),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(
                  l10n.budget_percentUsed((progress * 100).toStringAsFixed(0)),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: barColor),
                ),
                if (exceeded)
                  StatusBadge(
                    label: l10n.budget_overBudget,
                    color: dangerColor(brightness),
                  ),
              ]),
              if (budget.allowRollover) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${l10n.budget_base(formatAmountMasked(budget.amount, cur, hide))}  •  ${l10n.budget_rolloverFrom(app.previousPeriodName(budget, l10n.budget_lastWeek), formatAmountMasked(rollover, cur, hide, showSign: true))}  •  ${l10n.budget_totalAvailable(formatAmountMasked(allowance, cur, hide))}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface.withValues(alpha: 0.75),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _BudgetPacingRow(pacing: pacing, cur: cur, hide: hide, l10n: l10n),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Budget Pacing Row ────────────────────────────────────────────────────────
class _BudgetPacingRow extends StatelessWidget {
  final BudgetPacingInfo pacing;
  final String cur;
  final bool hide;
  final AppLocalizations l10n;

  const _BudgetPacingRow({
    required this.pacing,
    required this.cur,
    required this.hide,
    required this.l10n,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final success = successColor(brightness);
    final warning = warningColor(brightness);
    final danger = dangerColor(brightness);

    final Color bgTint;
    final Color fgColor;
    final Color borderTint;
    final IconData statusIcon;
    final String statusMessage;

    switch (pacing.status) {
      case BudgetPacingStatus.onTrack:
        bgTint = success.withValues(alpha: isDark ? 0.16 : 0.08);
        fgColor = success;
        borderTint = success.withValues(alpha: isDark ? 0.35 : 0.22);
        statusIcon = Icons.check_circle_outline_rounded;
        statusMessage = l10n.pacing_safeToSpend(
          formatAmountMasked(pacing.safeDailyAllowance, cur, hide),
          pacing.daysRemaining.toString(),
        );
        break;
      case BudgetPacingStatus.caution:
        bgTint = warning.withValues(alpha: isDark ? 0.16 : 0.08);
        fgColor = warning;
        borderTint = warning.withValues(alpha: isDark ? 0.35 : 0.22);
        statusIcon = Icons.speed_rounded;
        statusMessage = l10n.pacing_caution(
          formatAmountMasked(pacing.safeDailyAllowance, cur, hide),
        );
        break;
      case BudgetPacingStatus.overPaced:
        bgTint = danger.withValues(alpha: isDark ? 0.16 : 0.08);
        fgColor = danger;
        borderTint = danger.withValues(alpha: isDark ? 0.35 : 0.22);
        statusIcon = Icons.warning_amber_rounded;
        statusMessage = l10n.pacing_overPaced;
        break;
      case BudgetPacingStatus.exceeded:
        bgTint = cs.errorContainer.withValues(alpha: isDark ? 0.25 : 0.4);
        fgColor = danger;
        borderTint = danger.withValues(alpha: isDark ? 0.35 : 0.25);
        statusIcon = Icons.error_outline_rounded;
        statusMessage = l10n.pacing_budgetExhausted;
        break;
    }

    // Render Container layout container.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderTint, width: 0.8),
      ),
      child: Row(
        children: [
          Icon(statusIcon, size: 14, color: fgColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              statusMessage,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Goal card ───────────────────────────────────────────────────────────────
class _GoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final AppProvider app;
  const _GoalCard({required this.goal, required this.app});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final hide = app.settings.hideBalance;
    final progress = app.goalProgress(goal);
    final isCompleted = goal.isCompleted;
    final barColor = isCompleted ? successColor(brightness) : cs.primary;
    final color = Color(goal.colorValue);

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(
            alpha: brightness == Brightness.dark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hairlineBorderColor(cs),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => SavingsGoalDetailScreen(goal: goal)),
            );
          },
          onLongPress: () async {
            final confirmed = await showDeleteConfirm(context, goal.name);
            if (!confirmed || !context.mounted) return;
            String? refundToAccountId;
            if (goal.currentAmount > 0) {
              final refundAccounts =
                  app.nonBankAccounts.where((a) => !a.isGold).toList();
              if (refundAccounts.isNotEmpty) {
                refundToAccountId = await _showRefundAccountDialog(
                  context,
                  goal,
                  refundAccounts,
                  hide,
                );
                if (refundToAccountId == null && !context.mounted) return;
                // Sentinel '__cancel__' means user aborted dialog
                if (refundToAccountId == '__cancel__') return;
                if (refundToAccountId == '__none__') refundToAccountId = null;
              }
            }
            if (!context.mounted) return;
            final undo = await context.read<AppProvider>().deleteSavingsGoalWithUndo(
                  goal.id,
                  refundToAccountId: refundToAccountId,
                );
            if (context.mounted) {
              showAppSnackbar(
                context,
                l10n.common_itemDeleted(goal.name),
                onUndo: undo,
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.savings_outlined, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(goal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    if (goal.targetDate != null)
                      Text(
                        l10n.savings_targetDate(
                          formatAppDate(goal.targetDate!),
                        ),
                        style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.5)),
                      ),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(
                    formatAmountMasked(goal.currentAmount, goal.currency, hide),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: barColor),
                  ),
                  Text(
                    isCompleted
                        ? l10n.budget_completed
                        : l10n.budget_ofTarget(
                            formatAmountMasked(goal.targetAmount, goal.currency, hide),
                          ),
                    style: TextStyle(
                        fontSize: 10,
                        color: isCompleted
                            ? successColor(brightness)
                            : cs.onSurface.withValues(alpha: 0.5)),
                  ),
                ]),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: barColor,
                  backgroundColor: barColor.withValues(alpha: 0.15),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Future<String?> _showRefundAccountDialog(
    BuildContext context,
    SavingsGoal goal,
    List<Account> refundAccounts,
    bool hide,
  ) async {
    String selectedId = refundAccounts
            .where((a) => a.currency == goal.currency)
            .firstOrNull
            ?.id ??
        refundAccounts.first.id;
    return await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final l10n = AppLocalizations.of(ctx)!;
          final cs = Theme.of(ctx).colorScheme;
          return FintechDialog(
            title: l10n.budget_refundGoalTitle,
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.budget_refundGoalBody(
                    formatAmountMasked(goal.currentAmount, goal.currency, hide),
                  ),
                ),
                const SizedBox(height: 14),
                AppDropdownFormField<String>(
                  value: selectedId,
                  labelText: l10n.budget_refundToAccount,
                  items: refundAccounts
                      .map((a) => DropdownMenuItem(
                            value: a.id,
                            child: Text('${a.name} (${a.currency})'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedId = v);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, '__cancel__'),
                child: Text(l10n.shared_widgets_cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, '__none__'),
                child: Text(
                  l10n.budget_discardFunds,
                  style: TextStyle(color: dangerColor(cs.brightness)),
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, selectedId),
                child: Text(l10n.budget_refundAndDelete),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Budget sheet ──────────────────────────────────────────────────────────────
class _BudgetSheet extends StatefulWidget {
  final Budget? existing;
  const _BudgetSheet({this.existing});
  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

// ── class _BudgetSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _BudgetSheetState.
class _BudgetSheetState extends State<_BudgetSheet> {
  final _amtCtrl = TextEditingController();
  String? _categoryId;
  String  _period = 'monthly';
  bool _allowRollover = false;
  bool _submitted = false;

  bool get isEdit => widget.existing != null;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    if (isEdit) {
      final e = widget.existing!;
      _amtCtrl.text = e.amount.toStringAsFixed(2);
      _categoryId   = e.categoryId;
      _period       = e.period;
      _allowRollover = e.allowRollover;
    } else {
      // Default to first expense category not yet budgeted
      final app = context.read<AppProvider>();
      final expCats = app.userCategories.where((c) => c.type == 'expense').toList();
      final budgetedIds = app.budgets.map((b) => b.categoryId).toSet();
      final free = expCats.where((c) => !budgetedIds.contains(c.id)).toList();
      if (free.isNotEmpty) {
        _categoryId = free.first.id;
      } else if (expCats.isNotEmpty) {
        _categoryId = expCats.first.id;
      }
    }
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  // Helper method `_submit`: handles user action or computes derived UI state.
  Future<void> _submit() async {
    setState(() => _submitted = true);
    final amount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    if (amount == null || amount <= 0 || _categoryId == null) return;
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;

    // Guard: if category already has another budget, block it
    final existing = app.budgetForCategory(_categoryId!);
    if (existing != null && existing.id != widget.existing?.id) {
      if (!mounted) return;
      showAppSnackbar(context, l10n.budget_thisCategoryAlreadyH);
      return;
    }

    final b = Budget(
      id: isEdit ? widget.existing!.id : app.newId(),
      categoryId: _categoryId!,
      amount: amount,
      period: _period,
      createdAt: isEdit ? widget.existing!.createdAt : DateTime.now(),
      allowRollover: _allowRollover,
    );

    if (isEdit) {
      await app.updateBudget(b);
    } else {
      await app.addBudget(b);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app     = context.watch<AppProvider>();
    final cs      = Theme.of(context).colorScheme;
    final sym     = currencyInfo(app.settings.currency).symbol;
    final expCats = app.userCategories.where((c) => c.type == 'expense').toList();

    // Render SheetShell layout container.
    return SheetShell(
      showHandle: true,
      title: isEdit ? l10n.budget_editBudget : l10n.budget_setBudget,
      children: [

            // Amount
            AmountInputField(
              controller: _amtCtrl,
              labelText: l10n.budget_budgetAmount,
              prefixText: '$sym ',
              compact: true,
              showKeypadInitially: true,
              errorText: _submitted &&
                      (ExpressionEvaluator.evaluate(_amtCtrl.text) ?? 0) <= 0
                  ? l10n.error_required
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Period selector
            Text(l10n.budget_period,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(letterSpacing: 1)),
            const SizedBox(height: 8),
            TypeToggleChips(
              selectedValue: _period,
              firstValue: 'monthly',
              firstLabel: l10n.budget_monthly,
              firstColor: cs.primary,
              firstLightTint: cs.primaryContainer.withValues(alpha: 0.4),
              secondValue: 'weekly',
              secondLabel: l10n.budget_weekly,
              secondColor: cs.secondary,
              secondLightTint: cs.secondaryContainer.withValues(alpha: 0.4),
              onChanged: (v) => setState(() => _period = v),
            ),
            const SizedBox(height: 16),

            // Category
            if (expCats.isNotEmpty) ...[
              Text(l10n.budget_category,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(letterSpacing: 1)),
              const SizedBox(height: 8),
              CategoryChipPicker(
                categories: expCats,
                selectedId: _categoryId,
                onSelected: (id) => setState(() => _categoryId = id),
              ),
              const SizedBox(height: 16),
            ],

            // Rollover (Envelope) toggle
            Material(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: _allowRollover
                      ? cs.primary.withValues(alpha: 0.4)
                      : cs.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile.adaptive(
                value: _allowRollover,
                onChanged: (val) {
                  AppHaptics.tap(context, HapticStrength.selection);
                  setState(() => _allowRollover = val);
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                secondary: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _allowRollover
                        ? cs.primary.withValues(alpha: 0.15)
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.autorenew_rounded,
                    color: _allowRollover ? cs.primary : cs.onSurfaceVariant,
                    size: 20,
                  ),
                ),
                title: Text(
                  l10n.budget_rollover,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  l10n.budget_rolloverDesc,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Preview
            if (_categoryId != null &&
                (ExpressionEvaluator.evaluate(_amtCtrl.text) ?? 0) > 0) ...[
              Builder(builder: (ctx) {
                final baseAmt = ExpressionEvaluator.evaluate(_amtCtrl.text)!;
                final testBudget = Budget(
                  id: isEdit ? widget.existing!.id : '',
                  categoryId: _categoryId!,
                  amount: baseAmt,
                  period: _period,
                  createdAt: isEdit ? widget.existing!.createdAt : DateTime.now(),
                  allowRollover: _allowRollover,
                );
                final st = app.budgetStats(testBudget);
                final spent = st.spent;
                final allowance = st.effectiveAllowance;
                final rollover = st.rollover;
                final pct = st.progress;
                final catObj = app.categoryById(_categoryId!);
                final catName = catObj != null
                    ? app.localizedCategoryName(catObj, l10n)
                    : '';
                final cur = app.settings.currency;
                final hide = app.settings.hideBalance;

                // Render Container layout container.
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.budget_previewFor(catName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurface.withValues(alpha: 0.6)),
                            ),
                          ),
                          if (_allowRollover)
                            Text(
                              '${l10n.budget_rolloverBadge}: ${formatAmountMasked(rollover, cur, hide, showSign: true)}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: rollover >= 0
                                    ? successColor(cs.brightness)
                                    : dangerColor(cs.brightness),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.budget_spentAmount(formatAmountMasked(spent, cur, hide)),
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          Flexible(
                            child: Text(
                              _allowRollover
                                  ? '${l10n.budget_ofAmount(formatAmountMasked(allowance, cur, hide))} (${formatAmountMasked(baseAmt, cur, hide)})'
                                  : l10n.budget_ofAmount(formatAmountMasked(baseAmt, cur, hide)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface.withValues(alpha: 0.5)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 5,
                          backgroundColor:
                              cs.primary.withValues(alpha: 0.12),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            pct >= 1.0
                                ? cs.error
                                : pct >= 0.75
                                    ? kWarningColor
                                    : cs.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],

            FilledButton.icon(
              onPressed: () { AppHaptics.tap(context, HapticStrength.light); _submit(); },
              icon: Icon(isEdit ? Icons.save_outlined : Icons.add),
              label: Text(isEdit ? l10n.budget_saveChanges : l10n.budget_setBudget),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 4),
      ],
    );
  }
}


