// lib/widgets/savings_goal_sheet.dart
// note: Bottom-sheet form for creating and editing savings goals with target amount, deadline, icon, and accent color.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'shared_widgets.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import 'app_numeric_keypad.dart';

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
  late TextEditingController _nameCtrl, _amountCtrl, _dateCtrl;
  int? _colorValue;
  late List<int> _colors;
  bool _submitted = false;
  bool _showAmountKeypad = false;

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
    _dateCtrl = TextEditingController(
        text: e?.targetDate != null
            ? DateFormat('yyyy-MM-dd').format(e!.targetDate!)
            : '');
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _dateCtrl.dispose();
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
      targetDate: _dateCtrl.text.trim().isEmpty
          ? null
          : DateTime.tryParse(_dateCtrl.text.trim()),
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
                onTap: () {
                  if (_showAmountKeypad) setState(() => _showAmountKeypad = false);
                },
                decoration: InputDecoration(
                  labelText: l10n.savings_goalName,
                  hintText: l10n.savings_goalNameHint,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.stars_rounded),
                  errorText: _submitted && _nameCtrl.text.trim().isEmpty
                      ? l10n.error_required
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amountCtrl,
                readOnly: true,
                showCursor: true,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _showAmountKeypad = true);
                },
                decoration: InputDecoration(
                  labelText: l10n.savings_targetAmount,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.monetization_on_outlined),
                  suffixIcon: _showAmountKeypad
                      ? IconButton(
                          icon: const Icon(Icons.keyboard_hide_outlined),
                          onPressed: () =>
                              setState(() => _showAmountKeypad = false),
                        )
                      : null,
                  errorText: _submitted &&
                          (double.tryParse(
                                      _amountCtrl.text.replaceAll(',', '')) ??
                                  0.0) <=
                              0
                      ? l10n.error_required
                      : null,
                ),
              ),
              if (_showAmountKeypad &&
                  MediaQuery.of(context).viewInsets.bottom < 100) ...[
                const SizedBox(height: 8),
                AppNumericKeypad(
                  compact: true,
                  controller: _amountCtrl,
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: () async {
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final initial = _dateCtrl.text.isNotEmpty
                      ? DateTime.tryParse(_dateCtrl.text) ?? today
                      : today;
                  final initialDay = DateTime(initial.year, initial.month, initial.day);
                  final safeFirst = initialDay.isBefore(today) ? initialDay : today;
                  final res = await showDatePicker(
                    context: context,
                    initialDate: initialDay,
                    firstDate: safeFirst,
                    lastDate: today.add(const Duration(days: 36500)),
                  );
                  if (res != null) {
                    setState(() {
                      _dateCtrl.text = DateFormat('yyyy-MM-dd').format(res);
                    });
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.savings_targetDateOptional,
                  hintText: l10n.savings_selectDate,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.date_range_outlined),
                  suffixIcon: _dateCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _dateCtrl.clear();
                            });
                          },
                        )
                      : null,
                ),
              ),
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
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16))),
                  child: Text(l10n.savings_saveGoal,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
      ],
    );
  }
}
