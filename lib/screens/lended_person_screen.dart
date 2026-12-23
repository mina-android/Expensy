// lib/screens/lended_person_screen.dart
import 'package:material_ui/material_ui.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/app_numeric_keypad.dart';
import '../services/lended_notification_service.dart';
import 'lended_screen.dart' show LendedPersonSheet;
import '../utils/haptics.dart';

/// Detail page for a single [LendedPerson] — shows their net balance and
/// their full ledger of [LendedMoney] entries (add/edit/settle/delete),
/// the same way an account detail area shows a running balance plus its
/// own transaction history.
class LendedPersonScreen extends StatelessWidget {
  final LendedPerson person;
  const LendedPersonScreen({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    // Re-resolve in case the person was edited since this screen was pushed.
    final current = app.personById(person.id) ?? person;
    String fmt(double v) => formatAmount(v, app.settings.currency);

    final entries = app.lendedFor(current.id);
    final active = entries.where((l) => !l.isSettled).toList();
    final settled = entries.where((l) => l.isSettled).toList();
    final balance = app.personBalance(current.id);
    final color = Color(current.colorValue);

    final balColor = balance > 0
        ? kSuccessColor
        : balance < 0
            ? kDangerColor
            : cs.onSurfaceVariant;
    final balLabel = balance > 0
        ? l10n.lended_person_owesYou(current.name)
        : balance < 0
            ? l10n.lended_person_youOwe(current.name)
            : l10n.lended_person_allSettledUp;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editPerson(context, current),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (v) async {
              if (v == 'delete') {
                final ok = await showDeleteConfirm(
                  context,
                  current.name,
                  l10n.lended_person_deletePerson,
                );
                if (!ok || !context.mounted) return;
                AppHaptics.tap(context, HapticStrength.medium);
                final undo = await context
                    .read<AppProvider>()
                    .deleteLendedPersonWithUndo(current.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  showAppSnackbar(
                      context, l10n.common_itemDeleted(current.name),
                      onUndo: undo);
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    const Icon(Icons.delete_outline_rounded,
                        size: 18, color: kDangerColor),
                    const SizedBox(width: 8),
                    Text(l10n.lended_person_deletePerson),
                  ])),
            ],
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Column(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(28)),
                child: Center(
                    child: Text(
                  current.name.isNotEmpty ? current.name[0].toUpperCase() : '?',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: color),
                )),
              ),
              const SizedBox(height: 10),
              Text(fmt(balance.abs()),
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: balColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(balLabel,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: balColor)),
              ),
            ]),
          ),
        ),
        Expanded(
            child: entries.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: l10n.lended_person_noRecordsYet,
                    subMessage: l10n.lended_person_tapPlusToLog)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 110),
                    children: [
                      if (active.isNotEmpty) ...[
                        SectionHeader(title: l10n.lended_person_active),
                        ...active.map((l) => _EntryCard(l: l, fmt: fmt)),
                      ],
                      if (settled.isNotEmpty) ...[
                        SectionHeader(title: l10n.lended_person_settled_),
                        ...settled.map((l) => _EntryCard(l: l, fmt: fmt)),
                      ],
                    ],
                  )),
      ]),
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        color: color,
        alignment: CrossAxisAlignment.end,
        items: [
          ExpandableFabItem(
            label: l10n.lended_person_lent,
            icon: Icons.arrow_upward_rounded,
            color: kSuccessColor,
            onTap: () => _openEntrySheet(context, current, initialType: 'lent'),
          ),
          ExpandableFabItem(
            label: l10n.lended_person_borrowed,
            icon: Icons.arrow_downward_rounded,
            color: kDangerColor,
            onTap: () =>
                _openEntrySheet(context, current, initialType: 'borrowed'),
          ),
        ],
      ),
    );
  }

  static void _editPerson(BuildContext ctx, LendedPerson p) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => LendedPersonSheet(existing: p),
    );
  }

  static void _openEntrySheet(BuildContext ctx, LendedPerson person,
      {LendedMoney? existing, String initialType = 'lent'}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => _EntrySheet(
        person: person,
        existing: existing,
        initialType: initialType,
      ),
    );
  }
}

