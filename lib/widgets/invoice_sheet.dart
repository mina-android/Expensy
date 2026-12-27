// lib/widgets/invoice_sheet.dart
// note: Add/Edit modal bottom sheet for the standalone Invoices Vault.
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/invoice_ocr_parser.dart';
import '../services/invoice_storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import 'app_numeric_keypad.dart' show ExpressionEvaluator;
import 'fintech_components.dart';
import 'shared_widgets.dart';

class InvoiceSheet extends StatefulWidget {
  final Invoice? existing;
  final List<String> initialTempPaths;
  final String initialMimeType;
  final String initialOcrText;

  const InvoiceSheet({
    super.key,
    this.existing,
    this.initialTempPaths = const [],
    this.initialMimeType = 'image/jpeg',
    this.initialOcrText = '',
  });

  static Future<void> show(
    BuildContext context, {
    Invoice? existing,
    List<String> initialTempPaths = const [],
    String initialMimeType = 'image/jpeg',
    String initialOcrText = '',
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => InvoiceSheet(
        existing: existing,
        initialTempPaths: initialTempPaths,
        initialMimeType: initialMimeType,
        initialOcrText: initialOcrText,
      ),
    );
  }

  @override
  State<InvoiceSheet> createState() => _InvoiceSheetState();
}

class _InvoiceSheetState extends State<InvoiceSheet> {
  final _titleCtrl = TextEditingController();
  final _vendorCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late String _currency;
  DateTime _purchaseDate = DateTime.now();
  int? _warrantyMonths;
  DateTime? _warrantyEndDate;
  bool _warrantyReminder = false;
  late String _mimeType;

  // Existing relative paths saved under appDocs/invoices/
  final List<String> _existingRelPaths = [];
  // Existing paths removed by the user — deleted from disk only on Save
  final List<String> _removedExistingRelPaths = [];
  // Newly picked/scanned absolute temp paths waiting to be persisted on Save
  final List<String> _newTempPaths = [];

  bool _ocrApplied = false;
  bool _saving = false;
  bool _submitted = false;
  String? _errorText;

  static const int _maxPages = 5;

  bool get isEdit => widget.existing != null;
  int get _totalPages => _existingRelPaths.length + _newTempPaths.length;

  void _applyParsedOcr(ParsedInvoiceOcr parsed, {bool onlyIfEmpty = false}) {
    if (!parsed.hasAnyField) return;
    _ocrApplied = true;
    if (parsed.currency != null && (!onlyIfEmpty || _amountCtrl.text.trim().isEmpty)) {
      _currency = parsed.currency!;
    }
    if (parsed.vendor != null && (!onlyIfEmpty || _vendorCtrl.text.trim().isEmpty)) {
      _vendorCtrl.text = parsed.vendor!;
    }
    if (parsed.amount != null && (!onlyIfEmpty || _amountCtrl.text.trim().isEmpty)) {
      _amountCtrl.text =
          parsed.amount!.toStringAsFixed(currencyDecimals(_currency));
    }
    if (parsed.purchaseDate != null && !onlyIfEmpty) {
      _purchaseDate = _clampPurchaseDate(parsed.purchaseDate!);
    }
    if (_titleCtrl.text.trim().isEmpty) {
      final v = (parsed.vendor ?? _vendorCtrl.text).trim();
      if (v.isNotEmpty) {
        final dateForTitle = parsed.purchaseDate != null
            ? _clampPurchaseDate(parsed.purchaseDate!)
            : _purchaseDate;
        _titleCtrl.text = '$v · ${formatAppDate(dateForTitle)}';
      }
    }
  }

  static DateTime get _minPurchaseDate => DateTime(2000);
  static DateTime get _maxPurchaseDate =>
      DateTime.now().add(const Duration(days: 365));

  static DateTime _clampPurchaseDate(DateTime date) {
    final min = _minPurchaseDate;
    final max = _maxPurchaseDate;
    if (date.isBefore(min)) return min;
    if (date.isAfter(max)) return max;
    return date;
  }

