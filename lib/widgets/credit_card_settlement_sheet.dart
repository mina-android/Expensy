// lib/widgets/credit_card_settlement_sheet.dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'shared_widgets.dart';
import 'app_numeric_keypad.dart';

enum _PaymentType {
  statement,
  fullBalance,
  minPayment,
  custom,
}

class CreditCardSettlementSheet extends StatefulWidget {
  final Account cardAccount;

  const CreditCardSettlementSheet({
    super.key,
    required this.cardAccount,
  });

  static Future<void> show(BuildContext context, Account cardAccount) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CreditCardSettlementSheet(cardAccount: cardAccount),
    );
  }

  @override
  State<CreditCardSettlementSheet> createState() =>
      _CreditCardSettlementSheetState();
}

class _CreditCardSettlementSheetState extends State<CreditCardSettlementSheet> {
  late String? _sourceAccountId;
  _PaymentType _selectedPaymentType = _PaymentType.statement;
  final _customAmountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final statement = app.getCreditCardStatement(widget.cardAccount);

    // Pick default funding account
    final eligible = app.accounts
        .where((a) => !['credit', 'debit', 'gold'].contains(a.type))
        .toList();

    if (widget.cardAccount.linkedAccountId != null &&
        eligible.any((a) => a.id == widget.cardAccount.linkedAccountId)) {
      _sourceAccountId = widget.cardAccount.linkedAccountId;
    } else {
      // Pick first with positive balance, or first available
      final positiveAcc = eligible.where((a) => a.balance > 0).firstOrNull;
      _sourceAccountId = positiveAcc?.id ?? eligible.firstOrNull?.id;
    }