// ── Entry card (one lend/borrow ledger row) ─────────────────────────────────
class _EntryCard extends StatelessWidget {
  final LendedMoney l;
  final String Function(double) fmt;
  const _EntryCard({required this.l, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isLent = l.type == 'lent';
    final color = isLent ? kSuccessColor : kDangerColor;

    final now = DateTime.now();
    final isOverdue = l.dueDate != null &&
        !l.isSettled &&
        l.dueDate!.isBefore(DateTime(now.year, now.month, now.day));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(
                    isLent
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: color)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      isLent
                          ? l10n.lended_person_lent
                          : l10n.lended_person_borrowed,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(DateFormat('d MMM yyyy').format(l.date),
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.5))),
                ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                  formatAmount(
                    l.amount,
                    context.read<AppProvider>().lendedCurrency(l),
                  ),
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800, color: color)),
              if (l.dueDate != null)
                Text(
                  isOverdue
                      ? l10n.lended_person_overdue
                      : l10n.lended_person_due(
                          DateFormat('d MMM yy').format(l.dueDate!)),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isOverdue
                          ? cs.error
                          : cs.onSurface.withValues(alpha: 0.5)),
                ),
            ]),
          ]),
          if (l.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(l.notes,
                style: TextStyle(
                    fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6))),
          ],
          if (l.reminderEnabled && l.dueDate != null && !l.isSettled) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.notifications_active_outlined,
                    size: 11, color: cs.primary),
                const SizedBox(width: 4),
                Text(
                  l10n.lended_person_reminderAt(l.reminderTime),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: cs.primary),
                ),
              ]),
            ),
          ],
          // Partial repayment progress bar
          Builder(builder: (context) {
            final app = context.read<AppProvider>();
            final paid = app.lendedPaidAmount(l);
            final rem = app.lendedRemainingAmount(l);
            final cur = app.lendedCurrency(l);
            if (paid <= 0 && l.isSettled) return const SizedBox.shrink();
            if (paid <= 0) return const SizedBox.shrink();
            final prog = l.amount > 0 ? (paid / l.amount).clamp(0.0, 1.0) : 0.0;
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Paid ${formatAmount(paid, cur)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: kSuccessColor,
                        ),
                      ),
                      Text(
                        'Left ${formatAmount(rem, cur)}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: prog,
                      minHeight: 5,
                      color: kSuccessColor,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          Row(children: [
            if (l.isSettled)
              StatusBadge(
                label: l10n.lended_person_settled,
                color: kSuccessColor,
              )
            else ...[
              TextButton.icon(
                icon: const Icon(Icons.payments_outlined, size: 16),
                label: const Text('Pay Part', style: TextStyle(fontSize: 12)),
                onPressed: () => _showPartialPaymentDialog(context, l),
              ),
              TextButton.icon(
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: Text(l10n.lended_person_settle,
                    style: const TextStyle(fontSize: 12)),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      icon: const Icon(Icons.check_circle_outline_rounded,
                          color: kSuccessColor, size: 28),
                      title: Text(l10n.lended_person_settle,
                          textAlign: TextAlign.center),
                      content: const Text(
                        'Mark this record as fully settled?',
                        textAlign: TextAlign.center,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(l10n.shared_widgets_cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(l10n.lended_person_settle),
                        ),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    await context.read<AppProvider>().settleLended(l);
                    if (context.mounted) {
                      AppHaptics.tap(context, HapticStrength.medium);
                      showAppSnackbar(context, l10n.lended_person_settled);
                    }
                  }
                },
              ),
            ],
            const Spacer(),
            IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () {
                  final app = context.read<AppProvider>();
                  final person = app.personById(l.personId);
                  if (person != null) {
                    LendedPersonScreen._openEntrySheet(context, person,
                        existing: l);
                  }
                }),
            IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    size: 18, color: cs.error),
                onPressed: () async {
                  final ok = await showDeleteConfirm(
                    context,
                    formatAmount(l.amount, context.read<AppProvider>().lendedCurrency(l)),
                    'Delete this record?',
                  );
                  if (!ok || !context.mounted) return;
                  final app = context.read<AppProvider>();
                  final undo = await app.deleteLendedWithUndo(l.id);
                  if (context.mounted) {
                    showAppSnackbar(
                        context, l10n.common_recordDeleted,
                        onUndo: undo);
                  }
                }),
          ]),
        ]),
      ),
    );
  }
}

