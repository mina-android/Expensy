// lib/screens/savings_goal_detail_screen.dart
// note: Detail view for an individual savings goal showing contribution history, progress ring, and deposit/withdraw actions.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/savings_goal_sheet.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';

// ── class SavingsGoalDetailScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for SavingsGoalDetailScreen.
class SavingsGoalDetailScreen extends StatelessWidget {
  final SavingsGoal goal;
  const SavingsGoalDetailScreen({super.key, required this.goal});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    // The goal instance might have updated
    final currentGoal =
        app.savingsGoals.where((g) => g.id == goal.id).firstOrNull;
    if (currentGoal == null) {
      // Render Scaffold layout container.
      return Scaffold(body: Center(child: Text(l10n.savings_goalNotFound)));
    }

    final progress = app.goalProgress(currentGoal);
    final color = Color(currentGoal.colorValue);
    final hide = app.settings.hideBalance;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final success = successColor(brightness);
    final danger = dangerColor(brightness);

    // Render Scaffold layout container.
    return Scaffold(
      appBar: AppBar(
        title: Text(currentGoal.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l10n.savings_editGoal,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              AppHaptics.tap(context);
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => SavingsGoalSheet(existing: currentGoal),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: hairlineBorderColor(cs),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.savings_savedSoFar,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface.withValues(alpha: 0.6))),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                  formatAmountMasked(currentGoal.currentAmount,
                                      currentGoal.currency, hide),
                                  style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: color)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(l10n.savings_target,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface.withValues(alpha: 0.6))),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                  formatAmountMasked(
                                      currentGoal.targetAmount,
                                      currentGoal.currency,
                                      hide),
                                  style: const TextStyle(
                                      fontSize: 20, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      color: currentGoal.isCompleted
                          ? success
                          : color,
                      backgroundColor: color.withValues(alpha: 0.15),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${(progress * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: color)),
                      if (currentGoal.targetDate != null)
                        Flexible(
                          child: Text(
                              l10n.savings_targetDate(
                                  formatAppDate(currentGoal.targetDate!)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface.withValues(alpha: 0.55))),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (app.wishlistForGoal(currentGoal) != null) ...[
            Builder(builder: (context) {
              final linkedWishlist = app.wishlistForGoal(currentGoal)!;
              // Render Container layout container.
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: success.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star_rounded, color: success, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.savings_linkedWishlist(linkedWishlist.name),
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: success),
                          ),
                          if (linkedWishlist.isPurchased)
                            Text(
                              l10n.transactions_settled,
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      AppHaptics.tap(context, HapticStrength.light);
                      _showContributionSheet(context, app, currentGoal, true);
                    },
                    icon: const Icon(Icons.add),
                    label: Text(l10n.savings_contribute),
                    style: FilledButton.styleFrom(
                      backgroundColor: kSuccessColor,
                      foregroundColor: onColorFor(kSuccessColor),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      AppHaptics.tap(context, HapticStrength.light);
                      _showContributionSheet(context, app, currentGoal, false);
                    },
                    icon: const Icon(Icons.remove),
                    label: Text(l10n.savings_withdraw),
                    style: OutlinedButton.styleFrom(foregroundColor: danger),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                final contributions = app.contributionsFor(currentGoal.id);
                if (contributions.isEmpty) {
                  return EmptyState(
                    icon: Icons.history,
                    message: l10n.savings_noContributionsYet,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: contributions.length,
                  itemBuilder: (context, index) {
                    final c = contributions[index];
                    final isContrib = c.type == 'contribution';
                    final acc = app.accountById(c.accountId);
                    // Render Container layout container.
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: hairlineBorderColor(cs),
                        ),
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: CircleAvatar(
                          backgroundColor: isContrib
                              ? success.withValues(alpha: 0.12)
                              : danger.withValues(alpha: 0.12),
                          child: Icon(
                            isContrib ? Icons.arrow_downward : Icons.arrow_upward,
                            color: isContrib ? success : danger,
                          ),
                        ),
                        title: Text(isContrib ? l10n.savings_contribution : l10n.savings_withdrawal,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Text(
                            '${formatAppDate(c.date)} • ${acc?.name ?? l10n.savings_unknownAccount}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.55))),
                        trailing: Text(
                          hide
                              ? kMaskedBalance
                              : '${isContrib ? '+' : '-'}${formatAmount(c.amount, currentGoal.currency)}',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isContrib
                                  ? success
                                  : cs.onSurface),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Helper method `_showContributionSheet`: handles user action or computes derived UI state.
  void _showContributionSheet(BuildContext context, AppProvider app,
      SavingsGoal goal, bool isContribution) {
    AppHaptics.tap(context, HapticStrength.medium);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ContributionSheet(
          goal: goal, isContribution: isContribution, app: app),
    );
  }
}

// ── class _ContributionSheet ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _ContributionSheet.
class _ContributionSheet extends StatefulWidget {
  final SavingsGoal goal;
  final bool isContribution;
  final AppProvider app;

  const _ContributionSheet(
      {required this.goal, required this.isContribution, required this.app});

  @override
  State<_ContributionSheet> createState() => _ContributionSheetState();
}

// ── class _ContributionSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _ContributionSheetState.
class _ContributionSheetState extends State<_ContributionSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _selectedAccountId;
  bool _submitted = false;

  List<Account> get _eligibleAccounts =>
      widget.app.nonBankAccounts.where((a) => !a.isGold).toList();

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    final accounts = _eligibleAccounts;
    final matches =
        accounts.where((a) => a.currency == widget.goal.currency);
    if (matches.isNotEmpty) {
      _selectedAccountId = matches.first.id;
    } else if (accounts.isNotEmpty) {
      _selectedAccountId = accounts.first.id;
    }
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  // Helper method `_submit`: handles user action or computes derived UI state.
  Future<void> _submit() async {
    setState(() => _submitted = true);
    final amt = ExpressionEvaluator.evaluate(_amountCtrl.text) ?? 0.0;
    if (amt <= 0 || _selectedAccountId == null) return;
    if (!widget.isContribution && amt > widget.goal.currentAmount + 1e-9) {
      return;
    }

    try {
      if (widget.isContribution) {
        await widget.app.contributeToGoal(
          goalId: widget.goal.id,
          fromAccountId: _selectedAccountId!,
          amount: amt, // Amount entered in account currency
          note: _noteCtrl.text.trim(),
        );
      } else {
        await widget.app.withdrawFromGoal(
          goalId: widget.goal.id,
          toAccountId: _selectedAccountId!,
          amount: amt, // Amount entered in goal currency
          note: _noteCtrl.text.trim(),
        );
      }
      if (mounted) Navigator.pop(context);
    } on RatesUnavailableException catch (e) {
      if (mounted) showAppSnackbar(context, e.toString());
    }
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accounts = _eligibleAccounts;
    final selectedAcc = _selectedAccountId != null
        ? widget.app.accountById(_selectedAccountId!)
        : null;
    final activeCurrency = widget.isContribution
        ? (selectedAcc?.currency ?? widget.goal.currency)
        : widget.goal.currency;
    final activeSym = currencyInfo(activeCurrency).symbol;
    final parsedAmt = ExpressionEvaluator.evaluate(_amountCtrl.text) ?? 0.0;
    final exceedsGoal =
        !widget.isContribution && parsedAmt > widget.goal.currentAmount + 1e-9;

    String? amountError;
    if (_submitted && parsedAmt <= 0) {
      amountError = l10n.savings_amountRequired;
    } else if (exceedsGoal) {
      amountError = l10n.savings_exceedsBalance(
        formatAmountMasked(widget.goal.currentAmount, widget.goal.currency,
            widget.app.settings.hideBalance),
      );
    }

    final cs = Theme.of(context).colorScheme;
    final btnColor = widget.isContribution ? kSuccessColor : cs.error;

    // Render SheetShell layout container.
    return SheetShell(
      showHandle: true,
      title: widget.isContribution
          ? l10n.savings_addContribution
          : l10n.savings_withdrawFromGoal,
      children: [
          if (accounts.isEmpty)
            Text(l10n.savings_noAccounts)
          else ...[
            AppDropdownFormField<String>(
              value: _selectedAccountId,
              labelText:
                  widget.isContribution ? l10n.savings_fromAccount : l10n.savings_toAccount,
              items: accounts
                  .map((a) => DropdownMenuItem(
                        value: a.id,
                        child: Text('${a.name} (${a.currency})'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedAccountId = v),
            ),
            const SizedBox(height: 16),
            AmountInputField(
              controller: _amountCtrl,
              labelText: '${l10n.add_transaction_amount} ($activeCurrency)',
              prefixText: '$activeSym ',
              initiallyExpanded: true,
              errorText: amountError,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.savings_noteOptional,
                prefixIcon: const Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  _submit();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: btnColor,
                  foregroundColor: onColorFor(btnColor),
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(widget.isContribution
                    ? l10n.savings_addContribution
                    : l10n.savings_withdraw),
              ),
            ),
          ],
      ],
    );
  }
}
