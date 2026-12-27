// lib/widgets/installment_completed_dialog.dart
// note: Celebratory modal dialog displayed when a recurring expense installment
// completes its final payment and is automatically removed from active schedules.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

class InstallmentCompletedDialog extends StatefulWidget {
  final CompletedInstallmentCelebration celebration;

  const InstallmentCompletedDialog({
    super.key,
    required this.celebration,
  });

  static Future<void> show(
    BuildContext context,
    CompletedInstallmentCelebration celebration,
  ) {
    AppHaptics.tap(context, HapticStrength.heavy);
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => InstallmentCompletedDialog(celebration: celebration),
    );
  }

  @override
  State<InstallmentCompletedDialog> createState() =>
      _InstallmentCompletedDialogState();
}

class _InstallmentCompletedDialogState extends State<InstallmentCompletedDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final app = Provider.of<AppProvider?>(context);
    final hideBalance = app?.settings.hideBalance ?? false;
    final c = widget.celebration;
    final accent = successColor(cs.brightness);

    return Dialog(
      backgroundColor: popupSurfaceColor(cs),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: popupBorderSide(cs),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scale,
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: 0.28),
                      accent.withValues(alpha: 0.08),
                    ],
                  ),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.45),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.celebration_rounded,
                  size: 42,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.installment_congratulations,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.installment_completedMessage(c.name),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.72),
                  ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh.withValues(
                  alpha: isAmoledSurface(cs) ? 0.5 : 0.7,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: hairlineBorderColor(cs)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.installment_totalPaidCaps,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: cs.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            formatAmountMasked(
                              c.totalPaid,
                              c.currency,
                              hideBalance,
                            ),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.installment_paymentsCaps,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${c.totalPayments} / ${c.totalPayments}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.installment_completedFooter,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                color: cs.onSurface.withValues(alpha: 0.52),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: onColorFor(accent),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  Navigator.pop(context);
                },
                child: Text(
                  l10n.installment_awesome,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
