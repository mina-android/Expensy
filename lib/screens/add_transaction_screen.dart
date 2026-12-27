// lib/screens/add_transaction_screen.dart
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/preset_sheet.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import 'recurring_screen.dart';

class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? existing;
  final String initialType;
  final DateTime? initialDate;
  final double? initialAmount;
  final String? initialCurrency;
  final String? initialDescription;
  final String? initialAccountId;
  final String? initialCategoryId;

  const AddTransactionScreen({
    super.key,
    this.existing,
    this.initialType = 'expense',
    this.initialDate,
    this.initialAmount,
    this.initialCurrency,
    this.initialDescription,
    this.initialAccountId,
    this.initialCategoryId,
  });
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _SplitDraft {
  String id;
  String categoryId;
  final TextEditingController amountCtrl;
  final TextEditingController noteCtrl;

  _SplitDraft({
    String? id,
    required this.categoryId,
    required this.amountCtrl,
    required this.noteCtrl,
  }) : id = id ?? '';

  double get amount {
    final eval = ExpressionEvaluator.evaluate(amountCtrl.text);
    return eval ?? double.tryParse(amountCtrl.text) ?? 0.0;
  }

  void dispose() {
    amountCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amtCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _submitted = false;
  bool _dupeWarningDismissed = false;

  late String _type = widget.existing?.type ?? widget.initialType;
  String? _accountId;
  String? _fromId;
  String? _toId;
  String? _categoryId;
  DateTime _date = DateTime.now();

  /// Currency the user entered the amount in. Empty = use account's currency.
  String _currency = '';

  // ── Split Transaction State ───────────────────────────────────────────────
  bool _isSplit = false;
  List<_SplitDraft> _splits = [];
  TextEditingController? _activeAmountController;
  late final FocusNode _amtFocusNode;
  Timer? _suggestDebounce;
  String? _suggestedCategoryId;

  bool get isEdit => widget.existing != null;
  bool get _isTransferMode => !isEdit && _type == 'transfer';

  @override
  void initState() {
    super.initState();
    _amtFocusNode = FocusNode();
    final app = context.read<AppProvider>();
    final transactableAccounts = app.spendableAccounts;
    if (transactableAccounts.isNotEmpty) {
      _accountId = transactableAccounts.first.id;
      _currency = transactableAccounts.first.currency;
    }
    final transferable = app.transferableAccounts;
    if (transferable.length >= 2) {
      _fromId = transferable[0].id;
      _toId = transferable[1].id;
    } else if (transferable.length == 1) {
      _fromId = transferable[0].id;
    }
    final cats = app.userCategories.where((c) => c.type == _type).toList();
    if (cats.isNotEmpty) _categoryId = cats.first.id;

    final e = widget.existing;
    if (e != null) {
      _amtCtrl.text = e.amount.toStringAsFixed(2);
      _descCtrl.text = e.description;
      _noteCtrl.text = e.note;
      _type = e.type;
      _accountId = e.paidViaAccountId ?? e.accountId;
      _categoryId = e.categoryId;
      _date = e.date;
      // If existing has a currency use it; otherwise fall back to account currency
      final acc = app.accountById(_accountId!);
      _currency = e.currency.isNotEmpty
          ? e.currency
          : (acc?.currency ?? app.settings.currency);

      _loadExistingSplits();
    } else {
      if (widget.initialDate != null) {
        _date = widget.initialDate!;
      }
      if (widget.initialAmount != null && widget.initialAmount! > 0) {
        _amtCtrl.text = widget.initialAmount!.toStringAsFixed(2);
      }
      if (widget.initialDescription != null) {
        _descCtrl.text = widget.initialDescription!;
      }
      if (widget.initialAccountId != null &&
          transactableAccounts.any((a) => a.id == widget.initialAccountId)) {
        _accountId = widget.initialAccountId;
        final acc = app.accountById(_accountId!);
        _currency = acc?.currency ?? app.settings.currency;
      }
      if (widget.initialCurrency != null &&
          widget.initialCurrency!.isNotEmpty) {
        _currency = widget.initialCurrency!;
      }
      if (widget.initialCategoryId != null &&
          cats.any((c) => c.id == widget.initialCategoryId)) {
        _categoryId = widget.initialCategoryId;
      }
    }

    if (!_isTransferMode &&
        app.settings.smartCategorySuggestions &&
        _descCtrl.text.trim().length >= 2) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final suggested = app.suggestCategoryForDescription(
          _descCtrl.text,
          _type,
          l10n: AppLocalizations.of(context),
        );
        if (suggested != null && suggested != _suggestedCategoryId) {
          setState(() => _suggestedCategoryId = suggested);
        }
      });
    }
  }

  Future<void> _loadExistingSplits() async {
    final e = widget.existing;
    if (e == null) return;
    final splits =
        await context.read<AppProvider>().getSplitsForTransaction(e.id);
    if (splits.isNotEmpty && mounted) {
      setState(() {
        _isSplit = true;
        _splits = splits
            .map((s) => _SplitDraft(
                  id: s.id,
                  categoryId: s.categoryId,
                  amountCtrl: TextEditingController(
                      text: ExpressionEvaluator.formatResult(s.amount)),
                  noteCtrl: TextEditingController(text: s.note),
                ))
            .toList();
        if (_splits.isNotEmpty) {
          _activeAmountController = _splits.first.amountCtrl;
        }
      });
    }
  }

  @override
  void dispose() {
    _suggestDebounce?.cancel();
    _amtCtrl.dispose();
    _amtFocusNode.dispose();
    _descCtrl.dispose();
    _noteCtrl.dispose();
    for (final s in _splits) {
      s.dispose();
    }
    super.dispose();
  }

  void _onDescriptionChanged(String text, AppProvider app) {
    _suggestDebounce?.cancel();
    if (!app.settings.smartCategorySuggestions || _isTransferMode) {
      if (_suggestedCategoryId != null) {
        setState(() => _suggestedCategoryId = null);
      }
      return;
    }
    _suggestDebounce = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      final suggested = app.suggestCategoryForDescription(
        text,
        _type,
        l10n: AppLocalizations.of(context),
      );
      if (suggested != _suggestedCategoryId) {
        setState(() => _suggestedCategoryId = suggested);
      }
    });
  }

  void _handleOverflowAction(String action) {
    final e = widget.existing;
    if (e == null) return;
    final app = context.read<AppProvider>();
    if (action == 'duplicate') {
      Navigator.push(
        context,
        ExpensySlideUpRoute(
          builder: (_) => AddTransactionScreen(
            initialType: e.type,
            initialAmount: e.amount,
            initialCurrency: app.txCurrency(e),
            initialDescription: e.description,
            initialAccountId: e.paidViaAccountId ?? e.accountId,
            initialCategoryId:
                (e.isTransfer || e.isInvestment) ? null : e.categoryId,
            initialDate: DateTime.now(),
          ),
        ),
      );
    } else if (action == 'preset') {
      PresetSheet.show(context, initialType: _type);
    } else if (action == 'recurring') {
      Navigator.push(
        context,
        ExpensyRoute(builder: (_) => const RecurringScreen()),
      );
    }
  }

  void _setType(String t) {
    _suggestDebounce?.cancel();
    final app = context.read<AppProvider>();
    final cats = app.userCategories.where((c) => c.type == t).toList();
    final newSuggested = (t != 'transfer' &&
            app.settings.smartCategorySuggestions &&
            _descCtrl.text.trim().length >= 2)
        ? app.suggestCategoryForDescription(
            _descCtrl.text,
            t,
            l10n: AppLocalizations.of(context),
          )
        : null;
    setState(() {
      _type = t;
      _submitted = false;
      _suggestedCategoryId = newSuggested;
      if (t != 'transfer') {
        _categoryId = cats.isNotEmpty ? cats.first.id : null;
      }
      if (t != 'expense' && _isSplit) {
        _isSplit = false;
        _activeAmountController = _amtCtrl;
      }
      if (t == 'transfer') {
        _activeAmountController = _amtCtrl;
      }
    });
  }

  void _swapTransferAccounts() {
    if (_fromId == null || _toId == null) return;
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      final tmp = _fromId;
      _fromId = _toId;
      _toId = tmp;
    });
  }

  void _onAccountSelected(String? id) {
    if (id == null) return;
    final app = context.read<AppProvider>();
    final acc = app.accountById(id);
    setState(() {
      _accountId = id;
      // Reset currency to new account's currency
      _currency = acc?.currency ?? app.settings.currency;
    });
  }

  void _toggleSplit(bool val, List<AppCategory> cats) {
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _isSplit = val;
      if (_isSplit) {
        if (_splits.isEmpty) {
          final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
          final total = evalAmount ?? double.tryParse(_amtCtrl.text) ?? 0.0;
          final half = total > 0 ? (total / 2) : 0.0;
          final cat1 = _categoryId ?? (cats.isNotEmpty ? cats.first.id : '');
          final cat2 = cats.length > 1
              ? cats[1].id
              : (cats.isNotEmpty ? cats.first.id : '');
          _splits = [
            _SplitDraft(
              categoryId: cat1,
              amountCtrl: TextEditingController(
                  text: half > 0 ? ExpressionEvaluator.formatResult(half) : ''),
              noteCtrl: TextEditingController(),
            ),
            _SplitDraft(
              categoryId: cat2,
              amountCtrl: TextEditingController(
                  text: half > 0
                      ? ExpressionEvaluator.formatResult(total - half)
                      : ''),
              noteCtrl: TextEditingController(),
            ),
          ];
        }
        _activeAmountController = _splits.first.amountCtrl;
      } else {
        _activeAmountController = _amtCtrl;
      }
    });
  }

  void _addSplit(List<AppCategory> cats) {
    AppHaptics.tap(context, HapticStrength.light);
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? double.tryParse(_amtCtrl.text) ?? 0.0;
    final allocated = _splits.fold(0.0, (s, item) => s + item.amount);
    final remaining = total - allocated;

    final usedCatIds = _splits.map((s) => s.categoryId).toSet();
    final unusedCat = cats.where((c) => !usedCatIds.contains(c.id)).firstOrNull;
    final catId = unusedCat?.id ?? (cats.isNotEmpty ? cats.first.id : '');

    final newSplit = _SplitDraft(
      categoryId: catId,
      amountCtrl: TextEditingController(
        text: remaining > 0 ? ExpressionEvaluator.formatResult(remaining) : '',
      ),
      noteCtrl: TextEditingController(),
    );

    setState(() {
      _splits.add(newSplit);
      _activeAmountController = newSplit.amountCtrl;
    });
  }

  void _removeSplit(int index) {
    if (_splits.length <= 2) return;
    AppHaptics.tap(context, HapticStrength.light);
    final removed = _splits.removeAt(index);
    if (_activeAmountController == removed.amountCtrl) {
      _activeAmountController = _splits.first.amountCtrl;
    }
    removed.dispose();
    setState(() {});
  }

  void _fillRemaining() {
    AppHaptics.tap(context, HapticStrength.light);
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? double.tryParse(_amtCtrl.text) ?? 0.0;
    final allocated = _splits.fold(0.0, (s, item) => s + item.amount);
    final remaining = total - allocated;
    if (remaining <= 0) return;

    setState(() {
      final target = _splits.firstWhere(
        (s) => s.amountCtrl == _activeAmountController,
        orElse: () => _splits.last,
      );
      final newAmt = target.amount + remaining;
      target.amountCtrl.text = ExpressionEvaluator.formatResult(newAmt);
    });
  }

  Future<void> _pickCategoryForSplit(int index, List<AppCategory> cats) async {
    AppHaptics.tap(context, HapticStrength.light);
    String? tempSelected = _splits[index].categoryId;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return StatefulBuilder(
          builder: (ctx, setSheetState) => SheetShell(
            showHandle: true,
            title: l10n.add_transaction_category,
            children: [
              CategoryChipPicker(
                categories: cats,
                selectedId: tempSelected,
                onSelected: (id) {
                  setSheetState(() => tempSelected = id);
                  final hasChildren = cats.any((c) => c.parentId == id);
                  if (!hasChildren ||
                      cats.any((c) => c.id == id && c.isSubcategory)) {
                    Navigator.pop(ctx, id);
                  }
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: tempSelected == null
                      ? null
                      : () => Navigator.pop(ctx, tempSelected),
                  child: Text(l10n.categories_saveChanges),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _splits[index].categoryId = picked);
    }
  }

  Future<bool?> _showDuplicateWarningDialog(List<AppTransaction> dupes) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => FintechDialog(
        icon: const Icon(Icons.warning_amber_rounded,
            color: kWarningColor, size: 24),
        title: l10n.add_transaction_possibleDuplicate,
        body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.add_transaction_similarExists(dupes.length)),
              const SizedBox(height: 8),
              ...dupes.take(3).map((d) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      l10n.add_transaction_duplicateItem(
                        formatAmount(
                            d.amount, context.read<AppProvider>().txCurrency(d)),
                        formatAppDate(d.date),
                        d.description.isNotEmpty ? ' — ${d.description}' : '',
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                  )),
            ]),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.add_transaction_goBack),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.add_transaction_saveAnyway),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final amount = evalAmount ?? double.tryParse(_amtCtrl.text);
    final l10n = AppLocalizations.of(context)!;
    if (amount == null || amount <= 0) {
      showAppSnackbar(context, l10n.error_required);
      return;
    }
    final app = context.read<AppProvider>();

    if (_isTransferMode) {
      if (_fromId == null || _toId == null || _fromId == _toId) {
        showAppSnackbar(context, l10n.add_transaction_selectAccountOrCard);
        return;
      }
      final from = app.accountById(_fromId!);
      final to = app.accountById(_toId!);
      final fromCur = from?.currency ?? app.settings.currency;
      final toCur = to?.currency ?? app.settings.currency;
      final isCrossCurrency = from != null && to != null && fromCur != toCur;

      double? convertedToAmount;
      if (isCrossCurrency) {
        if (app.exchangeRates.isEmpty) {
          showAppSnackbar(context, l10n.transfer_exchangeRatesNotLoaded);
          return;
        }
        convertedToAmount = app.convertBetween(amount, fromCur, toCur);
        if (convertedToAmount == null) {
          showAppSnackbar(context, l10n.transfer_exchangeRatesNotLoaded);
          return;
        }
      }

      try {
        await app.addTransfer(
          fromId: _fromId!,
          toId: _toId!,
          fromAmount: amount,
          toAmount: convertedToAmount,
          title: _descCtrl.text.trim(),
          note: _noteCtrl.text.trim(),
          date: _date,
        );
        if (mounted) Navigator.pop(context);
      } on RatesUnavailableException catch (e) {
        if (mounted) showAppSnackbar(context, e.message);
      }
      return;
    }

    if (_accountId == null) {
      showAppSnackbar(context, l10n.add_transaction_selectAccountOrCard);
      return;
    }

    if (_isSplit) {
      if (_splits.length < 2) {
        showAppSnackbar(context, l10n.split_atLeastTwoCategories);
        return;
      }
      for (final s in _splits) {
        if (s.categoryId.isEmpty || s.amount <= 0) {
          showAppSnackbar(context, l10n.split_categoryAndAmountRequired);
          return;
        }
      }
      final allocated = _splits.fold(0.0, (sum, s) => sum + s.amount);
      if ((amount - allocated).abs() > 0.01) {
        showAppSnackbar(context, l10n.split_transactions_mismatchError);
        return;
      }
      _categoryId = _splits.first.categoryId;
    } else {
      if (_categoryId == null) {
        showAppSnackbar(context, l10n.error_required);
        return;
      }
    }

    // Determine effective currency: if same as account, store empty string
    final acc = app.accountById(_accountId!);
    final accCurrency = acc?.currency ?? app.settings.currency;
    final storeCurrency = _currency == accCurrency ? '' : _currency;

    final isTransferTx = isEdit && widget.existing!.isTransfer;
    final isInvestmentTx = isEdit && widget.existing!.isInvestment;
    final targetTx = AppTransaction(
      id: isEdit ? widget.existing!.id : app.newId(),
      type: _type,
      amount: amount,
      description: _descCtrl.text.trim(),
      accountId: _accountId!,
      paidViaAccountId: null,
      categoryId: isTransferTx
          ? 'sys_transfer'
          : (isInvestmentTx ? 'sys_investment' : _categoryId!),
      date: _date,
      note: _noteCtrl.text.trim(),
      currency: storeCurrency,
      transferGroupId: isEdit ? widget.existing!.transferGroupId : null,
      certificateId: isEdit ? widget.existing!.certificateId : null,
    );

    final dupes =
        app.findPossibleDuplicates(targetTx, excludeId: widget.existing?.id);
    if (dupes.isNotEmpty && !_dupeWarningDismissed) {
      final proceed = await _showDuplicateWarningDialog(dupes);
      if (proceed != true || !mounted) return;
      _dupeWarningDismissed = true;
    }

    final List<TransactionSplit>? splitPayload;
    if (_isSplit) {
      splitPayload = _splits
          .map((s) => TransactionSplit(
                id: s.id.isNotEmpty ? s.id : app.newId(),
                transactionId: targetTx.id,
                categoryId: s.categoryId,
                amount: s.amount,
                note: s.noteCtrl.text.trim(),
              ))
          .toList();
    } else if (isEdit) {
      splitPayload = const <TransactionSplit>[];
    } else {
      splitPayload = null;
    }

    try {
      if (isEdit) {
        await app.updateTransaction(
          targetTx,
          widget.existing!,
          splits: splitPayload,
        );
      } else {
        await app.addTransaction(targetTx, splits: splitPayload);
      }
      if (mounted) Navigator.pop(context);
    } on RatesUnavailableException catch (e) {
      if (mounted) showAppSnackbar(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final cats = app.userCategories.where((c) => c.type == _type).toList();
    final transferable = app.transferableAccounts;
    final fromAcc = app.accountById(_fromId ?? '');
    final toAcc = app.accountById(_toId ?? '');
    final fromCurrency = fromAcc?.currency ?? app.settings.currency;
    final toCurrency = toAcc?.currency ?? app.settings.currency;
    final isTransferCrossCurrency =
        fromAcc != null && toAcc != null && fromCurrency != toCurrency;

    // Show converted amount preview when transaction currency != account currency
    final acc = app.accountById(_accountId ?? '');
    final accCurrency = acc?.currency ?? app.settings.currency;
    final displayCurrency = _isTransferMode
        ? fromCurrency
        : (_currency.isNotEmpty ? _currency : accCurrency);
    final sym = currencyInfo(displayCurrency).symbol;

    final showConversion = !_isTransferMode &&
        _currency.isNotEmpty &&
        _currency != accCurrency &&
        app.exchangeRates.isNotEmpty;
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final inputAmount = evalAmount ?? double.tryParse(_amtCtrl.text);
    final convertedPreview = showConversion && inputAmount != null
        ? app.convertBetween(inputAmount, _currency, accCurrency)
        : null;
    final transferConverted = (_isTransferMode &&
            isTransferCrossCurrency &&
            inputAmount != null &&
            app.exchangeRates.isNotEmpty)
        ? app.convertBetween(inputAmount, fromCurrency, toCurrency)
        : null;

    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 100;
    final brightness = Theme.of(context).brightness;
    final okColor = successColor(brightness);
    final errColor = dangerColor(brightness);

    return Scaffold(
      appBar: AppBar(
        title: Text(
            isEdit
                ? l10n.add_transaction_editTransaction
                : l10n.add_transaction_addTransaction,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (isEdit)
            PopupMenuButton<String>(
              onSelected: _handleOverflowAction,
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'duplicate',
                  child: Row(
                    children: [
                      const Icon(Icons.copy_rounded, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.add_transaction_duplicateAction),
                    ],
                  ),
                ),
                if (!(widget.existing?.isInvestment ?? false))
                  PopupMenuItem(
                    value: 'preset',
                    child: Row(
                      children: [
                        const Icon(Icons.bolt_rounded, size: 18),
                        const SizedBox(width: 10),
                        Text(l10n.add_transaction_saveAsPreset),
                      ],
                    ),
                  ),
                if (!(widget.existing?.isInvestment ?? false))
                  PopupMenuItem(
                    value: 'recurring',
                    child: Row(
                      children: [
                        const Icon(Icons.repeat_rounded, size: 18),
                        const SizedBox(width: 10),
                        Text(l10n.add_transaction_makeRecurring),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // ── Type toggle ───────────────────────────────────────────────
              TypeToggleChips(
                selectedValue: _type,
                firstValue: 'expense',
                firstLabel: l10n.add_transaction_expense,
                firstLightTint: errColor.withValues(alpha: 0.1),
                secondValue: 'income',
                secondLabel: l10n.add_transaction_income,
                secondLightTint: okColor.withValues(alpha: 0.1),
                thirdValue: isEdit ? null : 'transfer',
                thirdLabel: isEdit ? null : l10n.transfer_transfer,
                thirdColor: cs.primary,
                verticalPadding: 12,
                onChanged: _setType,
              ),
              const SizedBox(height: 16),

              // ── Amount + currency row ─────────────────────────────────────
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _amtCtrl,
                    focusNode: _amtFocusNode,
                    keyboardType: TextInputType.none,
                    readOnly: true,
                    showCursor: true,
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      AppHaptics.tap(context, HapticStrength.light);
                      setState(() => _activeAmountController = _amtCtrl);
                      _amtFocusNode.requestFocus();
                    },
                    decoration: InputDecoration(
                      labelText: l10n.add_transaction_amount,
                      prefixText: '$sym ',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: (_activeAmountController == _amtCtrl ||
                                  _activeAmountController == null)
                              ? cs.primary
                              : cs.outline.withValues(alpha: 0.4),
                          width: (_activeAmountController == _amtCtrl ||
                                  _activeAmountController == null)
                              ? 2
                              : 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: cs.primary, width: 2),
                      ),
                      errorText: _submitted &&
                              ((evalAmount ?? double.tryParse(_amtCtrl.text) ?? 0) <= 0)
                          ? l10n.error_required
                          : null,
                      helperText: (_amtCtrl.text.contains('+') ||
                                  _amtCtrl.text.contains('-') ||
                                  _amtCtrl.text.contains('×') ||
                                  _amtCtrl.text.contains('÷')) &&
                              evalAmount != null
                          ? '= ${formatAmount(evalAmount, displayCurrency)}'
                          : ' ',
                    ),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FintechCurrencyField(
                    currencyCode: displayCurrency,
                    compact: true,
                    enabled: !_isTransferMode,
                    onChanged: (picked) {
                      if (mounted) setState(() => _currency = picked);
                    },
                  ),
                ),
              ]),

              // Conversion preview banner
              if (convertedPreview != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(children: [
                    Icon(Icons.swap_horiz_rounded, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.add_transaction_conversionPreview(
                            formatAmount(convertedPreview, accCurrency),
                            acc?.name ?? l10n.add_transaction_accountFallback),
                        style: TextStyle(
                            fontSize: 12,
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ]),
                ),
              ] else if (_isTransferMode && isTransferCrossCurrency) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: transferConverted != null
                      ? Row(children: [
                          Icon(Icons.currency_exchange_rounded,
                              size: 16, color: cs.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${formatAmount(inputAmount!, fromCurrency)} '
                              '→ ${formatAmount(transferConverted, toCurrency)}',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onPrimaryContainer,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ])
                      : Text(
                          app.exchangeRates.isEmpty
                              ? l10n.transfer_exchangeRatesNotLoaded
                              : l10n.transfer_enterAnAmountToSeeTh,
                          style: TextStyle(
                            fontSize: 12,
                            color: app.exchangeRates.isEmpty
                                ? cs.error
                                : cs.onPrimaryContainer.withValues(alpha: 0.75),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
              const SizedBox(height: 12),

              // ── Description ───────────────────────────────────────────────
              TextField(
                controller: _descCtrl,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (v) => _onDescriptionChanged(v, app),
                decoration: InputDecoration(
                    labelText: l10n.add_transaction_descriptionOptional,
                    prefixIcon: const Icon(Icons.notes_outlined)),
              ),
              if (!_isTransferMode && app.settings.smartCategorySuggestions)
                Builder(builder: (context) {
                  final suggestedId = _suggestedCategoryId;
                  if (suggestedId == null || suggestedId == _categoryId) {
                    return const SizedBox.shrink();
                  }
                  final suggestedCat = app.categoryById(suggestedId);
                  if (suggestedCat == null || suggestedCat.type != _type) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ActionChip(
                        avatar: Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: Color(suggestedCat.colorValue),
                        ),
                        label: Text(
                          l10n.add_transaction_useSuggestedCategory(
                            app.categoryDisplayName(suggestedId, l10n: l10n),
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () {
                          AppHaptics.tap(context, HapticStrength.selection);
                          setState(() => _categoryId = suggestedId);
                        },
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 16),

              // ── Account(s) ────────────────────────────────────────────────
              if (_isTransferMode) ...[
                Text(l10n.transfer_from,
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(letterSpacing: 1)),
                const SizedBox(height: 8),
                AccountCardPicker(
                  accounts: transferable,
                  selectedId: _fromId,
                  onSelected: (id) => setState(() {
                    _fromId = id;
                    if (_toId == id) _toId = null;
                  }),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Text(l10n.transfer_to,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(letterSpacing: 1)),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.swap_vert_rounded,
                        size: 20, color: cs.primary),
                    onPressed: (_fromId != null && _toId != null)
                        ? _swapTransferAccounts
                        : null,
                    tooltip: l10n.transfer_transfer,
                  ),
                ]),
                const SizedBox(height: 4),
                AccountCardPicker(
                  accounts: transferable,
                  selectedId: _toId,
                  disabledId: _fromId,
                  onSelected: (id) => setState(() => _toId = id),
                ),
                if (fromAcc != null && toAcc != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(children: [
                      Expanded(
                          child: _TransferBalanceCol(
                              name: fromAcc.name,
                              balance: formatAmountMasked(
                                  fromAcc.balance,
                                  fromAcc.currency,
                                  app.settings.hideBalance),
                              label: l10n.transfer_fromAcc(fromAcc.currency))),
                      Icon(Icons.arrow_forward_rounded, color: cs.primary),
                      Expanded(
                          child: _TransferBalanceCol(
                              name: toAcc.name,
                              balance: formatAmountMasked(
                                  toAcc.balance,
                                  toAcc.currency,
                                  app.settings.hideBalance),
                              label: l10n.transfer_toAcc(toAcc.currency),
                              align: CrossAxisAlignment.end)),
                    ]),
                  ),
                ],
                const SizedBox(height: 16),
              ] else ...[
                Text(l10n.add_transaction_account,
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(letterSpacing: 1)),
                const SizedBox(height: 8),
                AccountCardPicker(
                  accounts: app.spendableAccounts,
                  selectedId: _accountId,
                  onSelected: _onAccountSelected,
                ),
                const SizedBox(height: 16),
              ],

              // ── Category ──────────────────────────────────────────────────
              Row(
                children: [
                  Text(l10n.add_transaction_category,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(letterSpacing: 1)),
                  const Spacer(),
                  if (_type == 'expense' &&
                      !_isTransferMode &&
                      !(isEdit &&
                          (widget.existing!.isTransfer ||
                              widget.existing!.isInvestment)))
                    FilterPill(
                      selected: _isSplit,
                      icon: Icons.call_split_rounded,
                      label: l10n.split_transactions_title,
                      color: cs.primary,
                      height: 32,
                      onTap: () => _toggleSplit(!_isSplit, cats),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_isTransferMode || (isEdit && widget.existing!.isTransfer))
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      CategoryDot(category: app.transferCategory, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.transfer_categoryLocked,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Icon(Icons.lock_outline_rounded,
                          size: 16,
                          color: cs.onSurface.withValues(alpha: 0.5)),
                    ],
                  ),
                )
              else if (!_isSplit)
                CategoryChipPicker(
                  categories: cats,
                  selectedId: _categoryId,
                  onSelected: (id) => setState(() => _categoryId = id),
                )
              else
                _buildSplitEditor(context, app, cats, sym),
              const SizedBox(height: 16),

              // ── Date ──────────────────────────────────────────────────────
              FintechDateField(
                label: l10n.export_headerDate,
                value: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                onDateSelected: (p) {
                  if (mounted) setState(() => _date = p);
                },
              ),
              const SizedBox(height: 12),

              // ── Note ──────────────────────────────────────────────────────
              TextField(
                controller: _noteCtrl,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    labelText: l10n.add_transaction_noteOptional,
                    prefixIcon: const Icon(Icons.sticky_note_2_outlined)),
              ),
              const SizedBox(height: 12),
            ]),
          )),
          if (!isKeyboardOpen)
            SafeArea(
              top: false,
              bottom: false,
              child: AppNumericKeypad(
                controller: _activeAmountController ?? _amtCtrl,
                onChanged: (_) => setState(() => _submitted = false),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  _submit();
                },
                icon: Icon(_isTransferMode
                    ? Icons.swap_horiz_rounded
                    : (isEdit ? Icons.save_outlined : Icons.add)),
                label: Text(_isTransferMode
                    ? l10n.transfer_transfer
                    : (isEdit
                        ? l10n.add_transaction_saveChanges
                        : l10n.add_transaction_addTransaction)),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitEditor(
    BuildContext context,
    AppProvider app,
    List<AppCategory> cats,
    String sym,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? double.tryParse(_amtCtrl.text) ?? 0.0;
    final allocated = _splits.fold(0.0, (sum, s) => sum + s.amount);
    final remaining = total - allocated;
    final isBalanced = remaining.abs() < 0.005;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Validation Header Banner ─────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isBalanced
                ? kSuccessColor.withValues(alpha: 0.12)
                : (remaining < 0
                    ? cs.errorContainer.withValues(alpha: 0.5)
                    : kWarningColor.withValues(alpha: 0.12)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isBalanced
                  ? kSuccessColor.withValues(alpha: 0.4)
                  : (remaining < 0
                      ? cs.error.withValues(alpha: 0.4)
                      : kWarningColor.withValues(alpha: 0.4)),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${l10n.split_transactions_allocated}: $sym${allocated.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isBalanced
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        size: 15,
                        color: isBalanced
                            ? successColor(Theme.of(context).brightness)
                            : (remaining < 0
                                ? cs.error
                                : warningColor(Theme.of(context).brightness)),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isBalanced
                            ? l10n.add_transaction_balanced
                            : '${l10n.split_transactions_remaining}: $sym${remaining.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isBalanced
                              ? successColor(Theme.of(context).brightness)
                              : (remaining < 0
                                  ? cs.error
                                  : warningColor(Theme.of(context).brightness)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (!isBalanced && remaining > 0) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _fillRemaining,
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_fix_high, size: 13, color: cs.primary),
                          const SizedBox(width: 4),
                          Text(
                            l10n.split_transactions_fillRemaining,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Split Rows ────────────────────────────────────────────────────────
        ...List.generate(_splits.length, (i) {
          final split = _splits[i];
          final cat = app.categoryById(split.categoryId);
          final isActive = _activeAmountController == split.amountCtrl;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isActive
                    ? cs.primary
                    : cs.outline.withValues(alpha: 0.2),
                width: isActive ? 2 : 1,
              ),
            ),
            color: isActive
                ? cs.primaryContainer.withValues(alpha: 0.15)
                : cs.surface,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Category picker button
                      Expanded(
                        flex: 3,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _pickCategoryForSplit(i, cats),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                CategoryDot(category: cat, size: 22),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    app.categoryDisplayName(
                                      split.categoryId,
                                      fallback: cat?.name ?? l10n.recurring_category,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Amount display / input box
                      Expanded(
                        flex: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            _amtFocusNode.unfocus();
                            setState(
                                () => _activeAmountController = split.amountCtrl);
                          },
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? cs.primaryContainer.withValues(alpha: 0.3)
                                  : cs.surfaceContainerHighest
                                      .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isActive
                                    ? cs.primary
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            alignment: AlignmentDirectional.centerStart,
                            child: Row(
                              children: [
                                Text(
                                  '$sym ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface.withValues(alpha: 0.6),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    split.amountCtrl.text.isEmpty
                                        ? '0.00'
                                        : split.amountCtrl.text,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: split.amountCtrl.text.isEmpty
                                          ? cs.onSurface.withValues(alpha: 0.4)
                                          : cs.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Delete split button
                      IconButton(
                        icon: Icon(
                          Icons.remove_circle_outline,
                          size: 20,
                          color: _splits.length > 2
                              ? cs.error
                              : cs.outline.withValues(alpha: 0.3),
                        ),
                        onPressed:
                            _splits.length > 2 ? () => _removeSplit(i) : null,
                        tooltip: l10n.split_transactions_removeSplit,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Optional note field
                  TextField(
                    controller: split.noteCtrl,
                    decoration: InputDecoration(
                      hintText: l10n.add_transaction_noteOptional,
                      hintStyle: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.4)),
                      prefixIcon:
                          const Icon(Icons.sticky_note_2_outlined, size: 16),
                      isDense: true,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        }),

        // ── Add Split Button ──────────────────────────────────────────────────
        OutlinedButton.icon(
          onPressed: () => _addSplit(cats),
          icon: const Icon(Icons.add, size: 16),
          label: Text(l10n.split_transactions_addSplit),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(40),
          ),
        ),
      ],
    );
  }
}

class _TransferBalanceCol extends StatelessWidget {
  final String name, balance, label;
  final CrossAxisAlignment align;
  const _TransferBalanceCol({
    required this.name,
    required this.balance,
    required this.label,
    this.align = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: align, children: [
      Text(label,
          style: TextStyle(
              fontSize: 10,
              color: cs.onPrimaryContainer.withValues(alpha: 0.6))),
      Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
      Text(balance,
          style: TextStyle(
              fontSize: 12, color: cs.primary, fontWeight: FontWeight.w600)),
    ]);
  }
}
