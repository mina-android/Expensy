// lib/screens/invoice_detail_screen.dart
// note: Full-screen detail & pinch-to-zoom multi-page viewer for saved invoices.
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/invoice_storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/snackbar.dart';
import '../widgets/invoice_sheet.dart';
import '../widgets/shared_widgets.dart';

class InvoiceDetailScreen extends StatelessWidget {
  final Invoice invoice;
  const InvoiceDetailScreen({super.key, required this.invoice});

  static String _sanitizeFilename(String title) {
    final cleaned = title
        .replaceAll(RegExp(r'[/\\:*?"<>|]'), '_')
        .trim();
    return cleaned.isEmpty ? 'invoice' : cleaned;
  }

  static Future<File?> _resolveFile(String relPath) async {
    try {
      final path = await InvoiceStorageService().absolutePath(relPath);
      final file = File(path);
      return await file.exists() ? file : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final inv = app.invoices.firstWhere(
      (i) => i.id == invoice.id,
      orElse: () => invoice,
    );
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final successCol = successColor(brightness);
    final warningCol = warningColor(brightness);
    final dangerCol = dangerColor(brightness);
    final warrantyCol = inv.isWarrantyActive
        ? (inv.isWarrantyExpiringSoon ? warningCol : successCol)
        : dangerCol;
    final bottomPad = 32.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(inv.title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l10n.invoices_editInvoice,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => InvoiceSheet.show(context, existing: inv),
          ),
          IconButton(
            tooltip: l10n.invoices_deleteInvoice,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDeleteConfirm(
                context,
                inv.title,
                l10n.invoices_deleteConfirm,
              );
              if (!ok || !context.mounted) return;
              final undo = await app.deleteInvoiceWithUndo(inv.id);
              if (context.mounted) {
                Navigator.pop(context);
                showAppSnackbar(
                  context,
                  l10n.common_itemDeleted(inv.title),
                  onUndo: undo,
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(16, 8, 16, bottomPad),
        children: [
          // Multi-page image or PDF viewer
          if (inv.filePaths.isNotEmpty) ...[
            if (inv.isPdf)
              FutureBuilder<File?>(
                future: _resolveFile(inv.filePaths.first),
                builder: (_, snap) {
                  final file = snap.data;
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: hairlineBorderColor(cs)),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          file != null
                              ? Icons.picture_as_pdf_rounded
                              : Icons.broken_image_outlined,
                          size: 54,
                          color: file != null ? cs.error : cs.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          file != null
                              ? l10n.invoices_pdfDocument
                              : l10n.invoices_pdfMissing,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: file == null
                                  ? null
                                  : () async {
                                      try {
                                        if (!file.existsSync()) {
                                          if (context.mounted) {
                                            showAppSnackbar(
                                              context,
                                              l10n.invoices_pdfMissing,
                                            );
                                          }
                                          return;
                                        }
                                        final bytes = await file.readAsBytes();
                                        await Printing.layoutPdf(
                                            onLayout: (_) async => bytes);
                                      } catch (_) {
                                        if (context.mounted) {
                                          showAppSnackbar(
                                            context,
                                            l10n.invoices_pdfOpenFailed,
                                          );
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.visibility_outlined),
                              label: Text(l10n.invoices_openPrint),
                            ),
                            const SizedBox(width: 10),
                            FilledButton.icon(
                              onPressed: file == null
                                  ? null
                                  : () async {
                                      try {
                                        if (!file.existsSync()) {
                                          if (context.mounted) {
                                            showAppSnackbar(
                                              context,
                                              l10n.invoices_pdfMissing,
                                            );
                                          }
                                          return;
                                        }
                                        final bytes = await file.readAsBytes();
                                        await Printing.sharePdf(
                                          bytes: bytes,
                                          filename:
                                              '${_sanitizeFilename(inv.title)}.pdf',
                                        );
                                      } catch (_) {
                                        if (context.mounted) {
                                          showAppSnackbar(
                                            context,
                                            l10n.invoices_pdfShareFailed,
                                          );
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.share_outlined),
                              label: Text(l10n.common_share),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              )
            else
              SizedBox(
                height: 360,
                child: PageView.builder(
                  itemCount: inv.filePaths.length,
                  itemBuilder: (_, idx) => FutureBuilder<File?>(
                    future: _resolveFile(inv.filePaths[idx]),
                    builder: (_, snap) {
                      final file = snap.data;
                      if (file == null) {
                        return Container(
                          decoration: BoxDecoration(
                            color: cs.surfaceContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Center(
                              child: Icon(Icons.broken_image_outlined,
                                  size: 40)),
                        );
                      }
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            InteractiveViewer(
                              minScale: 1,
                              maxScale: 4,
                              child: Image.file(
                                file,
                                fit: BoxFit.contain,
                              ),
                            ),
                            if (inv.filePaths.length > 1)
                              PositionedDirectional(
                                bottom: 10,
                                end: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${idx + 1} / ${inv.filePaths.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],

          // Metadata summary card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: hairlineBorderColor(cs)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (inv.amount > 0) ...[
                  Text(
                    formatAmountMasked(
                      inv.amount,
                      inv.currency,
                      app.settings.hideBalance,
                    ),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                ],
                _row(context, l10n.invoices_vendor,
                    inv.vendor.isNotEmpty ? inv.vendor : '—'),
                _row(context, l10n.invoices_purchaseDate,
                    formatAppDate(inv.purchaseDate)),
                if (inv.categoryTag.isNotEmpty)
                  _row(context, l10n.invoices_tag, inv.categoryTag),
                if (inv.hasWarranty) ...[
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.invoices_warrantyStatus,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      StatusBadge(
                        label: inv.isWarrantyActive
                            ? l10n.invoices_daysRemaining(
                                inv.warrantyDaysRemaining ?? 0)
                            : l10n.invoices_filterExpired,
                        color: warrantyCol,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: inv.warrantyProgress,
                      minHeight: 7,
                      color: warrantyCol,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.invoices_validUntil(
                        formatAppDate(inv.warrantyEndDate!)),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
                if (inv.notes.isNotEmpty) ...[
                  const Divider(height: 20),
                  Text(
                    l10n.loans_notes,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(inv.notes),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 12.5, color: cs.onSurface.withValues(alpha: 0.6))),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