// ── Add/Edit entry sheet (scoped to one person) ──────────────────────────────
class _EntrySheet extends StatefulWidget {
  final LendedPerson person;
  final LendedMoney? existing;
  final String initialType;
  const _EntrySheet({
    required this.person,
    this.existing,
    this.initialType = 'lent',
  });
  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  final _amtCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late String _type = widget.existing?.type ?? widget.initialType;
  String? _accountId;
  DateTime? _dueDate;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);

  bool _submitted = false;
  bool _showKeypad = true;

  bool get isEdit => widget.existing != null;

  String get _reminderTimeStr =>
      '${_reminderTime.hour.toString().padLeft(2, '0')}:'
      '${_reminderTime.minute.toString().padLeft(2, '0')}';

  bool get _reminderTimeAlreadyPassedToday {
    if (_dueDate == null) return false;
    final now = DateTime.now();
    if (_dueDate!.year == now.year &&
        _dueDate!.month == now.month &&
        _dueDate!.day == now.day) {
      return now.hour > _reminderTime.hour ||
          (now.hour == _reminderTime.hour &&
              now.minute >= _reminderTime.minute);
    }
    return false;
  }

  static TimeOfDay _parseTime(String s) {
    final parts = s.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amtCtrl.text = e.amount.toStringAsFixed(2);
      _notesCtrl.text = e.notes;
      _type = e.type;
      _accountId = e.accountId;
      _dueDate = e.dueDate;
      _reminderEnabled = e.reminderEnabled;
      _reminderTime = _parseTime(e.reminderTime);
    }
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleReminder(bool enable) async {
    if (!enable) {
      setState(() => _reminderEnabled = false);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (_dueDate == null) {
      if (mounted) {
        showAppSnackbar(context, l10n.lended_person_setADueDateFirstToEn);
      }
      return;
    }
    final hasPermission = await LendedNotificationService().hasPermission();
    if (!hasPermission) {
      final granted = await LendedNotificationService().requestPermissions();
      if (!granted) {
        if (mounted) {
          showAppSnackbar(context, l10n.lended_person_notificationPermissionDenied);
        }
        return;
      }
    }
    setState(() => _reminderEnabled = true);
  }

  Future<void> _pickTime() async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      helpText: l10n.lended_person_remindMeAtPrompt,
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final amount = double.tryParse(_amtCtrl.text);
    if (amount == null || amount <= 0) return;
    final app = context.read<AppProvider>();

    final effectiveReminder = _reminderEnabled && _dueDate != null;
    final entryCurrency = _accountId != null
        ? (app.accountById(_accountId!)?.currency ?? app.settings.currency)
        : app.settings.currency;

    if (isEdit) {
      final updated = widget.existing!.copyWith(
        amount: amount,
        type: _type,
        accountId: _accountId,
        currency: entryCurrency,
        dueDate: _dueDate,
        clearDueDate: _dueDate == null,
        notes: _notesCtrl.text.trim(),
        clearAccount: _accountId == null,
        reminderEnabled: effectiveReminder,
        reminderTime: _reminderTimeStr,
      );
      await app.updateLended(updated, widget.existing!);
    } else {
      await app.addLended(LendedMoney(
        id: app.newId(),
        personId: widget.person.id,
        amount: amount,
        type: _type,
        accountId: _accountId,
        currency: entryCurrency,
        date: DateTime.now(),
        dueDate: _dueDate,
        notes: _notesCtrl.text.trim(),
        reminderEnabled: effectiveReminder,
        reminderTime: _reminderTimeStr,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final entryCurrency = _accountId != null
        ? (app.accountById(_accountId!)?.currency ?? app.settings.currency)
        : app.settings.currency;
    final sym = currencyInfo(entryCurrency).symbol;

    return SheetShell(
      title: isEdit
          ? l10n.lended_person_editRecord
          : l10n.lended_person_addRecord,
      subtitle: widget.person.name,
      children: [
          // Type toggle
          TypeToggleChips(
            selectedValue: _type,
            firstValue: 'lent',
            firstLabel: l10n.lended_person_iLent,
            firstColor: kSuccessColor,
            firstLightTint: kSuccessColor.withValues(alpha: 0.12),
            secondValue: 'borrowed',
            secondLabel: l10n.lended_person_iBorrowed,
            secondColor: kDangerColor,
            secondLightTint: kDangerColor.withValues(alpha: 0.12),
            onChanged: (v) => setState(() => _type = v),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _amtCtrl,
            readOnly: true,
            showCursor: true,
            onTap: () {
              FocusScope.of(context).unfocus();
              setState(() => _showKeypad = true);
            },
            decoration: InputDecoration(
              labelText: l10n.lended_person_amount,
              prefixText: '$sym ',
              suffixIcon: _showKeypad
                  ? IconButton(
                      icon: const Icon(Icons.keyboard_hide_outlined),
                      onPressed: () => setState(() => _showKeypad = false),
                    )
                  : null,
              errorText:
                  _submitted && (double.tryParse(_amtCtrl.text) ?? 0) <= 0
                      ? l10n.error_required
                      : null,
            ),
          ),
          if (_showKeypad && MediaQuery.of(context).viewInsets.bottom < 100) ...[
            const SizedBox(height: 8),
            AppNumericKeypad(
              compact: true,
              controller: _amtCtrl,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 14),

          Text(l10n.lended_person_accountOptional,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          AccountCardPicker(
            accounts: app.spendableAccounts,
            selectedId: _accountId,
            allowNone: true,
            onSelected: (id) => setState(() => _accountId = id),
          ),
          const SizedBox(height: 12),

          // Due date picker
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(
                _dueDate != null
                    ? l10n.lended_person_dueColon(
                        DateFormat('d MMM yyyy').format(_dueDate!))
                    : l10n.lended_person_noDueDate,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: _dueDate != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() {
                          _dueDate = null;
                          _reminderEnabled = false;
                        }))
                : null,
            onTap: () async {
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              final initial = _dueDate != null
                  ? DateTime(_dueDate!.year, _dueDate!.month, _dueDate!.day)
                  : today.add(const Duration(days: 30));
              final safeFirst = initial.isBefore(today) ? initial : today;
              final p = await showDatePicker(
                  context: context,
                  initialDate: initial,
                  firstDate: safeFirst,
                  lastDate: DateTime(2100));
              if (p != null) setState(() => _dueDate = p);
            },
          ),

          const Divider(height: 20),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              _reminderEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none_outlined,
              color: _reminderEnabled ? cs.primary : null,
            ),
            title: Text(
              l10n.lended_person_dueDateReminder,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _reminderEnabled ? cs.primary : null),
            ),
            subtitle: Text(
              _dueDate == null
                  ? l10n.lended_person_setDueFirst
                  : _reminderEnabled
                      ? l10n.lended_person_notifiedOnDue
                      : l10n.lended_person_getNotifiedWhenDue,
              style: TextStyle(
                  fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            value: _reminderEnabled,
            onChanged: _dueDate == null ? null : _toggleReminder,
          ),

          if (_reminderEnabled && _dueDate != null) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: _pickTime,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
                ),
                child: Row(children: [
                  Icon(Icons.access_time_rounded, size: 20, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(l10n.lended_person_remindMeAt,
                            style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurface.withValues(alpha: 0.55))),
                        Text(_reminderTime.format(context),
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: cs.primary)),
                      ])),
                  Icon(Icons.chevron_right_rounded, color: cs.primary),
                ]),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Text(
                _reminderTimeAlreadyPassedToday
                    ? l10n.lended_person_thatTimePassed
                    : l10n.lended_person_notificationFiresOn(
                        DateFormat('d MMM yyyy').format(_dueDate!),
                        _reminderTime.format(context)),
                style: TextStyle(
                    fontSize: 11, color: cs.onSurface.withValues(alpha: 0.4)),
              ),
            ),
          ],

          const SizedBox(height: 12),
          TextField(
              controller: _notesCtrl,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              onTap: () {
                if (_showKeypad) setState(() => _showKeypad = false);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                  labelText: l10n.lended_person_notesOptional,
                  prefixIcon: const Icon(Icons.sticky_note_2_outlined))),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              AppHaptics.tap(context, HapticStrength.light);
              _submit();
            },
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28))),
            child: Text(isEdit
                ? l10n.lended_person_saveChangesBtn
                : l10n.lended_person_addRecordBtn),
          ),
        ],
    );
  }
}

