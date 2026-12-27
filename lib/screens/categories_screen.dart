// lib/screens/categories_screen.dart
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../utils/haptics.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final expenses = app.rootCategoriesForType('expense');
    final incomes = app.rootCategoriesForType('income');
    final bottomPad = 140.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categories_categories,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(14, 14, 14, bottomPad),
        children: [
          SectionHeader(title: l10n.categories_expenseCategories),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: expenses.length,
            onReorderStart: (_) =>
                AppHaptics.tap(context, HapticStrength.heavy),
            onReorderItem: (oldIndex, newIndex) {
              AppHaptics.tap(context, HapticStrength.light);
              app.reorderCategories(oldIndex, newIndex, 'expense');
            },
            itemBuilder: (context, i) => Container(
              key: ValueKey(expenses[i].id),
              child: _CatTile(
                cat: expenses[i],
                subcategories: app.subcategoriesOf(expenses[i].id),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(title: l10n.categories_incomeCategories),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: incomes.length,
            onReorderStart: (_) =>
                AppHaptics.tap(context, HapticStrength.heavy),
            onReorderItem: (oldIndex, newIndex) {
              AppHaptics.tap(context, HapticStrength.light);
              app.reorderCategories(oldIndex, newIndex, 'income');
            },
            itemBuilder: (context, i) => Container(
              key: ValueKey(incomes[i].id),
              child: _CatTile(
                cat: incomes[i],
                subcategories: app.subcategoriesOf(incomes[i].id),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FintechFab(
        tooltip: l10n.categories_addCategory,
        onPressed: () => _openSheet(context),
      ),
    );
  }

  static void _openSheet(
    BuildContext context, {
    AppCategory? existing,
    String? initialParentId,
    String? initialType,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CategorySheet(
        existing: existing,
        initialParentId: initialParentId,
        initialType: initialType,
      ),
    );
  }
}

class _CatTile extends StatelessWidget {
  final AppCategory cat;
  final List<AppCategory> subcategories;
  const _CatTile({required this.cat, this.subcategories = const []});

  String _formatUsageDetails(
    AppLocalizations l10n,
    ({int budgets, int recurring, int presets, int transactions, int splits})
        usage, {
    int childCount = 0,
  }) {
    final details = <String>[
      if (childCount > 0) l10n.categories_usageSubcategories(childCount),
      if (usage.budgets > 0) l10n.categories_usageBudgets(usage.budgets),
      if (usage.recurring > 0) l10n.categories_usageRecurring(usage.recurring),
      if (usage.presets > 0) l10n.categories_usagePresets(usage.presets),
      if (usage.transactions > 0)
        l10n.categories_usageTransactions(usage.transactions),
      if (usage.splits > 0) l10n.categories_usageSplits(usage.splits),
    ];
    return details.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Column(
        children: [
          ListTile(
            leading: CategoryDot(category: cat, size: 36),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    AppProvider.localizeCategoryName(cat, l10n),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (cat.excludeFromTotals) ...[
                  const SizedBox(width: 6),
                  StatusBadge(
                    label: l10n.categories_ignoredBadge,
                    icon: Icons.visibility_off_outlined,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ],
            ),
            subtitle: Text(
              subcategories.isEmpty
                  ? (cat.type == 'expense'
                      ? l10n.categories_expenseLabel
                      : l10n.categories_incomeLabel)
                  : '${cat.type == 'expense' ? l10n.categories_expenseLabel : l10n.categories_incomeLabel} · ${subcategories.length} ${l10n.categories_subcategories.toLowerCase()}',
              style: TextStyle(
                  fontSize: 11, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: l10n.categories_addSubcategory,
                icon: Icon(Icons.add_circle_outline_rounded,
                    size: 18, color: cs.primary),
                onPressed: () => CategoriesScreen._openSheet(
                  context,
                  initialParentId: cat.id,
                  initialType: cat.type,
                ),
              ),
              IconButton(
                tooltip: l10n.categories_editCategory,
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () =>
                    CategoriesScreen._openSheet(context, existing: cat),
              ),
              IconButton(
                tooltip: l10n.shared_widgets_delete_,
                icon: Icon(Icons.delete_outline_rounded,
                    size: 18, color: cs.error),
                onPressed: () async {
                  final app = context.read<AppProvider>();
                  final displayName =
                      AppProvider.localizeCategoryName(cat, l10n);
                  final usage = app.getCategoryDeletionUsage(cat.id);
                  final detailText = _formatUsageDetails(
                    l10n,
                    usage,
                    childCount: subcategories.length,
                  );
                  final ok = await showDeleteConfirm(
                    context,
                    displayName,
                    detailText.isEmpty
                        ? l10n.categories_deleteConfirm
                        : l10n.categories_deleteUsedConfirm(detailText),
                  );
                  if (!ok || !context.mounted) return;
                  final undo = await app.deleteCategoryWithUndo(cat.id);
                  if (context.mounted) {
                    showAppSnackbar(
                      context,
                      l10n.common_itemDeleted(displayName),
                      onUndo: undo,
                    );
                  }
                },
              ),
            ]),
          ),
          if (subcategories.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 10, 10),
              child: Container(
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(
                      color: Color(cat.colorValue).withValues(alpha: 0.45),
                      width: 2,
                    ),
                  ),
                ),
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: Column(
                  children: subcategories
                      .map((sub) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                CategoryDot(category: sub, size: 26),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          AppProvider.localizeCategoryName(
                                              sub, l10n),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (sub.excludeFromTotals ||
                                          cat.excludeFromTotals) ...[
                                        const SizedBox(width: 6),
                                        StatusBadge(
                                          label: l10n.categories_ignoredBadge,
                                          icon: Icons.visibility_off_outlined,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.categories_editCategory,
                                  visualDensity: VisualDensity.compact,
                                  icon:
                                      const Icon(Icons.edit_outlined, size: 16),
                                  onPressed: () => CategoriesScreen._openSheet(
                                    context,
                                    existing: sub,
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.shared_widgets_delete_,
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(Icons.delete_outline_rounded,
                                      size: 16, color: cs.error),
                                  onPressed: () async {
                                    final app = context.read<AppProvider>();
                                    final subName =
                                        AppProvider.localizeCategoryName(
                                            sub, l10n);
                                    final usage =
                                        app.getCategoryDeletionUsage(sub.id);
                                    final detailText =
                                        _formatUsageDetails(l10n, usage);
                                    final ok = await showDeleteConfirm(
                                      context,
                                      subName,
                                      detailText.isEmpty
                                          ? l10n.categories_deleteSubConfirm
                                          : l10n.categories_deleteSubUsedConfirm(
                                              detailText),
                                    );
                                    if (!ok || !context.mounted) return;
                                    final undo = await app
                                        .deleteCategoryWithUndo(sub.id);
                                    if (context.mounted) {
                                      showAppSnackbar(
                                        context,
                                        l10n.common_itemDeleted(subName),
                                        onUndo: undo,
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

const List<int> _kCatColors = [
  // Purples & violets
  0xFF6750A4, 0xFF4527A0, 0xFF6A1B9A, 0xFF880E4F, 0xFF7D5260,
  // Blues
  kAssetsColorValue, 0xFF0D47A1, 0xFF283593, 0xFF0077B6, 0xFF006064,
  // Teals & cyans
  0xFF00695C, kCertificateColorValue, 0xFF00838F, 0xFF006874, 0xFF004D40,
  // Greens
  kSuccessColorValue, 0xFF1B5E20, 0xFF33691E, 0xFF558B2F, 0xFF827717,
  // Reds & pinks
  kDangerColorValue, 0xFFB71C1C, 0xFFAD1457, 0xFF9C4257, 0xFF7B1FA2,
  // Oranges & ambers
  kWarningColorValue, 0xFFBF360C, 0xFFD84315, 0xFFF57F17, 0xFFF9A825,
  // Browns & warm neutrals
  0xFF4E342E, 0xFF5D4037, 0xFF6D4C41, 0xFF795548, 0xFF8D6E63,
  // Slates & grays
  0xFF37474F, 0xFF455A64, 0xFF546E7A, 0xFF263238, 0xFF9E9E9E,
];

class _CategorySheet extends StatefulWidget {
  final AppCategory? existing;
  final String? initialParentId;
  final String? initialType;
  const _CategorySheet({
    this.existing,
    this.initialParentId,
    this.initialType,
  });
  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  final _nameCtrl = TextEditingController();
  String _type = 'expense';
  String? _parentId;
  int _color = 0xFF6750A4;
  int _iconIndex = 1;
  bool _excludeFromTotals = false;
  bool _submitted = false;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _type = e.type;
      _parentId = e.parentId;
      _color = e.colorValue;
      _iconIndex = e.iconCodePoint;
      _excludeFromTotals = e.excludeFromTotals;
    } else {
      if (widget.initialType != null) _type = widget.initialType!;
      if (widget.initialParentId != null) {
        _parentId = widget.initialParentId;
        final parent = context
            .read<AppProvider>()
            .categoryById(widget.initialParentId!);
        if (parent != null) {
          _type = parent.type;
          _color = parent.colorValue;
        }
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  IconData get _previewIcon {
    if (_iconIndex > 0 && _iconIndex <= kCategoryIconOptions.length) {
      return kCategoryIconOptions[_iconIndex - 1].icon;
    }
    return Icons.label_outline_rounded;
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_nameCtrl.text.trim().isEmpty) return;
    final app = context.read<AppProvider>();
    if (isEdit) {
      await app.updateCategory(widget.existing!.copyWith(
        name: _nameCtrl.text.trim(),
        colorValue: _color,
        iconCodePoint: _iconIndex,
        parentId: _parentId,
        clearParentId: _parentId == null,
        excludeFromTotals: _excludeFromTotals,
      ));
    } else {
      await app.addCategory(AppCategory(
        id: app.newId(),
        name: _nameCtrl.text.trim(),
        type: _type,
        colorValue: _color,
        iconCodePoint: _iconIndex,
        parentId: _parentId,
        excludeFromTotals: _excludeFromTotals,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return SheetShell(
      showHandle: true,
      children: [
        // ── Title + live preview ────────────────────────────────────
        Row(children: [
          Expanded(
            child: Text(
              isEdit
                  ? l10n.categories_editCategory
                  : l10n.categories_addCategory,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Color(_color).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(_previewIcon, color: Color(_color), size: 20),
              if (_nameCtrl.text.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  _nameCtrl.text,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(_color),
                    fontSize: 13,
                  ),
                ),
              ],
            ]),
          ),
        ]),
        const SizedBox(height: 16),

        // ── Name ────────────────────────────────────────────────────
        TextField(
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          controller: _nameCtrl,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.categories_categoryName,
            prefixIcon: const Icon(Icons.label_outline_rounded),
            errorText: _submitted && _nameCtrl.text.trim().isEmpty
                ? l10n.error_required
                : null,
          ),
        ),
        const SizedBox(height: 14),

        // ── Type (add only) ─────────────────────────────────────────
        if (!isEdit) ...[
          TypeToggleChips(
            selectedValue: _type,
            firstValue: 'expense',
            firstLabel: l10n.categories_expense,
            firstLightTint: dangerColor(brightness).withValues(alpha: 0.12),
            secondValue: 'income',
            secondLabel: l10n.categories_income,
            secondLightTint: successColor(brightness).withValues(alpha: 0.12),
            onChanged: (v) => setState(() {
              _type = v;
              _parentId = null;
            }),
          ),
          const SizedBox(height: 14),
        ],

        // ── Parent Category (Subcategory support) ───────────────────
        Builder(builder: (ctx) {
          final app = ctx.watch<AppProvider>();
          final hasChildren =
              isEdit && app.subcategoriesOf(widget.existing!.id).isNotEmpty;
          if (hasChildren) return const SizedBox.shrink();
          final rootChoices = app
              .rootCategoriesForType(_type)
              .where((c) => !isEdit || c.id != widget.existing!.id)
              .toList();
          if (rootChoices.isEmpty) return const SizedBox.shrink();
          final validParentId =
              rootChoices.any((c) => c.id == _parentId) ? _parentId : null;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppDropdownFormField<String?>(
              key: ValueKey<String>('parent_dropdown_$_type'),
              value: validParentId,
              labelText: l10n.categories_parentCategory,
              prefixIcon: const Icon(Icons.account_tree_outlined),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.categories_noneRoot,
                      style: const TextStyle(fontSize: 13)),
                ),
                ...rootChoices.map(
                  (p) => DropdownMenuItem<String?>(
                    value: p.id,
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Color(p.colorValue),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(app.localizedCategoryName(p, l10n),
                            style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ],
              onChanged: (val) {
                setState(() {
                  _parentId = val;
                  if (val != null && !isEdit) {
                    final p = app.categoryById(val);
                    if (p != null) _color = p.colorValue;
                  }
                });
              },
            ),
          );
        }),

        // ── Color ─────────────────────────────────────────────────
        Text(
          l10n.categories_color,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _kCatColors
              .map(
                (col) => GestureDetector(
                  onTap: () => setState(() => _color = col),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 60),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(col),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == col ? cs.onSurface : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),

        // ── Icon picker ─────────────────────────────────────────────
        Text(
          l10n.categories_icon,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 8),

        // "Auto" chip
        GestureDetector(
          onTap: () => setState(() => _iconIndex = 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _iconIndex == 0
                  ? cs.primaryContainer
                  : cs.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: _iconIndex == 0 ? cs.primary : Colors.transparent),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                Icons.auto_awesome_outlined,
                size: 16,
                color: _iconIndex == 0
                    ? cs.primary
                    : cs.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.categories_autoBasedOnName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _iconIndex == 0
                      ? cs.primary
                      : cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ]),
          ),
        ),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemCount: kCategoryIconOptions.length,
          itemBuilder: (_, i) {
            final opt = kCategoryIconOptions[i];
            final oneBasedIndex = i + 1;
            final selected = _iconIndex == oneBasedIndex;
            final catColor = Color(_color);
            return Tooltip(
              message: localizedCategoryIconLabel(opt.label, l10n),
              child: GestureDetector(
                onTap: () => setState(() => _iconIndex = oneBasedIndex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  decoration: BoxDecoration(
                    color: selected
                        ? catColor
                        : catColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected
                          ? catColor
                          : catColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    opt.icon,
                    size: 20,
                    color: selected
                        ? onColorFor(catColor)
                        : catColor.withValues(alpha: 0.7),
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 16),
        SwitchListTile.adaptive(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          secondary: Icon(Icons.visibility_off_outlined, color: cs.primary),
          title: Text(
            l10n.categories_excludeFromTotals,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Text(
            l10n.categories_excludeFromTotalsSub,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
          value: _excludeFromTotals,
          onChanged: (v) {
            AppHaptics.tap(context, HapticStrength.selection);
            setState(() => _excludeFromTotals = v);
          },
        ),

        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            AppHaptics.tap(context, HapticStrength.light);
            _submit();
          },
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          child: Text(isEdit
              ? l10n.categories_saveChanges
              : l10n.categories_addCategory),
        ),
      ],
    );
  }
}
