// lib/screens/invoices_screen.dart
// note: Standalone Invoices Vault with camera document scanner, gallery/PDF import,
// offline OCR pre-fill, warranty tracking, search, and filters.
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/invoice_storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/snackbar.dart';
import '../widgets/fintech_components.dart';
import '../widgets/invoice_sheet.dart';
import '../widgets/shared_widgets.dart';
import 'invoice_detail_screen.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  String _filter = 'all'; // all | active_warranty | expired

  Future<void> _scanWithCamera() async {
    final storage = InvoiceStorageService();
    final res = await storage.scanWithMlKit();
    if (!mounted) return;
    if (res.isOk) {
      await InvoiceSheet.show(
        context,
        initialTempPaths: res.filePaths,
        initialMimeType: 'image/jpeg',
        initialOcrText: res.ocrText,
      );
      return;
    }
    if (res.isCancelled) return;
    showAppSnackbar(
      context,
      res.errorMessage?.isNotEmpty == true
          ? 'Could not scan invoice: ${res.errorMessage}'
          : 'Camera scanner unavailable. You can import from Gallery or PDF instead.',
    );
  }

  Future<void> _importGallery() async {
    final picked = await FilePickerPlatform.instance.pickFiles(
      type: FileType.image,
    );
    if (picked.isEmpty || !mounted) return;
    final paths =
        picked.map((f) => f.path).whereType<String>().toList();
    if (paths.isEmpty) return;
    final ocr = await InvoiceStorageService().runOcr(paths.first);
    if (!mounted) return;
    await InvoiceSheet.show(
      context,
      initialTempPaths: paths,
      initialMimeType: 'image/jpeg',
      initialOcrText: ocr,
    );
  }

  Future<void> _importPdf() async {
    final picked = await FilePickerPlatform.instance.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (picked.isEmpty || !mounted) return;
    final path = picked.first.path;
    if (path == null) return;
    await InvoiceSheet.show(
      context,
      initialTempPaths: [path],
      initialMimeType: 'application/pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final invoiceYellow = invoiceAccentColor(brightness);
    final all = app.invoices;
    final activeWarranties = all.where((i) => i.isWarrantyActive).length;
    final expiredCount =
        all.where((i) => i.hasWarranty && !i.isWarrantyActive).length;
    final expiringSoon = all.where((i) => i.isWarrantyExpiringSoon).length;

    final filtered = all.where((inv) {
      if (_filter == 'active_warranty' && !inv.isWarrantyActive) return false;
      if (_filter == 'expired' &&
          (!inv.hasWarranty || inv.isWarrantyActive)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices Vault',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          if (all.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  FintechSummaryChip(
                    label: 'Saved',
                    value: '${all.length}',
                    color: invoiceYellow,
                  ),
                  const SizedBox(width: 8),
                  FintechSummaryChip(
                    label: 'Warranties',
                    value: '$activeWarranties',
                    color: kSuccessColor,
                  ),
                  const SizedBox(width: 8),
                  FintechSummaryChip(
                    label: 'Expiring ≤30d',
                    value: '$expiringSoon',
                    color: expiringSoon > 0 ? kWarningColor : cs.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: FintechSegmentedControl<String>(
              activeColor: invoiceYellow,
              activeTextColor:
                  ThemeData.estimateBrightnessForColor(invoiceYellow) ==
                          Brightness.dark
                      ? Colors.white
                      : Colors.black87,
              selectedValue: _filter,
              onValueChanged: (val) => setState(() => _filter = val),
              items: [
                FintechSegmentItem<String>(
                  value: 'all',
                  label: 'All',
                  badge: '${all.length}',
                ),
                FintechSegmentItem<String>(
                  value: 'active_warranty',
                  label: 'Active',
                  badge: '$activeWarranties',
                ),
                FintechSegmentItem<String>(
                  value: 'expired',
                  label: 'Expired',
                  badge: '$expiredCount',
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.document_scanner_outlined,
                    message: 'No invoices saved yet',
                    subMessage:
                        'Tap + to scan a receipt with your camera or import a photo / PDF.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _InvoiceCard(inv: filtered[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: ExpandableFab(
        label: '',
        showLabel: false,
        color: invoiceYellow,
        items: [
          ExpandableFabItem(
            label: 'Scan Invoice',
            icon: Icons.document_scanner_rounded,
            color: invoiceYellow,
            onTap: _scanWithCamera,
          ),
          ExpandableFabItem(
            label: 'From Gallery',
            icon: Icons.photo_library_outlined,
            color: kSuccessColor,
            onTap: _importGallery,
          ),
          ExpandableFabItem(
            label: 'Import PDF',
            icon: Icons.picture_as_pdf_outlined,
            color: kDangerColor,
            onTap: _importPdf,
          ),
        ],
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  final Invoice inv;
  const _InvoiceCard({required this.inv});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final storage = InvoiceStorageService();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          ExpensyRoute(builder: (_) => InvoiceDetailScreen(invoice: inv)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: inv.filePaths.isEmpty
                    ? Icon(Icons.receipt_long_rounded,
                        color: invoiceAccentColor(Theme.of(context).brightness))
                    : (inv.isPdf
                        ? Icon(Icons.picture_as_pdf_rounded, color: cs.error)
                        : FutureBuilder<String>(
                            future: storage.absolutePath(inv.filePaths.first),
                            builder: (_, snap) {
                              final p = snap.data;
                              if (p != null && File(p).existsSync()) {
                                return Image.file(File(p), fit: BoxFit.cover);
                              }
                              return const Icon(Icons.image_outlined);
                            },
                          )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (inv.vendor.isNotEmpty) inv.vendor,
                        formatAppDate(inv.purchaseDate),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    if (inv.hasWarranty) ...[
                      const SizedBox(height: 4),
                      Text(
                        inv.isWarrantyActive
                            ? 'Warranty: ${inv.warrantyDaysRemaining}d left'
                            : 'Warranty expired',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: inv.isWarrantyActive
                              ? (inv.isWarrantyExpiringSoon
                                  ? kWarningColor
                                  : kSuccessColor)
                              : kDangerColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (inv.amount > 0) ...[
                const SizedBox(width: 8),
                Text(
                  formatAmount(inv.amount, inv.currency),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
