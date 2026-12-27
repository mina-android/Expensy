// note: Wishlist screen for tracking planned purchases, affordability indicators, priority filtering, and purchase conversion.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/wishlist_screen.dart
import 'package:material_ui/material_ui.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../widgets/savings_goal_sheet.dart';
import 'savings_goal_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final hideBalance = app.settings.hideBalance;
    String fmt(double v) =>
        formatAmountMasked(v, app.settings.currency, hideBalance);
    final bottomPad = 110.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.wishlist_wishlist,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: app.wishlist.isEmpty
          ? EmptyState(
              icon: Icons.star_outline_rounded,
              message: l10n.wishlist_noItems,
              subMessage: l10n.wishlist_noItemsSub,
            )
          : ListView.builder(
              padding: EdgeInsetsDirectional.fromSTEB(14, 8, 14, bottomPad),
              itemCount: app.wishlist.length,
              itemBuilder: (_, i) => _WishCard(
                item: app.wishlist[i],
                app: app,
                fmt: fmt,
              ),
            ),
      floatingActionButton: FintechFab(
        tooltip: l10n.wishlist_addItem,
        color: wishlistAccentColor(brightness),
        onPressed: () => _openSheet(context),
      ),
    );
  }

  static void _openSheet(BuildContext ctx, {WishlistItem? existing}) async {
    final result = await showModalBottomSheet<(String, VoidCallback)?>(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => _WishSheet(existing: existing),
    );
    if (result != null && ctx.mounted) {
      final l10n = AppLocalizations.of(ctx)!;
      showAppSnackbar(
        ctx,
        l10n.common_itemDeleted(result.$1),
        onUndo: result.$2,
      );
    }
  }
}

