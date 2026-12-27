// lib/screens/lended_screen.dart
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import 'lended_person_screen.dart';
import '../utils/haptics.dart';

/// Color palette for [LendedPerson] avatars — same palette used
/// to auto-assign colors during legacy backfill migration, kept
/// here too so newly-created people can pick from the same set.
const List<int> kLendedPersonColors = [
  0xFF6750A4,
  kAssetsColorValue,
  kSuccessColorValue,
  kDangerColorValue,
  kWarningColorValue,
  0xFF00838F,
  0xFF6A1B9A,
  0xFF37474F,
  0xFFAD1457,
  0xFF827717,
  0xFF283593,
  0xFF00695C,
  0xFFEF6C00,
  0xFF4527A0,
];

class LendedScreen extends StatelessWidget {
  const LendedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final hideBalance = app.settings.hideBalance;
    final successCol = successColor(brightness);
    final dangerCol = dangerColor(brightness);
    String fmt(double v) =>
        formatAmountMasked(v, app.settings.currency, hideBalance);

    double theyOwe = 0, iOwe = 0;
    for (final p in app.lendedPeople) {
      final bal = app.personBalance(p.id);
      if (bal > 0) {
        theyOwe += bal;
      } else {
        iOwe += -bal;
      }
    }

    final people = [...app.lendedPeople];
    people.sort((a, b) {
      final overdueA = app.personHasOverdue(a.id);
      final overdueB = app.personHasOverdue(b.id);
      if (overdueA != overdueB) return overdueA ? -1 : 1;
      final balA = app.personBalance(a.id).abs();
      final balB = app.personBalance(b.id).abs();
      if (balA != balB) return balB.compareTo(balA);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    final bottomPad = 110.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.lended_lentMoney,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(children: [
        if (app.lendedPeople.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
            child: Row(children: [
              FintechSummaryChip(
                label: l10n.lended_theyOweMe,
                value: fmt(theyOwe),
                color: successCol,
              ),
              const SizedBox(width: 8),
              FintechSummaryChip(
                label: l10n.lended_iOweThem,
                value: fmt(iOwe),
                color: dangerCol,
              ),
              const SizedBox(width: 8),
              FintechSummaryChip(
                label: l10n.lended_net,
                value: fmt(theyOwe - iOwe),
                color: (theyOwe - iOwe) >= 0 ? cs.primary : dangerCol,
              ),
            ]),
          ),
        Expanded(
          child: people.isEmpty
              ? EmptyState(
                  icon: Icons.handshake_outlined,
                  message: l10n.lended_noOneYet,
                  subMessage: l10n.lended_noOneYetSub,
                )
              : ListView.builder(
                  padding: EdgeInsetsDirectional.fromSTEB(14, 8, 14, bottomPad),
                  itemCount: people.length,
                  itemBuilder: (_, i) {
                    final person = people[i];
                    final entries = app.lendedFor(person.id);
                    return _PersonCard(
                      person: person,
                      balance: app.personBalance(person.id),
                      activeCount: entries.where((l) => !l.isSettled).length,
                      overdue: app.personHasOverdue(person.id),
                      fmt: fmt,
                    );
                  },
                ),
        ),
      ]),
      floatingActionButton: FintechFab(
        tooltip: l10n.lended_addPerson,
        icon: Icons.person_add_alt_1_rounded,
        color: lendedAccentColor(brightness),
        onPressed: () => _openPersonSheet(context),
      ),
    );
  }

  static void _openPersonSheet(BuildContext ctx, {LendedPerson? existing}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => LendedPersonSheet(existing: existing),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final LendedPerson person;
  final double balance;
  final int activeCount;
  final bool overdue;
  final String Function(double) fmt;
  const _PersonCard({
    required this.person,
    required this.balance,
    required this.activeCount,
    required this.overdue,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final color = Color(person.colorValue);

    final balColor = balance > 0
        ? successColor(brightness)
        : balance < 0
            ? dangerColor(brightness)
            : cs.onSurface.withValues(alpha: 0.5);
    final balLabel = balance > 0
        ? l10n.lended_owesYou
        : balance < 0
            ? l10n.lended_youOwe
            : l10n.lended_settledUp;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(context,
              ExpensyRoute(builder: (_) => LendedPersonScreen(person: person))),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(23)),
                child: Center(
                    child: Text(
                  person.name.isNotEmpty ? person.name[0].toUpperCase() : '?',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18, color: color),
                )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                        child: Text(
                          person.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                      if (overdue) ...[
                        const SizedBox(width: 6),
                        StatusBadge(
                          label: l10n.lended_overdue,
                          color: cs.error,
                        ),
                      ],
                    ]),
                    const SizedBox(height: 2),
                    Text(
                      activeCount == 0
                          ? l10n.lended_noActiveRecords
                          : l10n.lended_activeRecords(activeCount),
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
                  fmt(balance.abs()),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: balColor),
                ),
                Text(
                  balLabel,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: balColor),
                ),
              ]),
              const SizedBox(width: 4),
              Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: cs.onSurface.withValues(alpha: 0.4)),
            ]),
          ),
        ),
      ),
    );
  }
}

class LendedPersonSheet extends StatefulWidget {
  final LendedPerson? existing;
  const LendedPersonSheet({super.key, this.existing});
  @override
  State<LendedPersonSheet> createState() => _LendedPersonSheetState();
}

class _LendedPersonSheetState extends State<LendedPersonSheet> {
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  int _color = kLendedPersonColors.first;
  bool _submitted = false;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _notesCtrl.text = e.notes;
      _color = e.colorValue;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final app = context.read<AppProvider>();

    if (isEdit) {
      await app.updateLendedPerson(widget.existing!.copyWith(
        name: name,
        colorValue: _color,
        notes: _notesCtrl.text.trim(),
      ));
    } else {
      await app.addLendedPerson(LendedPerson(
        id: app.newId(),
        name: name,
        colorValue: _color,
        notes: _notesCtrl.text.trim(),
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return SheetShell(
      showHandle: true,
      title: isEdit ? l10n.lended_editPerson : l10n.lended_addPerson,
      children: [
        TextField(
          controller: _nameCtrl,
          textInputAction: TextInputAction.next,
          autofocus: !isEdit,
          decoration: InputDecoration(
            labelText: l10n.lended_name,
            prefixIcon: const Icon(Icons.person_outline_rounded),
            errorText: _submitted && _nameCtrl.text.trim().isEmpty
                ? l10n.error_required
                : null,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.lended_color,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: kLendedPersonColors.map((col) {
            final sel = _color == col;
            final color = Color(col);
            return GestureDetector(
              onTap: () => setState(() => _color = col),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border:
                      sel ? Border.all(color: cs.onSurface, width: 2.5) : null,
                ),
                child: sel
                    ? Icon(Icons.check, color: onColorFor(color), size: 18)
                    : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _notesCtrl,
          maxLines: 2,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: l10n.lended_notesOptional,
            prefixIcon: const Icon(Icons.sticky_note_2_outlined),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            AppHaptics.tap(context, HapticStrength.light);
            _submit();
          },
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          child: Text(isEdit ? l10n.lended_saveChanges : l10n.lended_addPerson),
        ),
      ],
    );
  }
}