  static DateTime _addMonthsClamped(DateTime date, int months) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    final year = totalMonths ~/ 12;
    final month = (totalMonths % 12) + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime(year, month, day);
  }

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    _currency = app.settings.currency;
    _mimeType = widget.initialMimeType;

    final e = widget.existing;
    if (e != null) {
      _titleCtrl.text = e.title;
      _vendorCtrl.text = e.vendor;
      _currency = e.currency;
      if (e.amount > 0) {
        _amountCtrl.text = e.amount.toStringAsFixed(currencyDecimals(_currency));
      }
      _tagCtrl.text = e.categoryTag;
      _notesCtrl.text = e.notes;
      _purchaseDate = e.purchaseDate;
      _warrantyMonths = e.warrantyMonths;
      _warrantyEndDate = e.warrantyEndDate;
      _warrantyReminder = e.warrantyReminderEnabled;
      _mimeType = e.mimeType;
      _existingRelPaths.addAll(e.filePaths);
    } else {
      _newTempPaths.addAll(widget.initialTempPaths.take(_maxPages));
      if (widget.initialOcrText.trim().isNotEmpty) {
        final parsed = InvoiceOcrParser.parse(
          widget.initialOcrText,
          preferMonthFirst: app.settings.dateFormat == 'MM/dd/yyyy',
        );
        _applyParsedOcr(parsed);
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _vendorCtrl.dispose();
    _amountCtrl.dispose();
    _tagCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _setWarrantyMonths(int? months) {
    setState(() {
      _warrantyMonths = months;
      if (months == null) {
        _warrantyEndDate = null;
        _warrantyReminder = false;
      } else {
        _warrantyEndDate = _addMonthsClamped(_purchaseDate, months);
      }
    });
  }

  Future<void> _addPageFromGallery() async {
    final remaining = _maxPages - _totalPages;
    if (remaining <= 0) return;

    final app = context.read<AppProvider>();
    final langHint =
        Localizations.maybeLocaleOf(context)?.languageCode ?? app.settings.languageCode;
    final preferMonthFirst = app.settings.dateFormat == 'MM/dd/yyyy';

    final res = await FilePickerPlatform.instance.pickFiles(
      type: FileType.image,
    );
    if (!mounted || res.isEmpty) return;
    final added = <String>[];
    for (final f in res) {
      if (added.length >= remaining) break;
      if (f.path != null) added.add(f.path!);
    }
    if (added.isEmpty || !mounted) return;

    setState(() {
      _mimeType = 'image/jpeg';
      _newTempPaths.addAll(added);
    });

    final storage = InvoiceStorageService();
    final combined = (added.length == 1
            ? await storage.runOcr(added.first, langHint: langHint)
            : await storage.runOcrMulti(added, langHint: langHint))
        .trim();
    if (!mounted) return;
    if (combined.isNotEmpty) {
      final parsed = InvoiceOcrParser.parse(
        combined,
        preferMonthFirst: preferMonthFirst,
      );
      if (parsed.hasAnyField) {
        setState(() {
          _applyParsedOcr(parsed, onlyIfEmpty: true);
        });
      }
    }
  }

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _errorText = null;
    });
    final title = _titleCtrl.text.trim();
    final l10n = AppLocalizations.of(context)!;
    if (title.isEmpty) {
      setState(() => _errorText = l10n.invoices_titleRequiredError);
      return;
    }

    final rawAmt = _amountCtrl.text.trim();
    final double amt;
    if (rawAmt.isEmpty) {
      amt = 0.0;
    } else {
      final parsed =
          ExpressionEvaluator.evaluate(rawAmt) ?? double.tryParse(rawAmt);
      if (parsed == null || parsed < 0 || parsed.isNaN || parsed.isInfinite) {
        setState(() => _errorText = l10n.invoices_priceInvalidError);
        return;
      }
      amt = parsed;
    }

    setState(() => _saving = true);
    try {
      final app = context.read<AppProvider>();
      final storage = InvoiceStorageService();
      final invId = widget.existing?.id ?? app.newId();
      final finalPaths = List<String>.from(_existingRelPaths);

      for (int i = 0; i < _newTempPaths.length; i++) {
        final rel = await storage.persistFile(
          invoiceId: invId,
          sourcePath: _newTempPaths[i],
          index: finalPaths.length + i,
          isPdf: _mimeType == 'application/pdf',
        );
        finalPaths.add(rel);
      }

      final inv = Invoice(
        id: invId,
        title: title,
        vendor: _vendorCtrl.text.trim(),
        amount: amt,
        currency: _currency,
        purchaseDate: _purchaseDate,
        warrantyMonths: _warrantyMonths,
        warrantyEndDate: _warrantyEndDate,
        warrantyReminderEnabled: _warrantyEndDate != null && _warrantyReminder,
        categoryTag: _tagCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        filePaths: finalPaths,
        mimeType: _mimeType,
        createdAt: widget.existing?.createdAt ?? DateTime.now(),
      );

      if (isEdit) {
        await app.updateInvoice(inv);
      } else {
        await app.addInvoice(inv);
      }
      // Delete removed scan files only after the updated record is persisted
      for (final rel in _removedExistingRelPaths) {
        await storage.deleteSingleFile(rel);
      }
      _removedExistingRelPaths.clear();
      if (mounted) {
        AppHaptics.tap(context, HapticStrength.medium);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = l10n.invoices_saveFailed('$e'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final storage = InvoiceStorageService();

    return SheetShell(
      title: isEdit ? l10n.invoices_editInvoice : l10n.invoices_saveInvoice,
      showHandle: true,
      maxHeightFactor: 0.9,
      children: [
        if (_ocrApplied) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: kSuccessColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kSuccessColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.document_scanner_rounded,
                    size: 16, color: kSuccessColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.invoices_ocrAutoFilled,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: kSuccessColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_errorText != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: kDangerColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kDangerColor.withValues(alpha: 0.35)),
            ),
            child: Text(
              _errorText!,
              style: const TextStyle(
                fontSize: 12,
                color: kDangerColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],

        // Scanned / attached pages strip
        if (_mimeType == 'application/pdf')
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.picture_as_pdf_rounded, color: cs.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.invoices_pdfDocumentAttached,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 88,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (int i = 0; i < _existingRelPaths.length; i++)
                  FutureBuilder<String>(
                    future: storage.absolutePath(_existingRelPaths[i]),
                    builder: (_, snap) => _thumbTile(
                      path: snap.data,
                      onRemove: () => setState(() {
                        final removed = _existingRelPaths.removeAt(i);
                        _removedExistingRelPaths.add(removed);
                      }),
                    ),
                  ),
                for (int i = 0; i < _newTempPaths.length; i++)
                  _thumbTile(
                    path: _newTempPaths[i],
                    onRemove: () => setState(() => _newTempPaths.removeAt(i)),
                  ),
                if (_totalPages < _maxPages)
                  GestureDetector(
                    onTap: _addPageFromGallery,
                    child: Container(
                      width: 68,
                      height: 68,
                      margin: const EdgeInsetsDirectional.only(end: 8, top: 10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: hairlineBorderColor(cs)),
                      ),
                      child: Icon(Icons.add_a_photo_outlined,
                          color: cs.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),

        const SizedBox(height: 12),
        TextField(
          controller: _titleCtrl,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.invoices_itemTitleLabel,
            prefixIcon: const Icon(Icons.receipt_long_rounded),
            errorText: _submitted && _titleCtrl.text.trim().isEmpty
                ? l10n.common_required
                : null,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _vendorCtrl,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.invoices_vendor,
            prefixIcon: const Icon(Icons.store_outlined),
          ),
        ),
        const SizedBox(height: 12),
        AmountInputField(
          controller: _amountCtrl,
          labelText: l10n.invoices_totalPriceLabel,
          prefixText: '${currencyInfo(_currency).symbol} ',
          compact: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: FintechCurrencyField(
                currencyCode: _currency,
                labelText: l10n.accounts_currency,
                compact: true,
                onChanged: (picked) => setState(() => _currency = picked),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: FintechDateField(
                label: l10n.invoices_purchaseDate,
                value: _purchaseDate,
                firstDate: _minPurchaseDate,
                lastDate: _maxPurchaseDate,
                onDateSelected: (p) {
                  setState(() {
                    _purchaseDate = p;
                    if (_warrantyMonths != null) {
                      _warrantyEndDate = _addMonthsClamped(p, _warrantyMonths!);
                    }
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.invoices_warrantyHeader,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(letterSpacing: 0.9, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final opt in [
              (null, l10n.common_none),
              (6, l10n.invoices_warranty6Months),
              (12, l10n.invoices_warranty1Year),
              (24, l10n.invoices_warranty2Years),
              (36, l10n.invoices_warranty3Years),
            ])
              ChoiceChip(
                label: Text(opt.$2),
                selected: _warrantyMonths == opt.$1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (_) => _setWarrantyMonths(opt.$1),
              ),
          ],
        ),
        if (_warrantyEndDate != null) ...[
          const SizedBox(height: 6),
          FintechReminderToggle(
            value: _warrantyReminder,
            onChanged: (v) => setState(() => _warrantyReminder = v),
            title: l10n.invoices_warrantyReminderTitle,
            subtitle: l10n.invoices_warrantyReminderSub(
              formatAppDate(_warrantyEndDate!),
            ),
            activeColor: invoiceAccentColor(Theme.of(context).brightness),
          ),
        ],
        const SizedBox(height: 10),
        TextField(
          controller: _tagCtrl,
          decoration: InputDecoration(
            labelText: l10n.invoices_categoryTagLabel,
            hintText: l10n.invoices_categoryTagHint,
            prefixIcon: const Icon(Icons.label_outline_rounded),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesCtrl,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: l10n.invoices_notesSerialLabel,
            prefixIcon: const Icon(Icons.notes_rounded),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: invoiceAccentColor(Theme.of(context).brightness),
              foregroundColor: onColorFor(
                invoiceAccentColor(Theme.of(context).brightness),
              ),
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _saving ? null : _submit,
            child: _saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: onColorFor(
                        invoiceAccentColor(Theme.of(context).brightness),
                      ),
                    ),
                  )
                : Text(
                    isEdit
                        ? l10n.lended_person_saveChanges
                        : l10n.invoices_saveInvoice,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _thumbTile({required String? path, required VoidCallback onRemove}) {
    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: 0,
            top: 10,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
              ),
              clipBehavior: Clip.antiAlias,
              child: path == null
                  ? const Icon(Icons.image_outlined)
                  : FutureBuilder<bool>(
                      future: File(path).exists(),
                      builder: (_, snap) {
                        if (snap.data != true) {
                          return const Icon(Icons.image_outlined);
                        }
                        return Image.file(
                          File(path),
                          fit: BoxFit.cover,
                          cacheWidth: 162,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.broken_image_outlined),
                        );
                      },
                    ),
            ),
          ),
          PositionedDirectional(
            top: -4,
            end: 0,
            child: Semantics(
              button: true,
              label: AppLocalizations.of(context)!.invoices_removePage,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(top: 6, end: 4),
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: kDangerColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            size: 13, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
