import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../utils/notification_permissions.dart';
import 'fintech_components.dart';

class CertificateSheet extends StatefulWidget {
  final Certificate? existing;
  const CertificateSheet({super.key, this.existing});

  @override
  State<CertificateSheet> createState() => _CertificateSheetState();
}

class _CertificateSheetState extends State<CertificateSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late double _amount;
  late String _currency;
  late DateTime _startDate;
  late DateTime _endDate;
  late double _interestRate;
  late String _collectionType;
  late int _collectionDay;
  double? _customPayoutAmount;
  String? _accountId;
  late bool _reminderEnabled;
  late String _reminderTime;
  late bool _reminderEarlyEnabled;
  late String _notes;

  static final DateTime _maxDate = DateTime(2100, 12, 31);

  static DateTime _clampEndDate(DateTime candidate, DateTime start) {
    if (candidate.isAfter(_maxDate)) return _maxDate;
    if (candidate.isBefore(start)) return start;
    return candidate;
  }

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final ex = widget.existing;
    final bankAccounts = app.accounts.where((a) => a.type == 'bank').toList();

    _name = ex?.name ?? '';
    _amount = ex?.amount ?? 0.0;
    _accountId = ex?.accountId ??
        (bankAccounts.isNotEmpty ? bankAccounts.first.id : null);
    final selectedBank = _accountId != null
        ? bankAccounts.where((a) => a.id == _accountId).firstOrNull
        : null;
    _currency = ex?.currency ?? selectedBank?.currency ?? app.settings.currency;
    final now = DateTime.now();
    _startDate = ex?.startDate ?? (now.isAfter(_maxDate) ? _maxDate : now);
    _endDate = _clampEndDate(
      ex?.endDate ?? _startDate.add(const Duration(days: 365)),
      _startDate,
    );
    _interestRate = ex?.interestRate ?? 15.0;
    _collectionType = ex?.collectionType ?? 'monthly';
    _collectionDay = ex?.collectionDay ?? _startDate.day;
    _customPayoutAmount = ex?.customPayoutAmount;
    _reminderEnabled = ex?.reminderEnabled ?? false;
    _reminderTime = ex?.reminderTime ?? '09:00';
    _reminderEarlyEnabled = ex?.reminderEarlyEnabled ?? false;
    _notes = ex?.notes ?? '';
  }

  double get _calculatedPeriodicYield {
    if (_customPayoutAmount != null && _customPayoutAmount! > 0) {
      return _customPayoutAmount!;
    }
    final annualReturn = _amount * (_interestRate / 100.0);
    switch (_collectionType) {
      case 'daily':
        return annualReturn / 365.0;
      case 'yearly':
        return annualReturn;
      case 'monthly':
      default:
        return annualReturn / 12.0;
    }
  }

  double get _calculatedTotalExpectedReturn {
    final days = _endDate.difference(_startDate).inDays;
    final years = days / 365.0;
    return _amount * (_interestRate / 100.0) * (years > 0 ? years : 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final bankAccounts = app.accounts.where((a) => a.type == 'bank').toList();

    return Form(
      key: _formKey,
      child: SheetShell(
        showHandle: true,
        title: widget.existing == null
            ? l10n.certificates_addCertificate
            : l10n.certificates_editCertificate,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Name
              TextFormField(
                initialValue: _name,
                decoration: InputDecoration(
                  labelText: l10n.certificates_name,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? l10n.error_required
                    : null,
                onSaved: (val) => _name = val!.trim(),
              ),
              const SizedBox(height: 14),

              // Principal Amount & Currency
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      initialValue:
                          _amount > 0 ? _amount.toStringAsFixed(2) : '',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l10n.certificates_amount,
                        prefixText: '${currencyInfo(_currency).symbol} ',
                      ),
                      validator: (val) {
                        final parsed = double.tryParse(val ?? '');
                        if (parsed == null || parsed <= 0) {
                          return l10n.error_required;
                        }
                        return null;
                      },
                      onChanged: (val) {
                        setState(() {
                          _amount = double.tryParse(val) ?? 0.0;
                        });
                      },
                      onSaved: (val) => _amount = double.parse(val!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FintechCurrencyField(
                      currencyCode: _currency,
                      onChanged: (picked) => setState(() => _currency = picked),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Interest Rate & Custom Payout
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _interestRate.toString(),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l10n.certificates_interestRate,
                        suffixText: '%',
                      ),
                      validator: (val) {
                        final parsed = double.tryParse(val ?? '');
                        if (parsed == null || parsed < 0) {
                          return l10n.error_required;
                        }
                        return null;
                      },
                      onChanged: (val) {
                        setState(() {
                          _interestRate = double.tryParse(val) ?? 0.0;
                        });
                      },
                      onSaved: (val) => _interestRate = double.parse(val!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue:
                          _customPayoutAmount?.toStringAsFixed(2) ?? '',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l10n.certificates_payoutOverride,
                        prefixText: '${currencyInfo(_currency).symbol} ',
                      ),
                      validator: (val) {
                        final trimmed = (val ?? '').trim();
                        if (trimmed.isEmpty) return null;
                        final parsed = double.tryParse(trimmed);
                        if (parsed == null || parsed < 0) {
                          return l10n.common_invalid;
                        }
                        return null;
                      },
                      onChanged: (val) {
                        final trimmed = val.trim();
                        setState(() {
                          _customPayoutAmount = trimmed.isEmpty
                              ? null
                              : double.tryParse(trimmed);
                        });
                      },
                      onSaved: (val) {
                        final trimmed = (val ?? '').trim();
                        _customPayoutAmount = trimmed.isEmpty
                            ? null
                            : double.tryParse(trimmed);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Collection Frequency & Day
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: AppDropdownFormField<String>(
                      value: _collectionType,
                      labelText: l10n.certificates_collectionType,
                      items: [
                        DropdownMenuItem(
                            value: 'monthly', child: Text(l10n.recurring_monthly)),
                        DropdownMenuItem(
                            value: 'daily', child: Text(l10n.freq_daily)),
                        DropdownMenuItem(
                            value: 'yearly', child: Text(l10n.freq_yearly)),
                      ],
                      onChanged: (v) =>
                          setState(() => _collectionType = v ?? 'monthly'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      initialValue: _collectionDay.toString(),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.certificates_dayRange,
                      ),
                      validator: (val) {
                        final parsed = int.tryParse(val ?? '');
                        if (parsed == null || parsed < 1 || parsed > 31) {
                          return l10n.common_invalid;
                        }
                        return null;
                      },
                      onSaved: (val) => _collectionDay = int.parse(val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Linked Bank Account
              Text(
                l10n.certificates_linkedBankAccount,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(letterSpacing: 1),
              ),
              const SizedBox(height: 8),
              if (bankAccounts.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.errorContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.certificates_noBankAccounts,
                    style: TextStyle(color: cs.onErrorContainer, fontSize: 12),
                  ),
                ),
              ] else ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: bankAccounts.map((a) {
                      final sel = _accountId == a.id;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _accountId = a.id;
                          _currency = a.currency;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          margin: const EdgeInsetsDirectional.only(end: 10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? cs.primary : cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.account_balance_outlined,
                                  size: 16,
                                  color: sel ? cs.onPrimary : cs.onSurface),
                              const SizedBox(width: 6),
                              Text(
                                a.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: sel ? cs.onPrimary : cs.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Date pickers (Start Date & End Date)
              Row(
                children: [
                  Expanded(
                    child: FintechDateField(
                      label: l10n.certificates_startDate,
                      value: _startDate,
                      prefixIcon: Icons.calendar_today_rounded,
                      onDateSelected: (picked) {
                        setState(() {
                          _startDate = picked;
                          if (_endDate.isBefore(_startDate)) {
                            _endDate = _clampEndDate(
                              _startDate.add(const Duration(days: 365)),
                              _startDate,
                            );
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FintechDateField(
                      label: l10n.certificates_endDate,
                      value: _endDate,
                      firstDate: _startDate,
                      lastDate: _maxDate,
                      prefixIcon: Icons.event_available_rounded,
                      onDateSelected: (picked) {
                        setState(() => _endDate = _clampEndDate(picked, _startDate));
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Yield Summary Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kCertificateColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: kCertificateColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.certificates_periodicYield,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          formatAmount(_calculatedPeriodicYield, _currency),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: kCertificateColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.certificates_expectedTotal,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          formatAmount(
                              _calculatedTotalExpectedReturn, _currency),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Reminder Switch
              FintechReminderToggle(
                value: _reminderEnabled,
                title: l10n.certificates_paymentReminder,
                activeColor: kCertificateColor,
                onChanged: (v) async {
                  if (v) {
                    final granted =
                        await NotificationPermissions.ensure(context);
                    if (!granted || !mounted) return;
                  }
                  if (!mounted) return;
                  setState(() => _reminderEnabled = v);
                },
                expandedContent: Column(
                  children: [
                    // Reminder Time Picker Row
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final parts = _reminderTime.split(':');
                        final initialTime = TimeOfDay(
                          hour: int.tryParse(parts.first) ?? 9,
                          minute: parts.length > 1
                              ? (int.tryParse(parts[1]) ?? 0)
                              : 0,
                        );
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: initialTime,
                        );
                        if (picked != null && mounted) {
                          final formatted =
                              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                          setState(() => _reminderTime = formatted);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 20,
                                    color: kCertificateColor),
                                const SizedBox(width: 10),
                                Text(
                                  l10n.certificates_reminderTime,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: kCertificateColor
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _reminderTime,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: kCertificateColor,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 16),
                    // 2 Days Before Switch
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(
                        l10n.certificates_reminder2DaysBefore,
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      value: _reminderEarlyEnabled,
                      activeTrackColor: kCertificateColor,
                      onChanged: (v) =>
                          setState(() => _reminderEarlyEnabled = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Notes
              TextFormField(
                initialValue: _notes,
                decoration: InputDecoration(
                  labelText: l10n.lended_person_notesOptional,
                  prefixIcon: const Icon(Icons.notes_rounded),
                ),
                maxLines: 2,
                onSaved: (val) => _notes = val?.trim() ?? '',
              ),
              const SizedBox(height: 20),

              // Save Button
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  _formKey.currentState!.save();

                  if (_accountId == null || _accountId!.isEmpty) {
                    showAppSnackbar(
                        context, l10n.certificates_selectLinkedBank);
                    return;
                  }

                  if (widget.existing == null) {
                    final cert = Certificate(
                      id: app.newId(),
                      name: _name,
                      amount: _amount,
                      currency: _currency,
                      startDate: _startDate,
                      endDate: _endDate,
                      interestRate: _interestRate,
                      collectionType: _collectionType,
                      collectionDay: _collectionDay,
                      customPayoutAmount: _customPayoutAmount,
                      accountId: _accountId!,
                      reminderEnabled: _reminderEnabled,
                      reminderTime: _reminderTime,
                      reminderEarlyEnabled: _reminderEarlyEnabled,
                      notes: _notes,
                      createdAt: DateTime.now(),
                    );
                    await app.addCertificate(cert);
                  } else {
                    final updated = widget.existing!.copyWith(
                      name: _name,
                      amount: _amount,
                      currency: _currency,
                      startDate: _startDate,
                      endDate: _endDate,
                      interestRate: _interestRate,
                      collectionType: _collectionType,
                      collectionDay: _collectionDay,
                      customPayoutAmount: _customPayoutAmount,
                      clearCustomPayout: _customPayoutAmount == null,
                      accountId: _accountId!,
                      reminderEnabled: _reminderEnabled,
                      reminderTime: _reminderTime,
                      reminderEarlyEnabled: _reminderEarlyEnabled,
                      notes: _notes,
                    );
                    await app.updateCertificate(updated);
                  }

                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                  widget.existing == null
                      ? l10n.certificates_addCertificate
                      : l10n.accounts_saveChanges,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