    // Default payment type
    if (statement.statementBalance > 0) {
      _selectedPaymentType = _PaymentType.statement;
    } else if (statement.totalOutstandingDebt > 0) {
      _selectedPaymentType = _PaymentType.fullBalance;
    } else {
      _selectedPaymentType = _PaymentType.custom;
    }
  }

  @override
  void dispose() {
    _customAmountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  double _resolvePaymentAmount(CreditCardStatement statement) {
    switch (_selectedPaymentType) {
      case _PaymentType.statement:
        return statement.statementBalance > 0
            ? statement.statementBalance
            : statement.totalOutstandingDebt;
      case _PaymentType.fullBalance:
        return statement.totalOutstandingDebt;
      case _PaymentType.minPayment:
        return statement.minPaymentAmount > 0
            ? statement.minPaymentAmount
            : statement.totalOutstandingDebt;
      case _PaymentType.custom:
        final eval = ExpressionEvaluator.evaluate(_customAmountCtrl.text.trim());
        return eval ?? (double.tryParse(_customAmountCtrl.text.trim()) ?? 0.0);
    }
  }

  String? _inlineError;

  Future<void> _submitPayment(
      AppProvider app, CreditCardStatement statement) async {
    final l10n = AppLocalizations.of(context)!;
    final amount = _resolvePaymentAmount(statement);

    if (amount <= 0) {
      setState(() => _inlineError = l10n.creditCard_invalidAmount);
      return;
    }

    if (_sourceAccountId == null) {
      setState(() => _inlineError = l10n.creditCard_selectFundingAccount);
      return;
    }

    final sourceAcc = app.accountById(_sourceAccountId!);
    if (sourceAcc == null) return;

    setState(() {
      _inlineError = null;
      _isProcessing = true;
    });
    AppHaptics.tap(context, HapticStrength.medium);

    try {
      final note = _noteCtrl.text.trim().isNotEmpty
          ? _noteCtrl.text.trim()
          : l10n.creditCard_billPaymentDesc(widget.cardAccount.name);

      await app.settleCreditCard(
        cardAccount: widget.cardAccount,
        fromAccount: sourceAcc,
        amount: amount,
        note: note,
      );

      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(
          context,
          l10n.creditCard_paymentSuccess(
            formatAmount(amount, widget.cardAccount.currency),
            widget.cardAccount.name,
          ),
        );
      }
    } on RatesUnavailableException catch (e) {
      if (mounted) {
        setState(() => _inlineError = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _inlineError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final statement = app.getCreditCardStatement(widget.cardAccount);

    final eligibleSources = app.accounts
        .where((a) => !['credit', 'debit', 'gold'].contains(a.type))
        .toList();
    final selectedSourceAcc = _sourceAccountId != null
        ? app.accountById(_sourceAccountId!)
        : null;

    final payAmount = _resolvePaymentAmount(statement);
    final cardColor = Color(widget.cardAccount.colorValue);

    return SheetShell(
      showHandle: true,
      children: [
        // Header Row
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cardColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.credit_card_rounded,
                      color: cardColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.creditCard_payBillTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.cardAccount.name} · •••• ${widget.cardAccount.cardNumberLast4?.isNotEmpty == true ? widget.cardAccount.cardNumberLast4! : '0000'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Card Balance Summary Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.creditCard_fullBalance,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatAmount(statement.totalOutstandingDebt,
                            widget.cardAccount.currency),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: statement.totalOutstandingDebt > 0
                              ? cs.error
                              : cs.primary,
                        ),
                      ),
                    ],
                  ),
                  if (statement.statementBalance > 0)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.creditCard_statementBalance,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatAmount(statement.statementBalance,
                              widget.cardAccount.currency),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Select Payment Amount Option
            Text(
              l10n.creditCard_paymentAmount,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
            ),
            const SizedBox(height: 10),

            // Options List
            if (statement.statementBalance > 0)
              _buildOptionTile(
                type: _PaymentType.statement,
                title: l10n.creditCard_fullStatement,
                amount: statement.statementBalance,
                currency: widget.cardAccount.currency,
                subtitle: l10n.creditCard_closesStatementBillingCycle,
                selected: _selectedPaymentType == _PaymentType.statement,
                cs: cs,
              ),

            if (statement.totalOutstandingDebt > 0 &&
                (statement.statementBalance <= 0 ||
                    statement.totalOutstandingDebt != statement.statementBalance))
              _buildOptionTile(
                type: _PaymentType.fullBalance,
                title: l10n.creditCard_fullBalance,
                amount: statement.totalOutstandingDebt,
                currency: widget.cardAccount.currency,
                subtitle: l10n.creditCard_clearsTotalDebt,
                selected: _selectedPaymentType == _PaymentType.fullBalance,
                cs: cs,
              ),

            if (statement.minPaymentAmount > 0 &&
                statement.minPaymentAmount < statement.totalOutstandingDebt)
              _buildOptionTile(
                type: _PaymentType.minPayment,
                title: l10n.creditCard_minPayment,
                amount: statement.minPaymentAmount,
                currency: widget.cardAccount.currency,
                subtitle: l10n.creditCard_requiredMinPayment,
                selected: _selectedPaymentType == _PaymentType.minPayment,
                cs: cs,
              ),

            _buildOptionTile(
              type: _PaymentType.custom,
              title: l10n.creditCard_customAmount,
              amount: null,
              currency: widget.cardAccount.currency,
              subtitle: l10n.creditCard_specifyCustomAmount,
              selected: _selectedPaymentType == _PaymentType.custom,
              cs: cs,
            ),

            if (_selectedPaymentType == _PaymentType.custom) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _customAmountCtrl,
                readOnly: true,
                showCursor: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.add_transaction_amount,
                  prefixText:
                      '${currencyInfo(widget.cardAccount.currency).symbol} ',
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              AppNumericKeypad(
                compact: true,
                controller: _customAmountCtrl,
                onChanged: (_) => setState(() {}),
              ),
            ],

            const SizedBox(height: 20),

            // Funding Source Account
            Text(
              l10n.creditCard_payFromAccount,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
            ),
            const SizedBox(height: 10),

            if (eligibleSources.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  l10n.creditCard_noFundingAccounts,
                  style: TextStyle(color: cs.error, fontSize: 13),
                ),
              )
            else
              AppDropdown<String>(
                isExpanded: true,
                value: _sourceAccountId,
                items: eligibleSources.map((acc) {
                  return DropdownMenuItem<String>(
                    value: acc.id,
                    child: Row(
                      children: [
                        AccountTypeIcon(
                          type: acc.type,
                          size: 16,
                          color: Color(acc.colorValue),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            acc.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          formatAmount(acc.balance, acc.currency),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: acc.balance >= 0
                                ? cs.primary
                                : cs.error,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (id) {
                  if (id != null) {
                    setState(() => _sourceAccountId = id);
                  }
                },
              ),

            // Warning if payment exceeds balance (converted to source account currency)
            if (selectedSourceAcc != null && payAmount > 0) ...[
              Builder(builder: (context) {
                final neededInSource =
                    selectedSourceAcc.currency == widget.cardAccount.currency
                        ? payAmount
                        : app.convertBetween(
                            payAmount,
                            widget.cardAccount.currency,
                            selectedSourceAcc.currency,
                          );
                if (neededInSource == null) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Icon(Icons.cloud_off_rounded, size: 14, color: cs.error),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Exchange rates unavailable for ${widget.cardAccount.currency} → ${selectedSourceAcc.currency}',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final isInsufficient = neededInSource > selectedSourceAcc.balance;
                final isCross =
                    selectedSourceAcc.currency != widget.cardAccount.currency;
                if (!isInsufficient && !isCross) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isCross)
                        Text(
                          '≈ ${formatAmount(neededInSource, selectedSourceAcc.currency)} will be deducted from ${selectedSourceAcc.name}',
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (isInsufficient) ...[
                        if (isCross) const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.info_outline, size: 14, color: cs.error),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.creditCard_insufficientFunds,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
            if (_inlineError != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: kDangerColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kDangerColor.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 16, color: kDangerColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _inlineError!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: kDangerColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Action Pay Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_rounded),
                label: Text(
                  _isProcessing
                      ? l10n.creditCard_processing
                      : payAmount > 0
                          ? l10n.creditCard_payAmountBtn(
                              formatAmount(
                                  payAmount, widget.cardAccount.currency),
                            )
                          : l10n.creditCard_payBill,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _isProcessing || eligibleSources.isEmpty
                    ? null
                    : () => _submitPayment(app, statement),
              ),
            ),
      ],
    );
  }

  Widget _buildOptionTile({
    required _PaymentType type,
    required String title,
    required double? amount,
    required String currency,
    required String subtitle,
    required bool selected,
    required ColorScheme cs,
  }) {
    return GestureDetector(
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        setState(() => _selectedPaymentType = type);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? cs.primaryContainer.withValues(alpha: 0.5)
              : cs.surfaceContainerHigh.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? cs.primary : cs.outlineVariant.withValues(alpha: 0.3),
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? cs.primary : cs.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            if (amount != null)
              Text(
                formatAmount(amount, currency),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: selected ? cs.primary : cs.onSurface,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
