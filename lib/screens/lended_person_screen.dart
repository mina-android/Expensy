// lib/screens/lended_person_screen.dart
import 'package:material_ui/material_ui.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/notification_core.dart';
import '../theme/app_theme.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/app_numeric_keypad.dart';
import '../services/lended_notification_service.dart';
import 'lended_screen.dart' show LendedPersonSheet;
import '../utils/haptics.dart';

/// Detail page for a single [LendedPerson] — shows their net balance and
/// their full ledger of [LendedMoney] entries (add/edit/settle/delete/repayments).
class LendedPersonScreen extends StatelessWidget {
  final LendedPerson person;
  const LendedPersonScreen({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final hideBalance = app.settings.hideBalance;
    final successCol = successColor(brightness);
    final dangerCol = dangerColor(brightness);

    final current = app.personById(person.id) ?? person;
    String fmt(double v) =>
        formatAmountMasked(v, app.settings.currency, hideBalance);

    final entries = app.lendedFor(current.id);
    final active = entries.where((l) => !l.isSettled).toList();
    final settled = entries.where((l) => l.isSettled).toList();
    final balance = app.personBalance(current.id);
    final color = Color(current.colorValue);

    final balColor = balance > 0
        ? successCol
        : balance < 0
            ? dangerCol
            : cs.onSurfaceVariant;
    final balLabel = balance > 0
        ? l10n.lended_person_owesYou(current.name)
        : balance < 0
            ? l10n.lended_person_youOwe(current.name)
            : l10n.lended_person_allSettledUp;

    final bottomPad = 110.0 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l10n.lended_editPerson,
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
                  Icon(Icons.delete_outline_rounded,
                      size: 18, color: dangerCol),
                  const SizedBox(width: 8),
                  Text(l10n.lended_person_deletePerson),
                ]),
              ),
            ],
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: hairlineBorderColor(cs)),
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
              StatusBadge(label: balLabel, color: balColor),
            ]),
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: l10n.lended_person_noRecordsYet,
                  subMessage: l10n.lended_person_tapPlusToLog,
                )
              : ListView(
                  padding:
                      EdgeInsetsDirectional.fromSTEB(14, 14, 14, bottomPad),
                  children: [
                    if (active.isNotEmpty) ...[
                      SectionHeader(title: l10n.lended_person_active),
                      ...active.map((l) => _EntryCard(
                            l: l,
                            app: app,
                            hideBalance: hideBalance,
                          )),
                    ],
                    if (settled.isNotEmpty) ...[
                      SectionHeader(title: l10n.lended_person_settled_),
                      ...settled.map((l) => _EntryCard(
                            l: l,
                            app: app,
                            hideBalance: hideBalance,
                          )),
                    ],
                  ],
                ),
        ),
      ]),
      floatingActionButton: ExpandableFab(
        label: l10n.home_add,
        color: lendedAccentColor(brightness),
        alignment: CrossAxisAlignment.end,
        items: [
          ExpandableFabItem(
            label: l10n.lended_person_lent,
            icon: Icons.arrow_upward_rounded,
            color: successCol,
            onTap: () => _openEntrySheet(context, current, initialType: 'lent'),
          ),
          ExpandableFabItem(
            label: l10n.lended_person_borrowed,
            icon: Icons.arrow_downward_rounded,
            color: dangerCol,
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

class _EntryCard extends StatelessWidget {
  final LendedMoney l;
  final AppProvider app;
  final bool hideBalance;
  const _EntryCard({
    required this.l,
    required this.app,
    required this.hideBalance,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final successCol = successColor(brightness);
    final dangerCol = dangerColor(brightness);
    final isLent = l.type == 'lent';
    final color = isLent ? successCol : dangerCol;

    final now = DateTime.now();
    final isOverdue = l.dueDate != null &&
        !l.isSettled &&
        l.dueDate!.isBefore(DateTime(now.year, now.month, now.day));

    final payments = app.lendedPaymentsFor(l.id);
    final paid = app.lendedPaidAmount(l);
    final rem = app.lendedRemainingAmount(l);
    final cur = app.lendedCurrency(l);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: hairlineBorderColor(cs)),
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
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isLent
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: color,
              ),
            ),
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
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  Text(
                    formatAppDate(l.date),
                    style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.5)),
                  ),
                ],
              ),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                formatAmountMasked(l.amount, cur, hideBalance),
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800, color: color),
              ),
              if (l.dueDate != null)
                Text(
                  isOverdue
                      ? l10n.lended_person_overdue
                      : l10n.lended_person_due(formatAppDate(l.dueDate!)),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isOverdue
                        ? cs.error
                        : cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
            ]),
          ]),
          if (l.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l.notes,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
          if (l.reminderEnabled && l.dueDate != null && !l.isSettled) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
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
          // Partial repayment progress bar + history list
          if (paid > 0 || payments.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.lended_paidAmountLabel(
                    formatAmountMasked(paid, cur, hideBalance),
                  ),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: successCol,
                  ),
                ),
                Text(
                  l10n.lended_leftAmountLabel(
                    formatAmountMasked(rem, cur, hideBalance),
                  ),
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
                value: l.amount > 0 ? (paid / l.amount).clamp(0.0, 1.0) : 0.0,
                minHeight: 5,
                color: successCol,
              ),
            ),
          ],
          if (payments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 4, 6),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: hairlineBorderColor(cs)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.lended_repaymentsHeader(payments.length),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final p in payments)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Icon(Icons.subdirectory_arrow_right_rounded,
                              size: 14, color: successCol),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              [
                                formatAmountMasked(
                                  p.amount,
                                  p.currency.isNotEmpty ? p.currency : cur,
                                  hideBalance,
                                ),
                                formatAppDate(p.date),
                                if (p.note.trim().isNotEmpty) p.note.trim(),
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.lended_deleteRepaymentTooltip,
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                                minWidth: 36, minHeight: 36),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: cs.error,
                            ),
                            onPressed: () async {
                              final ok = await showDeleteConfirm(
                                context,
                                formatAmount(
                                  p.amount,
                                  p.currency.isNotEmpty ? p.currency : cur,
                                ),
                                l10n.lended_deleteRepaymentConfirm,
                              );
                              if (!ok || !context.mounted) return;
                              final undo =
                                  await app.deleteLendedPaymentWithUndo(p.id);
                              if (context.mounted) {
                                showAppSnackbar(
                                  context,
                                  l10n.lended_repaymentDeleted,
                                  onUndo: undo,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(children: [
            if (l.isSettled)
              StatusBadge(
                label: l10n.lended_person_settled,
                color: successCol,
              )
            else ...[
              TextButton.icon(
                icon: const Icon(Icons.payments_outlined, size: 16),
                label: Text(l10n.lended_payPart,
                    style: const TextStyle(fontSize: 12)),
                onPressed: () => _showPartialPaymentDialog(context, l),
              ),
              TextButton.icon(
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: Text(l10n.lended_person_settle,
                    style: const TextStyle(fontSize: 12)),
                onPressed: () async {
                  final ok = await FintechDialog.show(
                    context,
                    icon: Icon(Icons.check_circle_outline_rounded,
                        color: successCol, size: 28),
                    title: l10n.lended_person_settle,
                    content: l10n.lended_settleConfirm,
                    cancelText: l10n.shared_widgets_cancel,
                    confirmText: l10n.lended_person_settle,
                  );
                  if (ok == true && context.mounted) {
                    await app.settleLended(l);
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
              tooltip: l10n.lended_person_editRecord,
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: () {
                final person = app.personById(l.personId);
                if (person != null) {
                  LendedPersonScreen._openEntrySheet(context, person,
                      existing: l);
                }
              },
            ),
            IconButton(
              tooltip: l10n.shared_widgets_delete_,
              icon: Icon(Icons.delete_outline_rounded,
                  size: 18, color: cs.error),
              onPressed: () async {
                final ok = await showDeleteConfirm(
                  context,
                  formatAmount(l.amount, cur),
                  l10n.lended_deleteRecordConfirm,
                );
                if (!ok || !context.mounted) return;
                final undo = await app.deleteLendedWithUndo(l.id);
                if (context.mounted) {
                  showAppSnackbar(context, l10n.common_recordDeleted,
                      onUndo: undo);
                }
              },
            ),
          ]),
        ]),
      ),
    );
  }
}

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
  String? _amountError;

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
    final hm = NotificationCore.parseHourMinute(s, defaultHour: 9, defaultMinute: 0);
    return TimeOfDay(hour: hm.hour, minute: hm.minute);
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
          showAppSnackbar(
              context, l10n.lended_person_notificationPermissionDenied);
        }
        return;
      }
    }
    if (mounted) setState(() => _reminderEnabled = true);
  }

  String _resolveCurrency(AppProvider app) {
    if (_accountId != null) {
      return app.accountById(_accountId!)?.currency ??
          (isEdit ? widget.existing!.currency : app.settings.currency);
    }
    // Preserve original currency when editing & unlinking an account.
    if (isEdit && widget.existing!.currency.isNotEmpty) {
      return widget.existing!.currency;
    }
    return app.settings.currency;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    final amount = ExpressionEvaluator.evaluate(_amtCtrl.text.trim()) ??
        double.tryParse(_amtCtrl.text.trim());

    setState(() {
      _submitted = true;
      _amountError = null;
    });

    if (amount == null || amount <= 0) {
      setState(() => _amountError = l10n.error_required);
      return;
    }

    final paid = isEdit ? app.lendedPaidAmount(widget.existing!) : 0.0;
    final entryCurrency = _resolveCurrency(app);
    if (isEdit && paid > 0 && amount < paid - 0.009) {
      setState(() {
        _amountError =
            l10n.lended_amountBelowPaid(formatAmount(paid, entryCurrency));
      });
      return;
    }

    final autoSettled = isEdit && paid > 0 && amount <= paid + 0.009;
    final effectiveSettled = isEdit
        ? (autoSettled ? true : (amount > paid + 0.009 ? false : widget.existing!.isSettled))
        : false;
    final effectiveReminder =
        _reminderEnabled && _dueDate != null && !effectiveSettled;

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
        isSettled: effectiveSettled,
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
    final brightness = Theme.of(context).brightness;
    final entryCurrency = _resolveCurrency(app);
    final sym = currencyInfo(entryCurrency).symbol;

    return SheetShell(
      title: isEdit
          ? l10n.lended_person_editRecord
          : l10n.lended_person_addRecord,
      subtitle: widget.person.name,
      children: [
        TypeToggleChips(
          selectedValue: _type,
          firstValue: 'lent',
          firstLabel: l10n.lended_person_iLent,
          firstColor: successColor(brightness),
          firstLightTint: successColor(brightness).withValues(alpha: 0.12),
          secondValue: 'borrowed',
          secondLabel: l10n.lended_person_iBorrowed,
          secondColor: dangerColor(brightness),
          secondLightTint: dangerColor(brightness).withValues(alpha: 0.12),
          onChanged: (v) => setState(() => _type = v),
        ),
        const SizedBox(height: 12),

        AmountInputField(
          controller: _amtCtrl,
          labelText: l10n.lended_person_amount,
          prefixText: '$sym ',
          initiallyExpanded: !isEdit,
          errorText: _submitted ? _amountError : null,
          onChanged: (_) {
            if (_amountError != null) setState(() => _amountError = null);
          },
        ),
        const SizedBox(height: 14),

        Text(
          l10n.lended_person_accountOptional,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        AccountCardPicker(
          accounts: app.spendableAccounts,
          selectedId: _accountId,
          allowNone: true,
          onSelected: (id) => setState(() => _accountId = id),
        ),
        const SizedBox(height: 12),

        Builder(builder: (context) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final initial = _dueDate != null
              ? DateTime(_dueDate!.year, _dueDate!.month, _dueDate!.day)
              : today.add(const Duration(days: 30));
          final safeFirst = initial.isBefore(today) ? initial : today;
          return FintechDateField(
            label: _dueDate != null
                ? l10n.lended_person_dueColon(formatAppDate(_dueDate!))
                : l10n.lended_person_noDueDate,
            value: _dueDate,
            placeholder: l10n.lended_person_noDueDate,
            firstDate: safeFirst,
            lastDate: DateTime(2100, 12, 31),
            prefixIcon: Icons.event_outlined,
            onDateSelected: (p) {
              if (mounted) setState(() => _dueDate = p);
            },
            onClear: () => setState(() {
              _dueDate = null;
              _reminderEnabled = false;
            }),
          );
        }),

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
              color: _reminderEnabled ? cs.primary : null,
            ),
          ),
          subtitle: Text(
            _dueDate == null
                ? l10n.lended_person_setDueFirst
                : _reminderEnabled
                    ? l10n.lended_person_notifiedOnDue
                    : l10n.lended_person_getNotifiedWhenDue,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
          value: _reminderEnabled,
          onChanged: _dueDate == null ? null : _toggleReminder,
        ),

        if (_reminderEnabled && _dueDate != null) ...[
          const SizedBox(height: 4),
          FintechTimeField(
            value: _reminderTime,
            labelText: l10n.lended_person_remindMeAt,
            icon: Icons.access_time_rounded,
            onChanged: (picked) {
              if (mounted) setState(() => _reminderTime = picked);
            },
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 2),
            child: Text(
              _reminderTimeAlreadyPassedToday
                  ? l10n.lended_person_thatTimePassed
                  : l10n.lended_person_notificationFiresOn(
                      formatAppDate(_dueDate!),
                      _reminderTime.format(context),
                    ),
              style: TextStyle(
                fontSize: 11,
                color: cs.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ),
        ],

        const SizedBox(height: 12),
        TextField(
          controller: _notesCtrl,
          maxLines: 2,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: l10n.lended_person_notesOptional,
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
          child: Text(isEdit
              ? l10n.lended_person_saveChangesBtn
              : l10n.lended_person_addRecordBtn),
        ),
      ],
    );
  }
}

