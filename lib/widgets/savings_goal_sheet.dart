// lib/widgets/savings_goal_sheet.dart
// note: Bottom-sheet form for creating and editing savings goals with target amount, deadline, icon, and accent color.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'shared_widgets.dart';
import 'fintech_components.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../l10n/app_localizations.dart';
import 'app_numeric_keypad.dart' show ExpressionEvaluator;

// ── class SavingsGoalSheet ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for SavingsGoalSheet.
class SavingsGoalSheet extends StatefulWidget {
  final SavingsGoal? existing;
  final String? initialName;
  final double? initialTargetAmount;
  final String? wishlistItemId;

  const SavingsGoalSheet({
    super.key,
    this.existing,
    this.initialName,
    this.initialTargetAmount,
    this.wishlistItemId,
  });

  @override
  State<SavingsGoalSheet> createState() => _SavingsGoalSheetState();
}

// ── class _SavingsGoalSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _SavingsGoalSheetState.
class _SavingsGoalSheetState extends State<SavingsGoalSheet> {
  late TextEditingController _nameCtrl, _amountCtrl;
  DateTime? _targetDate;
  int? _colorValue;
  late List<int> _colors;
  bool _submitted = false;

  @override
  // Helper method `didChangeDependencies`: handles user action or computes derived UI state.
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_colorValue == null) {
      final primary = Theme.of(context).colorScheme.primary.toARGB32();
      _colors = [
        primary,
        kAssetsColorValue,
        kSuccessColorValue,
        kDangerColorValue,
        kWarningColorValue,
        0xFF00838F,
        0xFF6A1B9A,
        0xFF37474F,
      ];
      _colorValue = widget.existing?.colorValue ?? primary;
    }
  }

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? widget.initialName);
    _amountCtrl = TextEditingController(
        text: e != null
            ? e.targetAmount.toStringAsFixed(2).replaceAll('.00', '')
            : (widget.initialTargetAmount != null &&
                    widget.initialTargetAmount! > 0
                ? widget.initialTargetAmount!
                    .toStringAsFixed(2)
                    .replaceAll('.00', '')
                : ''));
    _targetDate = e?.targetDate;
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  // Helper method `_save`: handles user action or computes derived UI state.
  Future<void> _save() async {
    setState(() => _submitted = true);
    final name = _nameCtrl.text.trim();
    final rawAmt = _amountCtrl.text.replaceAll(',', '').trim();
    final amount = ExpressionEvaluator.evaluate(rawAmt) ??
        double.tryParse(rawAmt) ??
        0.0;
    if (name.isEmpty || amount <= 0) return;

    final app = context.read<AppProvider>();
    final isNew = widget.existing == null;
    final linkedWishlistItemId =
        widget.existing?.wishlistItemId ?? widget.wishlistItemId;

    final goal = SavingsGoal(
      id: widget.existing?.id ?? app.newId(),
      name: name,
      targetAmount: amount,
      currentAmount: widget.existing?.currentAmount ?? 0.0,
      currency: widget.existing?.currency ?? app.settings.currency,
      targetDate: _targetDate,
      colorValue: _colorValue!,
      isCompleted: widget.existing?.isCompleted ?? false,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
      completedAt: widget.existing?.completedAt,
      wishlistItemId: linkedWishlistItemId,
    );

    if (isNew) {
      if (linkedWishlistItemId != null) {
        final w = app.wishlist
            .where((item) => item.id == linkedWishlistItemId)
            .firstOrNull;
        if (w != null) {
          await app.createGoalForWishlist(w, goal);
        } else {
          await app.addSavingsGoal(goal);
        }
      } else {
        await app.addSavingsGoal(goal);
      }
    } else {
      await app.updateSavingsGoal(goal);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isNew = widget.existing == null;

    return SheetShell(
      showHandle: true,
      title: isNew ? l10n.savings_newGoal : l10n.savings_editGoal,
      children: [
        if (widget.wishlistItemId != null ||
            widget.existing?.wishlistItemId != null) ...[
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: kSuccessColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: kSuccessColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 16, color: kSuccessColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.savings_linkedWishlist(widget.initialName ??
                              widget.existing?.name ??
                              ''),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: kSuccessColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.savings_goalName,
                  hintText: l10n.savings_goalNameHint,
                  prefixIcon: const Icon(Icons.stars_rounded),
                  errorText: _submitted && _nameCtrl.text.trim().isEmpty
                      ? l10n.error_required
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              AmountInputField(
                controller: _amountCtrl,
                labelText: l10n.savings_targetAmount,
                prefixIcon: const Icon(Icons.monetization_on_outlined),
                compact: true,
                onChanged: (_) => setState(() {}),
                errorText: _submitted &&
                        ((ExpressionEvaluator.evaluate(
                                    _amountCtrl.text.replaceAll(',', '').trim()) ??
                                double.tryParse(
                                    _amountCtrl.text.replaceAll(',', '').trim()) ??
                                0.0) <=
                            0)
                    ? l10n.error_required
                    : null,
              ),
              const SizedBox(height: 16),
              Builder(builder: (context) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final initialDay = _targetDate != null
                    ? DateTime(
                        _targetDate!.year, _targetDate!.month, _targetDate!.day)
                    : today;
                final safeFirst =
                    initialDay.isBefore(today) ? initialDay : today;
                return FintechDateField(
                  label: l10n.savings_targetDateOptional,
                  placeholder: l10n.savings_selectDate,
                  value: _targetDate,
                  firstDate: safeFirst,
                  lastDate: today.add(const Duration(days: 36500)),
                  prefixIcon: Icons.date_range_outlined,
                  onDateSelected: (res) => setState(() => _targetDate = res),
                  onClear: () => setState(() => _targetDate = null),
                );
              }),
              const SizedBox(height: 24),
              Text(l10n.categories_color,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _colors.map((c) {
                  final color = Color(c);
                  final sel = _colorValue == c;
                  return GestureDetector(
                    onTap: () => setState(() => _colorValue = c),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: sel
                            ? Border.all(color: cs.onSurface, width: 3)
                            : null,
                      ),
                      child: sel
                          ? Icon(Icons.check,
                              color: color.computeLuminance() > 0.5
                                  ? Colors.black
                                  : Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(l10n.savings_saveGoal,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
      ],
    );
  }
}
