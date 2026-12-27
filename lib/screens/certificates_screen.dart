// lib/screens/certificates_screen.dart
// note: Overview screen listing active and matured investment certificates with total principal and upcoming interest summary.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/certificate_sheet.dart';
import 'certificate_detail_screen.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  static void openSheet(BuildContext context, {Certificate? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CertificateSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final cur = app.settings.currency;
    final hideBalance = app.settings.hideBalance;

    final activeCerts = app.certificates.where((c) => !c.isSettled).toList();
    final settledCerts = app.certificates.where((c) => c.isSettled).toList();

    final bottomPad = 96.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.certificates_title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FintechFab(
        tooltip: l10n.certificates_addCertificate,
        color: kCertificateColor,
        onPressed: () => openSheet(context),
      ),
      body: Column(
        children: [
          if (app.certificates.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
              child: Row(
                children: [
                  FintechSummaryChip(
                    label: l10n.certificates_activePrincipal,
                    value: formatAmountMasked(
                      app.totalCertificatesValue,
                      cur,
                      hideBalance,
                    ),
                    color: kCertificateColor,
                  ),
                  const SizedBox(width: 10),
                  FintechSummaryChip(
                    label: l10n.certificates_activeCount,
                    value: '${activeCerts.length}',
                    color: cs.primary,
                  ),
                ],
              ),
            ),
          Expanded(
            child: app.certificates.isEmpty
                ? EmptyState(
                    icon: Icons.card_membership_rounded,
                    message: l10n.certificates_noCertificates,
                    subMessage: l10n.certificates_noCertificatesSub,
                  )
                : ListView(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(16, 8, 16, bottomPad),
                    children: [
                      if (activeCerts.isNotEmpty) ...[
                        SectionHeader(title: l10n.certificates_active),
                        ...activeCerts.map((c) => _CertificateCard(
                              cert: c,
                              bankName: app.accountById(c.accountId)?.name,
                              hideBalance: hideBalance,
                            )),
                        const SizedBox(height: 16),
                      ],
                      if (settledCerts.isNotEmpty) ...[
                        SectionHeader(title: l10n.certificates_matured),
                        ...settledCerts.map((c) => _CertificateCard(
                              cert: c,
                              bankName: app.accountById(c.accountId)?.name,
                              hideBalance: hideBalance,
                            )),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  final Certificate cert;
  final String? bankName;
  final bool hideBalance;
  const _CertificateCard({
    required this.cert,
    required this.bankName,
    required this.hideBalance,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final progress = cert.progress.clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            ExpensyRoute(
                builder: (_) => CertificateDetailScreen(certificate: cert)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cert.isSettled
                                ? cs.surfaceContainerHighest
                                : kCertificateColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            cert.isSettled
                                ? Icons.check_circle_outline
                                : Icons.receipt_long_rounded,
                            size: 18,
                            color: cert.isSettled
                                ? cs.onSurfaceVariant
                                : kCertificateColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cert.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 15),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (bankName != null)
                                Text(
                                  l10n.certificates_linkedBank(bankName!),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: cs.onSurface.withValues(alpha: 0.55),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatAmountMasked(
                          cert.amount,
                          cert.currency,
                          hideBalance,
                        ),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: kCertificateColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.certificates_percentPerAnnum(
                            cert.interestRate.toStringAsFixed(1),
                          ),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: kCertificateColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: cs.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    cert.isSettled ? cs.onSurfaceVariant : kCertificateColor,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.certificates_yieldSummary(
                        formatAmountMasked(
                          cert.periodicPayout,
                          cert.currency,
                          hideBalance,
                        ),
                        switch (cert.collectionType) {
                          'daily' => l10n.freq_daily,
                          'yearly' => l10n.freq_yearly,
                          _ => l10n.recurring_monthly,
                        },
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.7),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.certificates_maturesOn(
                        formatAppDate(cert.endDate),
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
