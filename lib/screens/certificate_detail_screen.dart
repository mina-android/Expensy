// lib/screens/certificate_detail_screen.dart
// note: Detailed breakdown of a single certificate of deposit including yield schedule, linked accounts, and early redemption.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../widgets/certificate_sheet.dart';
import '../widgets/fintech_components.dart';

class CertificateDetailScreen extends StatefulWidget {
  final Certificate certificate;
  const CertificateDetailScreen({super.key, required this.certificate});

  @override
  State<CertificateDetailScreen> createState() =>
      _CertificateDetailScreenState();
}

class _CertificateDetailScreenState extends State<CertificateDetailScreen> {
  late Certificate _cert;

  @override
  void initState() {
    super.initState();
    _cert = widget.certificate;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final hideBalance = app.settings.hideBalance;

    // Refresh live instance
    _cert = app.certificates.firstWhere(
      (c) => c.id == _cert.id,
      orElse: () => _cert,
    );

    final bank = app.accountById(_cert.accountId);
    final cur = _cert.currency;
    final progress = _cert.progress.clamp(0.0, 1.0);
    const tealAccent = kCertificateColor;
    final warningCol = warningColor(brightness);
    final bottomPad = 32.0 + MediaQuery.viewPaddingOf(context).bottom;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isEarlyRedeem = !_cert.isSettled &&
        DateTime(_cert.endDate.year, _cert.endDate.month, _cert.endDate.day)
            .isAfter(today);

    return Scaffold(
      appBar: AppBar(
        title: Text(_cert.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l10n.certificates_editCertificate,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => CertificateSheet(existing: _cert),
              );
            },
          ),
          IconButton(
            tooltip: l10n.certificates_deleteCertificate,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDeleteConfirm(
                context,
                _cert.name,
                l10n.certificates_confirmDeleteCertificate,
              );

              if (ok && context.mounted) {
                final msg = l10n.certificates_deleted;
                await app.deleteCertificate(_cert.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  showAppSnackbar(context, msg);
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: bottomPad),
        children: [
          // ── Header Summary Card ─────────────────────────────────────
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color:
                    cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: hairlineBorderColor(cs)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.certificates_amount.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        StatusBadge(
                          label: (_cert.isSettled
                                  ? l10n.certificates_settledCaps
                                  : l10n.certificates_activeCaps)
                              .toUpperCase(),
                          color: _cert.isSettled
                              ? cs.onSurfaceVariant
                              : tealAccent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatAmountMasked(_cert.amount, cur, hideBalance),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: _cert.isSettled ? cs.onSurface : tealAccent,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${l10n.certificates_collectedSoFar}: ${formatAmountMasked(_cert.totalCollectedAmount, cur, hideBalance)}',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressCard(
                      value: progress,
                      color: _cert.isSettled ? cs.outlineVariant : tealAccent,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Metadata Stats Grid ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              decoration: BoxDecoration(
                color:
                    cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: hairlineBorderColor(cs)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _CertStat(
                            l10n.certificates_annualRate,
                            '${_cert.interestRate.toStringAsFixed(1)}%',
                          ),
                        ),
                        Expanded(
                          child: _CertStat(
                            l10n.certificates_periodicYieldLabel,
                            formatAmountMasked(
                                _cert.periodicPayout, cur, hideBalance),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: _CertStat(
                            l10n.certificates_collectionType,
                            l10n.certificates_collectionDayLabel(
                              switch (_cert.collectionType) {
                                'daily' => l10n.freq_daily,
                                'yearly' => l10n.freq_yearly,
                                _ => l10n.recurring_monthly,
                              },
                              _cert.collectionDay,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _CertStat(
                            l10n.certificates_expectedTotal,
                            formatAmountMasked(
                                _cert.totalExpectedReturn, cur, hideBalance),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5),
                    Row(
                      children: [
                        Expanded(
                          child: _CertStat(
                            l10n.certificates_startDate,
                            formatAppDate(_cert.startDate),
                          ),
                        ),
                        Expanded(
                          child: _CertStat(
                            l10n.certificates_endDate,
                            formatAppDate(_cert.endDate),
                          ),
                        ),
                      ],
                    ),
                    if (bank != null) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        children: [
                          Expanded(
                            child: _CertStat(
                              l10n.certificates_linkedBankAccount,
                              bank.name,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_cert.notes.trim().isNotEmpty) ...[
                      const Divider(height: 16, thickness: 0.5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.lended_person_notesOptional,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _cert.notes,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // ── Actions Section ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
            child: _cert.isSettled
                ? Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: hairlineBorderColor(cs)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            color: cs.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          l10n.certificates_maturedAndSettled,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isEarlyRedeem) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: warningCol.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: warningCol.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber_rounded,
                                  color: warningCol, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.certificates_earlyRedeemBanner(
                                    formatAppDate(_cert.endDate),
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: warningCol,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: tealAccent,
                          foregroundColor: onColorFor(tealAccent),
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.assignment_turned_in_rounded,
                            size: 20),
                        label: Text(
                          l10n.certificates_redeem,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        onPressed: () async {
                          final baseMsg = l10n.certificates_redeemConfirm(
                            _cert.name,
                            formatAmount(_cert.amount, cur),
                          );
                          final dialogContent = isEarlyRedeem
                              ? '$baseMsg\n\n${l10n.certificates_earlyRedeemWarning(formatAppDate(_cert.endDate))}'
                              : baseMsg;
                          final confirm = await FintechDialog.show(
                            context,
                            icon: Icon(
                              isEarlyRedeem
                                  ? Icons.warning_amber_rounded
                                  : Icons.card_membership_rounded,
                              color: isEarlyRedeem ? warningCol : tealAccent,
                              size: 28,
                            ),
                            title: l10n.certificates_redeem,
                            content: dialogContent,
                            confirmText: l10n.certificates_redeem,
                            cancelText: l10n.shared_widgets_cancel,
                          );

                          if (confirm == true && context.mounted) {
                            try {
                              await app.redeemCertificate(
                                _cert.id,
                                returnPrincipal: true,
                              );
                              if (context.mounted) {
                                showAppSnackbar(
                                    context, l10n.certificates_redeemedSuccess);
                              }
                            } on RatesUnavailableException catch (e) {
                              if (context.mounted) {
                                showAppSnackbar(context, e.message);
                              }
                            }
                          }
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CertStat extends StatelessWidget {
  final String label;
  final String value;
  const _CertStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