class _WishCard extends StatelessWidget {
  final WishlistItem item;
  final AppProvider app;
  final String Function(double) fmt;
  const _WishCard({
    required this.item,
    required this.app,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final successCol = successColor(brightness);
    final l10n = AppLocalizations.of(context)!;
    final pColor = _priorityColor(item.priority, brightness);
    final hideBalance = app.settings.hideBalance;

    final goal = app.goalForWishlist(item);
    final hasGoal = goal != null;
    final isAchieved = hasGoal &&
        ((goal.currentAmount >= goal.targetAmount && goal.targetAmount > 0) ||
            goal.isCompleted);
    final progress = hasGoal && goal.targetAmount > 0
        ? (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0)
        : 0.0;
    final percent = (progress * 100).toInt();

    final showCelebrationBorder = isAchieved && !item.isPurchased;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: showCelebrationBorder
            ? successCol.withValues(alpha: isDark ? 0.12 : 0.08)
            : cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: showCelebrationBorder ? successCol : hairlineBorderColor(cs),
          width: showCelebrationBorder ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    if (item.isPurchased) {
                      app.updateWishlist(item.copyWith(isPurchased: false));
                    } else {
                      _showPurchaseDialog(context, item);
                    }
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: item.isPurchased || showCelebrationBorder
                          ? successCol.withValues(alpha: 0.15)
                          : cs.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.isPurchased
                          ? Icons.check_circle_rounded
                          : (showCelebrationBorder
                              ? Icons.celebration_rounded
                              : Icons.circle_outlined),
                      color: item.isPurchased || showCelebrationBorder
                          ? successCol
                          : cs.onSurface.withValues(alpha: 0.35),
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          decoration: item.isPurchased
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          StatusBadge(
                            label: (item.priority == 'high'
                                    ? l10n.wishlist_priorityHigh
                                    : item.priority == 'low'
                                        ? l10n.wishlist_priorityLow
                                        : l10n.wishlist_priorityMedium)
                                .toUpperCase(),
                            color: pColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            fmt(item.targetPrice),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      if (item.notes.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.notes,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.wishlist_editItem,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      onPressed: () =>
                          WishlistScreen._openSheet(context, existing: item),
                    ),
                    IconButton(
                      tooltip: l10n.shared_widgets_delete_,
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 18, color: cs.error),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      onPressed: () async {
                        AppHaptics.tap(context, HapticStrength.medium);
                        if (!await showDeleteConfirm(context, item.name)) return;
                        if (!context.mounted) return;
                        final undo = await app.deleteWishlistWithUndo(item.id);
                        if (context.mounted) {
                          showAppSnackbar(
                              context, l10n.common_itemDeleted(item.name),
                              onUndo: undo);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            if (!item.isPurchased) ...[
              if (showCelebrationBorder) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: successCol.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.celebration_rounded,
                          size: 16, color: successCol),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.wishlist_goalAchieved,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: successCol,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: successCol,
                          foregroundColor: onColorFor(successCol),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _showPurchaseDialog(context, item),
                        icon:
                            const Icon(Icons.shopping_bag_outlined, size: 13),
                        label: Text(l10n.wishlist_buyNow,
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ],
              if (hasGoal) ...[
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    Navigator.push(
                      context,
                      ExpensyRoute(
                        builder: (_) => SavingsGoalDetailScreen(goal: goal),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(Icons.savings_outlined,
                                      size: 14, color: successCol),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      l10n.wishlist_funded(
                                        percent,
                                        formatAmountMasked(goal.currentAmount,
                                            goal.currency, hideBalance),
                                        formatAmountMasked(goal.targetAmount,
                                            goal.currency, hideBalance),
                                      ),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            cs.onSurface.withValues(alpha: 0.8),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                                Directionality.of(context) == TextDirection.rtl
                                    ? Icons.chevron_left_rounded
                                    : Icons.chevron_right_rounded,
                                size: 16,
                                color: cs.onSurface.withValues(alpha: 0.4)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            color: isAchieved
                                ? successCol
                                : Color(goal.colorValue),
                            backgroundColor: (isAchieved
                                    ? successCol
                                    : Color(goal.colorValue))
                                .withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: successCol,
                        side: BorderSide(color: successCol, width: 1.2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        AppHaptics.tap(context, HapticStrength.light);
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => SavingsGoalSheet(
                            initialName: item.name,
                            initialTargetAmount: item.targetPrice,
                            wishlistItemId: item.id,
                          ),
                        );
                      },
                      icon: const Icon(Icons.savings_outlined, size: 14),
                      label: Text(
                        l10n.wishlist_fundThisItem,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Color _priorityColor(String p, Brightness b) {
    switch (p) {
      case 'high':
        return dangerColor(b);
      case 'medium':
        return warningColor(b);
      default:
        return successColor(b);
    }
  }
}

Future<void> _showPurchaseDialog(
  BuildContext outerContext,
  WishlistItem item,
) async {
  final app = outerContext.read<AppProvider>();
  final l10n = AppLocalizations.of(outerContext)!;
  final cs = Theme.of(outerContext).colorScheme;
  final brightness = Theme.of(outerContext).brightness;
  final successCol = successColor(brightness);

  final spendingAccounts = app.spendableAccounts;
  String? selectedAccountId = spendingAccounts.isNotEmpty
      ? (spendingAccounts
              .where((a) => a.type == 'bank' || a.type == 'cash')
              .firstOrNull
              ?.id ??
          spendingAccounts.first.id)
      : null;

  final expenseCategories =
      app.userCategories.where((c) => c.type == 'expense').toList();
  String? selectedCategoryId = expenseCategories.isNotEmpty
      ? (expenseCategories
              .where((c) => c.name.toLowerCase().contains('shop'))
              .firstOrNull
              ?.id ??
          expenseCategories.first.id)
      : null;

  final linkedGoal = app.goalForWishlist(item);
  final hasGoalFunds = linkedGoal != null && linkedGoal.currentAmount > 0;
  bool useLinkedGoal = hasGoalFunds;

  final amountCtrl = TextEditingController(
    text: item.targetPrice > 0
        ? item.targetPrice.toStringAsFixed(2).replaceAll('.00', '')
        : '',
  );
  String? amountError;

  try {
    await showModalBottomSheet<void>(
      context: outerContext,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final mainCur = app.settings.currency;
            final selectedAcc = selectedAccountId != null
                ? app.accountById(selectedAccountId!)
                : null;
            final accCur = selectedAcc?.currency ?? mainCur;
            final parsedAmt =
                ExpressionEvaluator.evaluate(amountCtrl.text.trim()) ??
                    double.tryParse(amountCtrl.text.trim());
            final differsCurrency = selectedAcc != null && accCur != mainCur;
            final convertedPreview = (differsCurrency &&
                    parsedAmt != null &&
                    parsedAmt > 0)
                ? app.convertBetween(parsedAmt, mainCur, accCur)
                : null;

            return SheetShell(
              showHandle: true,
              title: l10n.wishlist_purchaseTitle,
              subtitle: item.name,
              children: [
                Text(
                  l10n.wishlist_purchasePrompt,
                  style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 12),
                if (hasGoalFunds) ...[
                  Material(
                    color: successCol.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side:
                          BorderSide(color: successCol.withValues(alpha: 0.3)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 2),
                      secondary:
                          Icon(Icons.savings_outlined, color: successCol),
                      title: Text(
                        l10n.wishlist_useLinkedGoalFunds,
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        l10n.wishlist_useLinkedGoalFundsSub(
                          formatAmountMasked(linkedGoal.currentAmount,
                              linkedGoal.currency, app.settings.hideBalance),
                          linkedGoal.name,
                        ),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      value: useLinkedGoal,
                      onChanged: (v) =>
                          setSheetState(() => useLinkedGoal = v),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (spendingAccounts.isNotEmpty) ...[
                  AppDropdownFormField<String>(
                    value: selectedAccountId,
                    labelText: l10n.recurring_account,
                    prefixIcon:
                        const Icon(Icons.account_balance_wallet_outlined),
                    items: spendingAccounts.map((a) {
                      return DropdownMenuItem(
                        value: a.id,
                        child: Text(
                          '${a.name} (${formatAmountMasked(app.getPickerDisplayBalance(a), a.currency, app.settings.hideBalance)})',
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() => selectedAccountId = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  AmountInputField(
                    controller: amountCtrl,
                    labelText: '${l10n.loans_amount} ($mainCur)',
                    prefixIcon: const Icon(Icons.attach_money_rounded),
                    errorText: amountError,
                    onChanged: (_) => setSheetState(() => amountError = null),
                  ),
                  if (differsCurrency) ...[
                    const SizedBox(height: 6),
                    Text(
                      convertedPreview != null
                          ? l10n.wishlist_convertedPreview(
                              formatAmount(convertedPreview, accCur),
                              selectedAcc.name,
                            )
                          : l10n.wishlist_rateUnavailable(mainCur, accCur),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: convertedPreview != null
                            ? cs.primary
                            : dangerColor(brightness),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (expenseCategories.isNotEmpty)
                    CategoryChipPicker(
                      categories: expenseCategories,
                      selectedId: selectedCategoryId,
                      onSelected: (val) {
                        setSheetState(() => selectedCategoryId = val);
                      },
                    ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          AppHaptics.tap(outerContext, HapticStrength.light);
                          try {
                            await app.purchaseWishlistItem(
                              item: item,
                              useLinkedGoal: useLinkedGoal,
                            );
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                            if (outerContext.mounted) {
                              showAppSnackbar(outerContext,
                                  l10n.wishlist_itemPurchased(item.name));
                            }
                          } on RatesUnavailableException catch (e) {
                            if (sheetCtx.mounted) {
                              setSheetState(() => amountError = e.message);
                            }
                          }
                        },
                        child: Text(
                          l10n.wishlist_markPurchasedOnly,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    if (spendingAccounts.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: successCol,
                            foregroundColor: onColorFor(successCol),
                          ),
                          onPressed: () async {
                            final amt = ExpressionEvaluator.evaluate(
                                  amountCtrl.text.trim(),
                                ) ??
                                double.tryParse(amountCtrl.text.trim());
                            if (amt == null || amt <= 0) {
                              setSheetState(
                                () => amountError = l10n.error_required,
                              );
                              return;
                            }
                            AppHaptics.tap(
                                outerContext, HapticStrength.medium);
                            try {
                              await app.purchaseWishlistItem(
                                item: item,
                                accountId: selectedAccountId,
                                categoryId: selectedCategoryId,
                                amount: amt,
                                currency: mainCur,
                                useLinkedGoal: useLinkedGoal,
                              );
                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                              if (outerContext.mounted) {
                                showAppSnackbar(outerContext,
                                    l10n.wishlist_itemPurchased(item.name));
                              }
                            } on RatesUnavailableException catch (e) {
                              if (sheetCtx.mounted) {
                                setSheetState(() => amountError = e.message);
                              }
                            }
                          },
                          child: Text(
                            l10n.wishlist_recordAndDeduct,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  } finally {
    amountCtrl.dispose();
  }
}

class _WishSheet extends StatefulWidget {
  final WishlistItem? existing;
  const _WishSheet({this.existing});
  @override
  State<_WishSheet> createState() => _WishSheetState();
}

class _WishSheetState extends State<_WishSheet> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _priority = 'medium';
  bool _submitted = false;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _priceCtrl.text = e.targetPrice.toStringAsFixed(2);
      _notesCtrl.text = e.notes;
      _priority = e.priority;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_nameCtrl.text.trim().isEmpty) return;
    final price = ExpressionEvaluator.evaluate(_priceCtrl.text.trim()) ??
        double.tryParse(_priceCtrl.text.trim());
    if (price == null || price <= 0) return;
    final app = context.read<AppProvider>();
    if (isEdit) {
      await app.updateWishlist(widget.existing!.copyWith(
        name: _nameCtrl.text.trim(),
        targetPrice: price,
        priority: _priority,
        notes: _notesCtrl.text.trim(),
      ));
    } else {
      await app.addWishlist(WishlistItem(
        id: app.newId(),
        name: _nameCtrl.text.trim(),
        targetPrice: price,
        priority: _priority,
        notes: _notesCtrl.text.trim(),
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final sym = currencyInfo(app.settings.currency).symbol;
    final parsedPrice = ExpressionEvaluator.evaluate(_priceCtrl.text.trim()) ??
        double.tryParse(_priceCtrl.text.trim());

    return SheetShell(
      showHandle: true,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isEdit ? l10n.wishlist_editItem : l10n.wishlist_addWishlistItem,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (isEdit)
              IconButton(
                tooltip: l10n.shared_widgets_delete_,
                icon: Icon(Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.error),
                onPressed: () async {
                  AppHaptics.tap(context, HapticStrength.medium);
                  final item = widget.existing!;
                  if (!await showDeleteConfirm(context, item.name)) return;
                  if (!context.mounted) return;
                  final navigator = Navigator.of(context);
                  final undo = await context
                      .read<AppProvider>()
                      .deleteWishlistWithUndo(item.id);
                  navigator.pop((item.name, undo));
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nameCtrl,
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            if (_submitted) setState(() {});
          },
          decoration: InputDecoration(
            labelText: l10n.wishlist_itemName,
            prefixIcon: const Icon(Icons.star_outline_rounded),
            errorText: _submitted && _nameCtrl.text.trim().isEmpty
                ? l10n.error_required
                : null,
          ),
        ),
        const SizedBox(height: 12),
        AmountInputField(
          controller: _priceCtrl,
          labelText: l10n.wishlist_targetPrice,
          prefixText: '$sym ',
          errorText: _submitted && (parsedPrice == null || parsedPrice <= 0)
              ? l10n.error_required
              : null,
          onChanged: (_) {
            if (_submitted) setState(() {});
          },
        ),
        const SizedBox(height: 14),
        Text(
          l10n.wishlist_priority,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        Row(children: [
          for (final p in [
            ('low', l10n.wishlist_priorityLow, successColor(brightness)),
            ('medium', l10n.wishlist_priorityMedium, warningColor(brightness)),
            ('high', l10n.wishlist_priorityHigh, dangerColor(brightness)),
          ])
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _priority = p.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _priority == p.$1
                          ? p.$3
                          : p.$3.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        p.$2,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _priority == p.$1 ? onColorFor(p.$3) : p.$3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: _notesCtrl,
          maxLines: 2,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: l10n.wishlist_notesOptional,
            prefixIcon: const Icon(Icons.sticky_note_2_outlined),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            AppHaptics.tap(context, HapticStrength.light);
            _submit();
          },
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          child: Text(isEdit ? l10n.wishlist_saveChanges : l10n.wishlist_addItem),
        ),
      ],
    );
  }
}
