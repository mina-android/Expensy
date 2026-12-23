// lib/screens/invoice_detail_screen.dart
// note: Full-screen detail & pinch-to-zoom multi-page viewer for saved invoices.
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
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

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final inv = app.invoices.firstWhere(
      (i) => i.id == invoice.id,
      orElse: () => invoice,
    );
    final cs = Theme.of(context).colorScheme;
    final storage = InvoiceStorageService();

    return Scaffold(
      appBar: AppBar(
        title: Text(inv.title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => InvoiceSheet.show(context, existing: inv),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDeleteConfirm(
                context,
                inv.title,
                'Delete this invoice and its saved scan?',
              );
              if (!ok || !context.mounted) return;
              final undo = await app.deleteInvoiceWithUndo(inv.id);
              if (context.mounted) {
                Navigator.pop(context);
                showAppSnackbar(
                  context,
                  'Deleted "${inv.title}"',
                  onUndo: undo,
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Multi-page image or PDF viewer
          if (inv.filePaths.isNotEmpty) ...[
            if (inv.isPdf)
              FutureBuilder<String>(
                future: storage.absolutePath(inv.filePaths.first),
                builder: (_, snap) {
                  final path = snap.data;
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: hairlineBorderColor(cs)),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.picture_as_pdf_rounded,
                            size: 54, color: cs.error),
                        const SizedBox(height: 10),
                        const Text('PDF Invoice Document',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: path == null
                                  ? null
                                  : () async {
                                      final bytes =
                                          await File(path).readAsBytes();
                                      await Printing.layoutPdf(
                                          onLayout: (_) async => bytes);
                                    },
                              icon: const Icon(Icons.visibility_outlined),
                              label: const Text('Open / Print'),
                            ),
                            const SizedBox(width: 10),
                            FilledButton.icon(
                              onPressed: path == null
                                  ? null
                                  : () async {
                                      final bytes =
                                          await File(path).readAsBytes();
                                      await Printing.sharePdf(
                                        bytes: bytes,
                                        filename: '${inv.title}.pdf',
                                      );
                                    },
                              icon: const Icon(Icons.share_outlined),
                              label: const Text('Share'),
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
                  itemBuilder: (_, idx) => FutureBuilder<String>(
                    future: storage.absolutePath(inv.filePaths[idx]),
                    builder: (_, snap) {
                      final path = snap.data;
                      if (path == null || !File(path).existsSync()) {
                        return Container(
                          decoration: BoxDecoration(
                            color: cs.surfaceContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Center(
                              child: Icon(Icons.broken_image_outlined, size: 40)),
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
                                File(path),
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
                    formatAmount(inv.amount, inv.currency),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                ],
                _row(context, 'Store / Vendor',
                    inv.vendor.isNotEmpty ? inv.vendor : '—'),
                _row(context, 'Purchase Date',
                    DateFormat('d MMM yyyy').format(inv.purchaseDate)),
                if (inv.categoryTag.isNotEmpty)
                  _row(context, 'Tag', inv.categoryTag),
                if (inv.hasWarranty) ...[
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Warranty Status',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (inv.isWarrantyActive
                                  ? (inv.isWarrantyExpiringSoon
                                      ? kWarningColor
                                      : kSuccessColor)
                                  : kDangerColor)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          inv.isWarrantyActive
                              ? '${inv.warrantyDaysRemaining}d remaining'
                              : 'Expired',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: inv.isWarrantyActive
                                ? (inv.isWarrantyExpiringSoon
                                    ? kWarningColor
                                    : kSuccessColor)
                                : kDangerColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: inv.warrantyProgress,
                      minHeight: 7,
                      color: inv.isWarrantyActive
                          ? (inv.isWarrantyExpiringSoon
                              ? kWarningColor
                              : kSuccessColor)
                          : kDangerColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Valid until ${DateFormat('d MMM yyyy').format(inv.warrantyEndDate!)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
                if (inv.notes.isNotEmpty) ...[
                  const Divider(height: 20),
                  Text('Notes',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withValues(alpha: 0.55))),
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
