// lib/screens/assets_screen.dart
import 'package:material_ui/material_ui.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';

class AssetsScreen extends StatelessWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final accent = assetsColor(brightness);
    final hideBalance = app.settings.hideBalance;
    final total = app.totalAssetsValue;
    final bottomPad = 110.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assets_assets,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
          child: Row(children: [
            FintechSummaryChip(
              label: l10n.assets_totalAssets,
              value: formatAmountMasked(
                  total, app.settings.currency, hideBalance),
              color: accent,
            ),
            const SizedBox(width: 8),
            FintechSummaryChip(
              label: l10n.assets_items,
              value: '${app.assets.length}',
              color: cs.primary,
            ),
          ]),
        ),
        Expanded(
          child: app.assets.isEmpty
              ? EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: l10n.assets_noAssetsYet,
                  subMessage: l10n.assets_noAssetsYetSub,
                )
              : ListView.builder(
                  padding: EdgeInsetsDirectional.fromSTEB(14, 8, 14, bottomPad),
                  itemCount: app.assets.length,
                  itemBuilder: (_, i) => _AssetCard(
                    asset: app.assets[i],
                    mainCurrency: app.settings.currency,
                    hideBalance: hideBalance,
                    convertedValue:
                        app.assets[i].currency != app.settings.currency
                            ? app.convertToMain(
                                app.assets[i].value, app.assets[i].currency)
                            : null,
                  ),
                ),
        ),
      ]),
      floatingActionButton: FintechFab(
        tooltip: l10n.assets_addAsset,
        color: accent,
        onPressed: () => _openSheet(context),
      ),
    );
  }

  static void _openSheet(BuildContext ctx, {AssetItem? existing}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => _AssetSheet(existing: existing),
    );
  }
}

class _AssetCard extends StatelessWidget {
  final AssetItem asset;
  final String mainCurrency;
  final bool hideBalance;
  final double? convertedValue;

  const _AssetCard({
    required this.asset,
    required this.mainCurrency,
    required this.hideBalance,
    this.convertedValue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final assetCol = assetsColor(brightness);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: assetCol.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.inventory_2_outlined, color: assetCol, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(asset.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                if (asset.notes.isNotEmpty)
                  Text(
                    asset.notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              formatAmountMasked(asset.value, asset.currency, hideBalance),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: assetCol,
              ),
            ),
            if (convertedValue != null)
              Text(
                '≈ ${formatAmountMasked(convertedValue!, mainCurrency, hideBalance)}',
                style: TextStyle(
                  fontSize: 10,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
          ]),
          Column(children: [
            IconButton(
              tooltip: l10n.assets_editAsset,
              icon: const Icon(Icons.edit_outlined, size: 18),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              visualDensity: VisualDensity.compact,
              onPressed: () =>
                  AssetsScreen._openSheet(context, existing: asset),
            ),
            IconButton(
              tooltip: l10n.shared_widgets_delete_,
              icon:
                  Icon(Icons.delete_outline_rounded, size: 18, color: cs.error),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              visualDensity: VisualDensity.compact,
              onPressed: () async {
                final ok = await showDeleteConfirm(
                  context,
                  asset.name,
                  l10n.assets_deleteConfirm,
                );
                if (!ok || !context.mounted) return;
                AppHaptics.tap(context, HapticStrength.medium);
                final undo = await context
                    .read<AppProvider>()
                    .deleteAssetWithUndo(asset.id);
                if (context.mounted) {
                  showAppSnackbar(
                    context,
                    l10n.common_itemDeleted(asset.name),
                    onUndo: undo,
                  );
                }
              },
            ),
          ]),
        ]),
      ),
    );
  }
}

class _AssetSheet extends StatefulWidget {
  final AssetItem? existing;
  const _AssetSheet({this.existing});

  @override
  State<_AssetSheet> createState() => _AssetSheetState();
}

class _AssetSheetState extends State<_AssetSheet> {
  final _nameCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _currency = 'EGP';
  bool _submitted = false;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    _currency = app.settings.currency;
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _valueCtrl.text = e.value.toStringAsFixed(2);
      _notesCtrl.text = e.notes;
      _currency = e.currency;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double? _evaluateValue() {
    final text = _valueCtrl.text.trim();
    if (text.isEmpty) return null;
    return ExpressionEvaluator.evaluate(text) ?? double.tryParse(text);
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_nameCtrl.text.trim().isEmpty) return;
    final value = _evaluateValue();
    if (value == null || value < 0) return;
    final app = context.read<AppProvider>();

    if (isEdit) {
      await app.updateAsset(widget.existing!.copyWith(
        name: _nameCtrl.text.trim(),
        value: value,
        currency: _currency,
        notes: _notesCtrl.text.trim(),
      ));
    } else {
      await app.addAsset(AssetItem(
        id: app.newId(),
        name: _nameCtrl.text.trim(),
        value: value,
        currency: _currency,
        notes: _notesCtrl.text.trim(),
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sym = currencyInfo(_currency).symbol;
    final parsedVal = _evaluateValue();
    final valueInvalid = _submitted && (parsedVal == null || parsedVal < 0);

    return SheetShell(
      showHandle: true,
      children: [
        Text(
          isEdit ? l10n.assets_editAsset : l10n.assets_addAsset,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _nameCtrl,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.assets_productAssetName,
            prefixIcon: const Icon(Icons.inventory_2_outlined),
            errorText: _submitted && _nameCtrl.text.trim().isEmpty
                ? l10n.error_required
                : null,
          ),
          onChanged: (_) {
            if (_submitted) setState(() {});
          },
        ),
        const SizedBox(height: 12),

        FintechCurrencyField(
          currencyCode: _currency,
          labelText: l10n.accounts_currency,
          compact: true,
          showName: true,
          onChanged: (picked) => setState(() => _currency = picked),
        ),
        const SizedBox(height: 12),

        AmountInputField(
          controller: _valueCtrl,
          labelText: l10n.assets_value,
          prefixText: '$sym ',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          errorText: valueInvalid ? l10n.error_required : null,
          onChanged: (_) {
            if (_submitted) setState(() {});
          },
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _notesCtrl,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          maxLines: 2,
          decoration: InputDecoration(
            labelText: l10n.assets_notesOptional,
            prefixIcon: const Icon(Icons.sticky_note_2_outlined),
          ),
        ),
        const SizedBox(height: 24),

        FilledButton(
          onPressed: () {
            AppHaptics.tap(context, HapticStrength.light);
            _submit();
          },
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          child: Text(isEdit ? l10n.assets_saveChanges : l10n.assets_addAsset),
        ),
      ],
    );
  }
}