Future<void> _showPartialPaymentDialog(
  BuildContext outerContext,
  LendedMoney entry,
) async {
  final app = outerContext.read<AppProvider>();
  final l10n = AppLocalizations.of(outerContext)!;
  final rem = app.lendedRemainingAmount(entry);
  final cur = app.lendedCurrency(entry);
  final amtCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  String? selectedAccountId = entry.accountId;
  String? error;

  try {
    await showModalBottomSheet<void>(
      context: outerContext,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final accounts = app.spendableAccounts;
          return SheetShell(
            title: l10n.lended_recordPartialPayment,
            subtitle: l10n.lended_remainingAmountLabel(formatAmount(rem, cur)),
            showHandle: true,
            children: [
              AmountInputField(
                controller: amtCtrl,
                labelText: l10n.lended_paymentAmountLabel(cur),
                prefixText: '${currencyInfo(cur).symbol} ',
                initiallyExpanded: true,
                errorText: error,
                onChanged: (_) => setState(() => error = null),
              ),
              const SizedBox(height: 12),
              if (accounts.isNotEmpty) ...[
                AppDropdownFormField<String?>(
                  value: accounts.any((a) => a.id == selectedAccountId)
                      ? selectedAccountId
                      : null,
                  labelText: l10n.lended_accountOptional,
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.lended_noAccountLinked),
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
                decoration: InputDecoration(
                  labelText: l10n.transfer_noteOptional,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final val =
                        ExpressionEvaluator.evaluate(amtCtrl.text.trim()) ??
                            double.tryParse(amtCtrl.text.trim()) ??
                            0.0;
                    if (val <= 0) {
                      setState(() => error = l10n.lended_positiveAmountError);
                      return;
                    }
                    if (val > rem + 0.01) {
                      setState(() => error =
                          l10n.lended_exceedsRemainingError(
                            formatAmount(rem, cur),
                          ));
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
                      }
                      if (outerContext.mounted) {
                        showAppSnackbar(
                          outerContext,
                          l10n.lended_paymentRecorded(formatAmount(val, cur)),
                        );
                      }
                    } on RatesUnavailableException catch (e) {
                      if (ctx.mounted) setState(() => error = e.message);
                    }
                  },
                  child: Text(l10n.lended_savePayment),
                ),
              ),
            ],
          );
        },
      ),
    );
  } finally {
    amtCtrl.dispose();
    noteCtrl.dispose();
  }
}
