// lib/screens/invoices_screen.dart
// note: Standalone Invoices Vault with camera document scanner, gallery/PDF import,
// offline OCR pre-fill, warranty tracking, collapsible search, sort, and filters.
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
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
  bool _showSearch = false;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _resolveLangHint(BuildContext context) {
    final app = context.read<AppProvider>();
    return Localizations.maybeLocaleOf(context)?.languageCode ??
        app.settings.languageCode;
  }

  Future<void> _scanWithCamera() async {
    final storage = InvoiceStorageService();
    final langHint = _resolveLangHint(context);
    final res = await storage.scanWithMlKit(langHint: langHint);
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
    final l10n = AppLocalizations.of(context)!;
    showAppSnackbar(
      context,
      res.errorMessage?.isNotEmpty == true
          ? l10n.invoices_scanError(res.errorMessage!)
          : l10n.invoices_scannerUnavailable,
    );
  }

  Future<void> _importGallery() async {
    final picked = await FilePickerPlatform.instance.pickFiles(
      type: FileType.image,
    );
    if (picked.isEmpty || !mounted) return;
    final paths = picked.map((f) => f.path).whereType<String>().toList();
    if (paths.isEmpty) return;
    final langHint = _resolveLangHint(context);
    final ocr =
        await InvoiceStorageService().runOcrMulti(paths, langHint: langHint);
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

  void _showSortSheet(BuildContext context, AppProvider app) {
    final current = app.settings.invoicesSortBy;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final options = [
      ('newest', l10n.invoices_sortNewest, Icons.schedule_rounded),
      (
        'warranty_asc',
        l10n.invoices_sortWarrantyAsc,
        Icons.verified_user_outlined,
      ),
      ('amount_desc', l10n.invoices_sortAmountDesc, Icons.payments_outlined),
    ];

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SheetShell(
        showHandle: true,
        title: l10n.invoices_sortBy,
        children: [
          for (final opt in options)
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Icon(
                opt.$3,
                color: current == opt.$1 ? cs.primary : cs.onSurfaceVariant,
              ),
              title: Text(
                opt.$2,
                style: TextStyle(
                  fontWeight:
                      current == opt.$1 ? FontWeight.w800 : FontWeight.w500,
                  color: current == opt.$1 ? cs.primary : cs.onSurface,
                ),
              ),
              trailing: current == opt.$1
                  ? Icon(Icons.check_rounded, color: cs.primary)
                  : null,
              onTap: () {
                app.updateSetting('invoicesSortBy', opt.$1);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final invoiceYellow = invoiceAccentColor(brightness);
    final successCol = successColor(brightness);
    final warningCol = warningColor(brightness);
    final dangerCol = dangerColor(brightness);
    final hideBalance = app.settings.hideBalance;
    final sortBy = app.settings.invoicesSortBy;

    final all = app.invoices;
    final activeWarranties = all.where((i) => i.isWarrantyActive).length;
    final expiredCount =
        all.where((i) => i.hasWarranty && !i.isWarrantyActive).length;
    final expiringSoon = all.where((i) => i.isWarrantyExpiringSoon).length;

    final q = _query.trim().toLowerCase();
    final filtered = all.where((inv) {
      if (_filter == 'active_warranty' && !inv.isWarrantyActive) return false;
      if (_filter == 'expired' &&
          (!inv.hasWarranty || inv.isWarrantyActive)) {
        return false;
      }
      if (q.isNotEmpty) {
        final match = inv.title.toLowerCase().contains(q) ||
            inv.vendor.toLowerCase().contains(q) ||
            inv.categoryTag.toLowerCase().contains(q) ||
            inv.notes.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (sortBy) {
        case 'warranty_asc':
          final aEnd = a.hasWarranty && a.isWarrantyActive
              ? a.warrantyEndDate!
              : null;
          final bEnd = b.hasWarranty && b.isWarrantyActive
              ? b.warrantyEndDate!
              : null;
          if (aEnd != null && bEnd != null) return aEnd.compareTo(bEnd);
          if (aEnd != null) return -1;
          if (bEnd != null) return 1;
          return b.purchaseDate.compareTo(a.purchaseDate);
        case 'amount_desc':
          final cmp = b.amount.compareTo(a.amount);
          return cmp != 0 ? cmp : b.purchaseDate.compareTo(a.purchaseDate);
        case 'newest':
        default:
          return b.purchaseDate.compareTo(a.purchaseDate);
      }
    });

    final bottomPad = 100.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.invoices_title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: FintechCircleButton(
              icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
              tooltip: _showSearch
                  ? l10n.invoices_closeSearchTooltip
                  : l10n.invoices_searchTooltip,
              color: _showSearch ? cs.primaryContainer : null,
              iconColor: _showSearch ? cs.primary : null,
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchCtrl.clear();
                    _query = '';
                  }
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: FintechCircleButton(
              icon: Icons.sort_rounded,
              tooltip: l10n.invoices_sortTooltip,
              color: sortBy != 'newest' ? cs.primaryContainer : null,
              iconColor: sortBy != 'newest' ? cs.primary : null,
              onPressed: () => _showSortSheet(context, app),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          CollapsibleFintechSearchBar(
            visible: _showSearch,
            controller: _searchCtrl,
            hintText: l10n.invoices_searchHint,
            autofocus: true,
            margin: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 8),
            onChanged: (v) => setState(() => _query = v),
            onClear: () => setState(() => _query = ''),
          ),
          if (all.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 8),
              child: Row(
                children: [
                  FintechSummaryChip(
                    label: l10n.savings_saved,
                    value: '${all.length}',
                    color: invoiceYellow,
                  ),
                  const SizedBox(width: 8),
                  FintechSummaryChip(
                    label: l10n.invoices_warranties,
                    value: '$activeWarranties',
                    color: successCol,
                  ),
                  const SizedBox(width: 8),
                  FintechSummaryChip(
                    label: l10n.invoices_expiringSoon,
                    value: '$expiringSoon',
                    color: expiringSoon > 0 ? warningCol : cs.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 10),
            child: FintechSegmentedControl<String>(
              activeColor: invoiceYellow,
              activeTextColor: onColorFor(invoiceYellow),
              selectedValue: _filter,
              onValueChanged: (val) => setState(() => _filter = val),
              items: [
                FintechSegmentItem<String>(
                  value: 'all',
                  label: l10n.transactions_all,
                  badge: '${all.length}',
                ),
                FintechSegmentItem<String>(
                  value: 'active_warranty',
                  label: l10n.certificates_active,
                  badge: '$activeWarranties',
                ),
                FintechSegmentItem<String>(
                  value: 'expired',
                  label: l10n.invoices_filterExpired,
                  badge: '$expiredCount',
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: q.isNotEmpty
                        ? Icons.search_off_rounded
                        : Icons.document_scanner_outlined,
                    message: q.isNotEmpty
                        ? l10n.invoices_noMatches
                        : l10n.invoices_emptyTitle,
                    subMessage: q.isNotEmpty
                        ? l10n.invoices_noMatchesSub
                        : l10n.invoices_emptySub,
                  )
                : ListView.builder(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(16, 4, 16, bottomPad),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _InvoiceCard(
                      inv: filtered[i],
                      hideBalance: hideBalance,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        showLabel: true,
        color: invoiceYellow,
        items: [
          ExpandableFabItem(
            label: l10n.invoices_scanInvoice,
            icon: Icons.document_scanner_rounded,
            color: invoiceYellow,
            onTap: _scanWithCamera,
          ),
          ExpandableFabItem(
            label: l10n.invoices_fromGallery,
            icon: Icons.photo_library_outlined,
            color: successCol,
            onTap: _importGallery,
          ),
          ExpandableFabItem(
            label: l10n.invoices_importPdf,
            icon: Icons.picture_as_pdf_outlined,
            color: dangerCol,
            onTap: _importPdf,
          ),
        ],
      ),
    );
  }
}

class _InvoiceCard extends StatefulWidget {
  final Invoice inv;
  final bool hideBalance;
  const _InvoiceCard({required this.inv, required this.hideBalance});

  @override
  State<_InvoiceCard> createState() => _InvoiceCardState();
}

class _InvoiceCardState extends State<_InvoiceCard> {
  Future<File?>? _thumbFuture;

  @override
  void initState() {
    super.initState();
    _initThumb();
  }

  @override
  void didUpdateWidget(covariant _InvoiceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldPath = oldWidget.inv.filePaths.firstOrNull;
    final newPath = widget.inv.filePaths.firstOrNull;
    if (oldPath != newPath || oldWidget.inv.isPdf != widget.inv.isPdf) {
      _initThumb();
    }
  }

  void _initThumb() {
    final inv = widget.inv;
    if (inv.filePaths.isEmpty || inv.isPdf) {
      _thumbFuture = null;
      return;
    }
    _thumbFuture = _resolveExistingFile(inv.filePaths.first);
  }

  Future<File?> _resolveExistingFile(String relPath) async {
    try {
      final abs = await InvoiceStorageService().absolutePath(relPath);
      final f = File(abs);
      return await f.exists() ? f : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = widget.inv;
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final successCol = successColor(brightness);
    final warningCol = warningColor(brightness);
    final dangerCol = dangerColor(brightness);

    return FintechCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      color: cs.surfaceContainer,
      onTap: () => Navigator.push(
        context,
        ExpensyRoute(builder: (_) => InvoiceDetailScreen(invoice: inv)),
      ),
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
                        color: invoiceAccentColor(brightness))
                    : (inv.isPdf
                        ? Icon(Icons.picture_as_pdf_rounded, color: cs.error)
                        : FutureBuilder<File?>(
                            future: _thumbFuture,
                            builder: (_, snap) {
                              final file = snap.data;
                              if (file != null) {
                                return Image.file(
                                  file,
                                  fit: BoxFit.cover,
                                  cacheWidth: 162,
                                );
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
                      const SizedBox(height: 6),
                      StatusBadge(
                        label: inv.isWarrantyActive
                            ? l10n.invoices_warrantyDaysLeft(
                                inv.warrantyDaysRemaining ?? 0)
                            : l10n.invoices_warrantyExpired,
                        icon: inv.isWarrantyActive
                            ? (inv.isWarrantyExpiringSoon
                                ? Icons.warning_amber_rounded
                                : Icons.verified_user_outlined)
                            : Icons.cancel_outlined,
                        color: inv.isWarrantyActive
                            ? (inv.isWarrantyExpiringSoon
                                ? warningCol
                                : successCol)
                            : dangerCol,
                      ),
                    ],
                  ],
                ),
              ),
              if (inv.amount > 0) ...[
                const SizedBox(width: 8),
                Text(
                  formatAmountMasked(
                    inv.amount,
                    inv.currency,
                    widget.hideBalance,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ],
      ),
    );
  }
}