Future<void> _showPartialPaymentDialog(
  BuildContext context,
  LendedMoney entry,
) async {
  final app = context.read<AppProvider>();
  final rem = app.lendedRemainingAmount(entry);
  final cur = app.lendedCurrency(entry);
  final amtCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  String? selectedAccountId = entry.accountId;
  String? error;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final accounts = app.spendableAccounts;
        return SheetShell(
          title: 'Record Partial Payment',
          subtitle: 'Remaining: ${formatAmount(rem, cur)}',
          showHandle: true,
          children: [
            TextField(
              controller: amtCtrl,
              readOnly: true,
              showCursor: true,
              decoration: InputDecoration(
                labelText: 'Payment Amount ($cur)',
                prefixText: '${currencyInfo(cur).symbol} ',
                errorText: error,
              ),
            ),
            const SizedBox(height: 8),
            AppNumericKeypad(
              controller: amtCtrl,
              compact: true,
              onChanged: (_) => setState(() => error = null),
            ),
            const SizedBox(height: 12),
            if (accounts.isNotEmpty) ...[
              DropdownButtonFormField<String?>(
                value: accounts.any((a) => a.id == selectedAccountId)
                    ? selectedAccountId
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Account (optional)',
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('No account linked'),
                  ),
                  for (final a in accounts)
                    DropdownMenuItem<String?>(
                      value: a.id,
                      child: Text('${a.name} (${a.currency})'),
                    ),
                ],
                onChanged: (v) => setState(() => selectedAccountId = v),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  final val = ExpressionEvaluator.evaluate(amtCtrl.text.trim()) ??
                      double.tryParse(amtCtrl.text.trim()) ??
                      0.0;
                  if (val <= 0) {
                    setState(() => error = 'Enter a positive amount');
                    return;
                  }
                  if (val > rem + 0.01) {
                    setState(() => error =
                        'Cannot exceed remaining ${formatAmount(rem, cur)}');
                    return;
                  }
                  try {
                    await app.addLendedPayment(
                      entry: entry,
                      amount: val,
                      accountId: selectedAccountId,
                      note: noteCtrl.text.trim(),
                    );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      showAppSnackbar(
                        context,
                        'Recorded ${formatAmount(val, cur)} payment',
                      );
                    }
                  } on RatesUnavailableException catch (e) {
                    setState(() => error = e.message);
                  }
                },
                child: const Text('Save Payment'),
              ),
            ),
          ],
        );
      },
    ),
  );
  amtCtrl.dispose();
  noteCtrl.dispose();
}
