// lib/widgets/invoice_sheet.dart
// note: Add/Edit modal bottom sheet for the standalone Invoices Vault.
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/invoice_ocr_parser.dart';
import '../services/invoice_storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import 'app_numeric_keypad.dart';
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
  // Newly picked/scanned absolute temp paths waiting to be persisted on Save
  final List<String> _newTempPaths = [];

  bool _ocrApplied = false;
  bool _showKeypad = false;
  bool _saving = false;
  bool _submitted = false;
  String? _errorText;

  bool get isEdit => widget.existing != null;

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
      if (e.amount > 0) _amountCtrl.text = e.amount.toStringAsFixed(2);
      _tagCtrl.text = e.categoryTag;
      _notesCtrl.text = e.notes;
      _currency = e.currency;
      _purchaseDate = e.purchaseDate;
      _warrantyMonths = e.warrantyMonths;
      _warrantyEndDate = e.warrantyEndDate;
      _warrantyReminder = e.warrantyReminderEnabled;
      _mimeType = e.mimeType;
      _existingRelPaths.addAll(e.filePaths);
    } else {
      _newTempPaths.addAll(widget.initialTempPaths);
      if (widget.initialOcrText.trim().isNotEmpty) {
        final parsed = InvoiceOcrParser.parse(widget.initialOcrText);
        if (parsed.hasAnyField) {
          _ocrApplied = true;
          if (parsed.vendor != null) _vendorCtrl.text = parsed.vendor!;
          if (parsed.amount != null) {
            _amountCtrl.text = parsed.amount!.toStringAsFixed(2);
          }
          if (parsed.currency != null) _currency = parsed.currency!;
          if (parsed.purchaseDate != null) _purchaseDate = parsed.purchaseDate!;
        }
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
        _warrantyEndDate = DateTime(
          _purchaseDate.year,
          _purchaseDate.month + months,
          _purchaseDate.day,
        );
      }
    });
  }

  Future<void> _addPageFromGallery() async {
    final res = await FilePickerPlatform.instance.pickFiles(
      type: FileType.image,
    );
    if (res.isEmpty) return;
    final added = <String>[];
    for (final f in res) {
      if (f.path != null) added.add(f.path!);
    }
    if (added.isNotEmpty) {
      setState(() {
        _mimeType = 'image/jpeg';
        _newTempPaths.addAll(added);
      });
    }
  }

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _errorText = null;
    });
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Please enter a title for this invoice.');
      return;
    }

    final rawAmt = _amountCtrl.text.trim();
    final amt = rawAmt.isEmpty
        ? 0.0
        : (ExpressionEvaluator.evaluate(rawAmt) ?? double.tryParse(rawAmt) ?? 0.0);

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
      if (mounted) {
        AppHaptics.tap(context, HapticStrength.medium);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => _errorText = 'Failed to save invoice: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final storage = InvoiceStorageService();

    return SheetShell(
      title: isEdit ? 'Edit Invoice' : 'Save Invoice',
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
            child: const Row(
              children: [
                Icon(Icons.document_scanner_rounded,
                    size: 16, color: kSuccessColor),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Auto-filled from offline OCR — please review before saving.',
                    style: TextStyle(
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
                const Expanded(
                  child: Text(
                    'PDF Document Attached',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 78,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (int i = 0; i < _existingRelPaths.length; i++)
                  FutureBuilder<String>(
                    future: storage.absolutePath(_existingRelPaths[i]),
                    builder: (_, snap) => _thumbTile(
                      path: snap.data,
                      onRemove: () =>
                          setState(() => _existingRelPaths.removeAt(i)),
                    ),
                  ),
                for (int i = 0; i < _newTempPaths.length; i++)
                  _thumbTile(
                    path: _newTempPaths[i],
                    onRemove: () => setState(() => _newTempPaths.removeAt(i)),
                  ),
                GestureDetector(
                  onTap: _addPageFromGallery,
                  child: Container(
                    width: 68,
                    height: 68,
                    margin: const EdgeInsetsDirectional.only(end: 8, top: 4),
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
          onTap: () => setState(() => _showKeypad = false),
          decoration: InputDecoration(
            labelText: 'Item / Invoice Title *',
            prefixIcon: const Icon(Icons.receipt_long_rounded),
            errorText:
                _submitted && _titleCtrl.text.trim().isEmpty ? 'Required' : null,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _vendorCtrl,
          textInputAction: TextInputAction.next,
          onTap: () => setState(() => _showKeypad = false),
          decoration: const InputDecoration(
            labelText: 'Store / Vendor',
            prefixIcon: Icon(Icons.store_outlined),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _amountCtrl,
                readOnly: true,
                showCursor: true,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _showKeypad = true);
                },
                decoration: InputDecoration(
                  labelText: 'Total Price',
                  prefixText: '${currencyInfo(_currency).symbol} ',
                ),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(74, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                final picked = await showCurrencyPicker(context, current: _currency);
                if (picked != null && mounted) {
                  setState(() => _currency = picked);
                }
              },
              child: Text(_currency,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        if (_showKeypad) ...[
          const SizedBox(height: 8),
          AppNumericKeypad(
            controller: _amountCtrl,
            compact: true,
            onChanged: (_) => setState(() {}),
          ),
        ],
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_today_outlined),
          title: Text(
            'Purchase Date: ${DateFormat('d MMM yyyy').format(_purchaseDate)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          onTap: () async {
            final p = await showDatePicker(
              context: context,
              initialDate: _purchaseDate,
              firstDate: DateTime(2000),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (p != null) {
              setState(() {
                _purchaseDate = p;
                if (_warrantyMonths != null) {
                  _warrantyEndDate =
                      DateTime(p.year, p.month + _warrantyMonths!, p.day);
                }
              });
            }
          },
        ),
        const SizedBox(height: 4),
        Text(
          'WARRANTY',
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
            for (final opt in const [
              (null, 'None'),
              (6, '6 Months'),
              (12, '1 Year'),
              (24, '2 Years'),
              (36, '3 Years'),
            ])
              ChoiceChip(
                label: Text(opt.$2),
                selected: _warrantyMonths == opt.$1,
                onSelected: (_) => _setWarrantyMonths(opt.$1),
              ),
          ],
        ),
        if (_warrantyEndDate != null) ...[
          const SizedBox(height: 6),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Warranty expiry reminder',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
            subtitle: Text(
              'Ends ${DateFormat('d MMM yyyy').format(_warrantyEndDate!)} (alerts 7d before & on day)',
              style: const TextStyle(fontSize: 11.5),
            ),
            value: _warrantyReminder,
            onChanged: (v) => setState(() => _warrantyReminder = v),
          ),
        ],
        const SizedBox(height: 10),
        TextField(
          controller: _tagCtrl,
          onTap: () => setState(() => _showKeypad = false),
          decoration: const InputDecoration(
            labelText: 'Category Tag (optional)',
            hintText: 'Electronics, Appliance, Car...',
            prefixIcon: Icon(Icons.label_outline_rounded),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesCtrl,
          maxLines: 2,
          onTap: () => setState(() => _showKeypad = false),
          decoration: const InputDecoration(
            labelText: 'Notes / Serial Number',
            prefixIcon: Icon(Icons.notes_rounded),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: invoiceAccentColor(Theme.of(context).brightness),
              foregroundColor: ThemeData.estimateBrightnessForColor(
                        invoiceAccentColor(Theme.of(context).brightness),
                      ) ==
                      Brightness.dark
                  ? Colors.white
                  : Colors.black87,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    isEdit ? 'Save Changes' : 'Save Invoice',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _thumbTile({required String? path, required VoidCallback onRemove}) {
    return Stack(
      children: [
        Container(
          width: 68,
          height: 68,
          margin: const EdgeInsetsDirectional.only(end: 8, top: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
          ),
          clipBehavior: Clip.antiAlias,
          child: path != null && File(path).existsSync()
              ? Image.file(File(path), fit: BoxFit.cover)
              : const Icon(Icons.image_outlined),
        ),
        PositionedDirectional(
          top: 0,
          end: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: kDangerColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
