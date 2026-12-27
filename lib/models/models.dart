// lib/models/models.dart
import '../l10n/app_localizations.dart';

bool _readBoolFlag(dynamic value) =>
    value == 1 || value == true || value == '1' || value == 'true';

int? _readIntOrNull(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

DateTime _readDate(dynamic value, [DateTime? fallback]) {
  if (value is DateTime) return value;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  return fallback ?? DateTime.now();
}

DateTime? _readDateOrNull(dynamic value) {
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

class Account {
  final String id;
  String name;
  String type; // bank|cash|savings|credit|wallet|gold
  double balance;
  String currency;
  int colorValue;
  bool excludeFromTotal;
  bool excludeFromBankTotal;
  bool dontLinkToCard;
  DateTime createdAt;
  // Gold-specific fields (null for non-gold accounts)
  final int? goldKarat; // 24, 22, 21, 18, 14, 10, 9
  final double? goldGrams;
  // Credit card specific fields
  final String? cardHolderName;
  final String? cardNumberLast4;
  final String? cardExpiry;
  final int? statementDay;
  final int? dueDay;
  final double? creditLimit;
  final double? minPaymentAmount;
  final double? minPaymentPercent;
  final bool creditReminderEnabled;
  final String creditReminderTime;
  final bool creditEarlyReminderEnabled;
  final String? linkedAccountId;
  int orderIndex;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.currency = 'EGP',
    required this.colorValue,
    this.excludeFromTotal = false,
    this.excludeFromBankTotal = false,
    this.dontLinkToCard = false,
    DateTime? createdAt,
    this.goldKarat,
    this.goldGrams,
    this.cardHolderName,
    this.cardNumberLast4,
    this.cardExpiry,
    this.statementDay,
    this.dueDay,
    this.creditLimit,
    this.minPaymentAmount,
    this.minPaymentPercent,
    this.creditReminderEnabled = false,
    this.creditReminderTime = '09:00',
    this.creditEarlyReminderEnabled = false,
    this.linkedAccountId,
    this.orderIndex = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  /// True when this account tracks a physical gold holding.
  bool get isGold => type == 'gold';
  bool get isDebit => type == 'debit';
  bool get isCredit => type == 'credit';
  bool get isPrepaid => type == 'prepaid';
  bool get isCard => isDebit || isCredit || isPrepaid;

  /// Available credit for a credit card with a configured [creditLimit] (> 0).
  /// Falls back to [balance] if no credit limit is set.
  double get availableCredit {
    final limit = creditLimit ?? 0.0;
    if (limit <= 0) return balance;
    final debt = balance < 0 ? -balance : 0.0;
    return (limit - debt).clamp(0.0, double.infinity);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'balance': balance,
        'currency': currency,
        'color_value': colorValue,
        'exclude_from_total': excludeFromTotal ? 1 : 0,
        'exclude_from_bank_total': excludeFromBankTotal ? 1 : 0,
        'dont_link_to_card': dontLinkToCard ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'gold_karat': goldKarat,
        'gold_grams': goldGrams,
        'card_holder_name': cardHolderName,
        'card_number_last4': cardNumberLast4,
        'card_expiry': cardExpiry,
        'statement_day': statementDay,
        'due_day': dueDay,
        'credit_limit': creditLimit,
        'min_payment_amount': minPaymentAmount,
        'min_payment_percent': minPaymentPercent,
        'credit_reminder_enabled': creditReminderEnabled ? 1 : 0,
        'credit_reminder_time': creditReminderTime,
        'credit_early_reminder_enabled': creditEarlyReminderEnabled ? 1 : 0,
        'linked_account_id': linkedAccountId,
        'order_index': orderIndex,
      };

  static Account fromMap(Map<String, dynamic> m) => Account(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? 'Unknown',
        type: (m['type'] as String?) ?? 'cash',
        balance: (m['balance'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        colorValue: _readIntOrNull(m['color_value']) ?? 0xFF6750A4,
        excludeFromTotal: _readBoolFlag(m['exclude_from_total']),
        excludeFromBankTotal: _readBoolFlag(m['exclude_from_bank_total']),
        dontLinkToCard: _readBoolFlag(m['dont_link_to_card']),
        createdAt: _readDate(m['created_at']),
        goldKarat: _readIntOrNull(m['gold_karat']),
        goldGrams: (m['gold_grams'] as num?)?.toDouble(),
        cardHolderName: m['card_holder_name'] as String?,
        cardNumberLast4: m['card_number_last4'] as String?,
        cardExpiry: m['card_expiry'] as String?,
        statementDay: _readIntOrNull(m['statement_day']),
        dueDay: _readIntOrNull(m['due_day']),
        creditLimit: (m['credit_limit'] as num?)?.toDouble(),
        minPaymentAmount: (m['min_payment_amount'] as num?)?.toDouble(),
        minPaymentPercent: (m['min_payment_percent'] as num?)?.toDouble(),
        creditReminderEnabled: _readBoolFlag(m['credit_reminder_enabled']),
        creditReminderTime: m['credit_reminder_time'] as String? ?? '09:00',
        creditEarlyReminderEnabled:
            _readBoolFlag(m['credit_early_reminder_enabled']),
        linkedAccountId: m['linked_account_id'] as String?,
        orderIndex: _readIntOrNull(m['order_index']) ?? 0,
      );

  Account copyWith({
    String? name,
    String? type,
    double? balance,
    String? currency,
    int? colorValue,
    bool? excludeFromTotal,
    bool? excludeFromBankTotal,
    bool? dontLinkToCard,
    int? goldKarat,
    double? goldGrams,
    String? cardHolderName,
    String? cardNumberLast4,
    String? cardExpiry,
    int? statementDay,
    int? dueDay,
    double? creditLimit,
    double? minPaymentAmount,
    double? minPaymentPercent,
    bool? creditReminderEnabled,
    String? creditReminderTime,
    bool? creditEarlyReminderEnabled,
    String? linkedAccountId,
    int? orderIndex,
    bool clearGold = false,
    bool clearCredit = false,
    bool clearLinkedAccount = false,
  }) =>
      Account(
        id: id,
        name: name ?? this.name,
        type: type ?? this.type,
        balance: balance ?? this.balance,
        currency: currency ?? this.currency,
        colorValue: colorValue ?? this.colorValue,
        excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
        excludeFromBankTotal: excludeFromBankTotal ?? this.excludeFromBankTotal,
        dontLinkToCard: dontLinkToCard ?? this.dontLinkToCard,
        createdAt: createdAt,
        goldKarat: clearGold ? null : (goldKarat ?? this.goldKarat),
        goldGrams: clearGold ? null : (goldGrams ?? this.goldGrams),
        cardHolderName:
            clearCredit ? null : (cardHolderName ?? this.cardHolderName),
        cardNumberLast4:
            clearCredit ? null : (cardNumberLast4 ?? this.cardNumberLast4),
        cardExpiry: clearCredit ? null : (cardExpiry ?? this.cardExpiry),
        statementDay: clearCredit ? null : (statementDay ?? this.statementDay),
        dueDay: clearCredit ? null : (dueDay ?? this.dueDay),
        creditLimit: clearCredit ? null : (creditLimit ?? this.creditLimit),
        minPaymentAmount:
            clearCredit ? null : (minPaymentAmount ?? this.minPaymentAmount),
        minPaymentPercent:
            clearCredit ? null : (minPaymentPercent ?? this.minPaymentPercent),
        creditReminderEnabled:
            creditReminderEnabled ?? this.creditReminderEnabled,
        creditReminderTime: creditReminderTime ?? this.creditReminderTime,
        creditEarlyReminderEnabled:
            creditEarlyReminderEnabled ?? this.creditEarlyReminderEnabled,
        linkedAccountId: clearLinkedAccount
            ? null
            : (linkedAccountId ?? this.linkedAccountId),
        orderIndex: orderIndex ?? this.orderIndex,
      );
}

class AppCategory {
  final String id;
  String name;
  String type; // income|expense
  int colorValue;

  /// Code point of the icon (Icons.xxx.codePoint). 0 = use name-based default.
  int iconCodePoint;

  /// The order in which the category should appear in lists.
  int orderIndex;

  /// Optional parent category ID for single-level subcategories.
  final String? parentId;

  /// When true, transactions in this category (and its subcategories) are
  /// excluded from income/expense/budget/insight totals while still affecting
  /// account balances.
  final bool excludeFromTotals;

  bool get isSubcategory => parentId != null && parentId!.isNotEmpty;

  bool get isSystem =>
      id == 'sys_transfer' ||
      id == 'sys_investment' ||
      type == 'transfer' ||
      type == 'investment';

  AppCategory(
      {required this.id,
      required this.name,
      required this.type,
      required this.colorValue,
      this.iconCodePoint = 0,
      this.orderIndex = 0,
      this.parentId,
      this.excludeFromTotals = false});

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'color_value': colorValue,
        'icon_code_point': iconCodePoint,
        'order_index': orderIndex,
        'parent_id': parentId,
        'exclude_from_totals': excludeFromTotals ? 1 : 0,
      };

  static AppCategory fromMap(Map<String, dynamic> m) => AppCategory(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? 'Unknown',
        type: (m['type'] as String?) ?? 'expense',
        colorValue: _readIntOrNull(m['color_value']) ?? 0xFF6750A4,
        iconCodePoint: _readIntOrNull(m['icon_code_point']) ?? 0,
        orderIndex: _readIntOrNull(m['order_index']) ?? 0,
        parentId: (m['parent_id'] as String?)?.isNotEmpty == true
            ? m['parent_id'] as String
            : null,
        excludeFromTotals: _readBoolFlag(m['exclude_from_totals']),
      );

  AppCategory copyWith(
          {String? name,
          int? colorValue,
          int? iconCodePoint,
          int? orderIndex,
          String? parentId,
          bool clearParentId = false,
          bool? excludeFromTotals}) =>
      AppCategory(
          id: id,
          name: name ?? this.name,
          type: type,
          colorValue: colorValue ?? this.colorValue,
          iconCodePoint: iconCodePoint ?? this.iconCodePoint,
          orderIndex: orderIndex ?? this.orderIndex,
          parentId: clearParentId ? null : (parentId ?? this.parentId),
          excludeFromTotals: excludeFromTotals ?? this.excludeFromTotals);
}

class AppTransaction {
  final String id;
  String type; // income|expense
  double amount;
  String description;
  String accountId;
  String categoryId;
  DateTime date;
  String note;

  /// Currency the amount was entered in. Empty string = same as account currency.
  String currency;
  final String? transferGroupId;
  final String? paidViaAccountId;
  final String? certificateId;

  bool get isTransfer =>
      (transferGroupId != null && transferGroupId!.isNotEmpty) ||
      categoryId == 'sys_transfer' ||
      type == 'transfer' ||
      description == 'Transfer out' ||
      description == 'Transfer in' ||
      description.endsWith('(Transfer out)') ||
      description.endsWith('(Transfer in)') ||
      description.startsWith('Credit card bill payment');

  bool get isInvestment =>
      categoryId == 'sys_investment' ||
      certificateId != null ||
      note.contains('[cert:');

  AppTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.accountId,
    required this.categoryId,
    required this.date,
    this.note = '',
    this.currency = '',
    this.transferGroupId,
    this.paidViaAccountId,
    this.certificateId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'amount': amount,
        'description': description,
        'account_id': accountId,
        'category_id': categoryId,
        'date': date.toIso8601String(),
        'note': note,
        'currency': currency,
        'transfer_group_id': transferGroupId,
        'paid_via_account_id': paidViaAccountId,
        'certificate_id': certificateId,
      };

  static AppTransaction fromMap(Map<String, dynamic> m) => AppTransaction(
        id: (m['id'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'expense',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        description: (m['description'] as String?) ?? '',
        accountId: (m['account_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        date: _readDate(m['date']),
        note: (m['note'] as String?) ?? '',
        currency: (m['currency'] as String?) ?? '',
        transferGroupId: m['transfer_group_id'] as String?,
        paidViaAccountId: m['paid_via_account_id'] as String?,
        certificateId: m['certificate_id'] as String?,
      );

  AppTransaction copyWith({
    String? id,
    String? type,
    double? amount,
    String? description,
    String? accountId,
    String? categoryId,
    DateTime? date,
    String? note,
    String? currency,
    String? transferGroupId,
    String? paidViaAccountId,
    bool clearPaidViaAccountId = false,
    String? certificateId,
    bool clearCertificateId = false,
  }) =>
      AppTransaction(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        description: description ?? this.description,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        date: date ?? this.date,
        note: note ?? this.note,
        currency: currency ?? this.currency,
        transferGroupId: transferGroupId ?? this.transferGroupId,
        paidViaAccountId: clearPaidViaAccountId
            ? null
            : (paidViaAccountId ?? this.paidViaAccountId),
        certificateId: clearCertificateId
            ? null
            : (certificateId ?? this.certificateId),
      );
}

class RecurringPayment {
  final String id;
  String name;
  String accountId;
  String categoryId;
  double amount;
  String paymentType; // expense|income|transfer
  int freqVal;
  String freqUnit; // days|weeks|months|years
  DateTime startDate; // first payment
  DateTime nextDate;
  DateTime? endDate; // last payment (null = ongoing)
  int paidPayments;
  bool reminderEnabled;

  /// Time of day for the reminder in 'HH:mm' format, e.g. '09:00'.
  String reminderTime;

  /// When true, an additional notification fires 2 days before [nextDate]
  /// at the same [reminderTime]. Only meaningful when [reminderEnabled] is true.
  bool earlyReminderEnabled;
  String notes;
  String recurringType; // 'subscription' | 'installment'
  bool autoPayEnabled;
  String autoPayTime; // 'HH:mm'
  final String? toAccountId;
  final double? toAmount;
  bool isPaused;

  bool get isTransfer => paymentType == 'transfer';
  bool get isInstallment => recurringType == 'installment';

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// True when a finite schedule's [nextDate] has passed [endDate] (date-only).
  bool get isEnded {
    if (endDate == null) return false;
    return _dateOnly(nextDate).isAfter(_dateOnly(endDate!));
  }

  bool get isInstallmentEnded =>
      isInstallment && endDate != null && ((remainingPayments ?? 1) == 0 || isEnded);

  RecurringPayment({
    required this.id,
    required this.name,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    this.paymentType = 'expense',
    required this.freqVal,
    required this.freqUnit,
    required this.startDate,
    required this.nextDate,
    this.endDate,
    this.paidPayments = 0,
    this.reminderEnabled = false,
    this.reminderTime = '09:00',
    this.earlyReminderEnabled = false,
    this.notes = '',
    this.recurringType = 'subscription',
    this.autoPayEnabled = false,
    this.autoPayTime = '09:00',
    this.toAccountId,
    this.toAmount,
    this.isPaused = false,
  });

  // Inclusive count: first → last
  int? get totalPayments {
    if (endDate == null) return null;
    return _countPayments(startDate, endDate!);
  }

  int? get remainingPayments {
    if (endDate == null) return null;
    final rem = (totalPayments ?? 0) - paidPayments;
    return rem < 0 ? 0 : rem;
  }

  double get remainingAmount => (remainingPayments ?? 0) * amount;
  double get totalAmount => (totalPayments ?? 0) * amount;

  /// Normalized monthly equivalent amount for this recurring schedule.
  /// Handles both plural and legacy singular [freqUnit] values.
  /// Returns `0.0` when [freqVal] <= 0.
  double monthlyEquivalent() {
    if (freqVal <= 0) return 0.0;
    switch (freqUnit.toLowerCase()) {
      case 'days':
      case 'day':
        return amount * (30.44 / freqVal);
      case 'weeks':
      case 'week':
        return amount * (4.3333 / freqVal);
      case 'months':
      case 'month':
        return amount / freqVal;
      case 'years':
      case 'year':
        return amount / (12.0 * freqVal);
      default:
        return 0.0;
    }
  }

  /// Localized frequency label for UI rendering.
  String localizedFrequencyLabel(AppLocalizations l10n) {
    if (freqVal == 1) {
      switch (freqUnit) {
        case 'days':
          return l10n.freq_daily;
        case 'weeks':
          return l10n.recurring_weekly;
        case 'months':
          return l10n.recurring_monthly;
        case 'years':
          return l10n.freq_yearly;
      }
    }
    final unit = switch (freqUnit) {
      'days' => l10n.recurring_days,
      'weeks' => l10n.recurring_weeks,
      'months' => l10n.recurring_months,
      'years' => l10n.recurring_years,
      _ => freqUnit,
    };
    return '${l10n.recurring_every}$freqVal $unit';
  }

  int _countPayments(DateTime first, DateTime last) {
    final startDay = _dateOnly(first);
    final endDay = _dateOnly(last);
    if (endDay.isBefore(startDay) || freqVal <= 0) return 0;

    // Fast path for large daily/weekly spans? Still step cleanly with a generous cap.
    switch (freqUnit.toLowerCase()) {
      case 'days':
      case 'day':
        return (endDay.difference(startDay).inDays ~/ freqVal) + 1;
      case 'weeks':
      case 'week':
        return (endDay.difference(startDay).inDays ~/ (freqVal * 7)) + 1;
      case 'months':
      case 'month':
      case 'years':
      case 'year':
        int count = 0;
        DateTime cursor = startDay;
        final anchor = startDay.day;
        while (!cursor.isAfter(endDay) && count < 1200) {
          count++;
          cursor = advanceDateFrom(cursor, anchorDay: anchor);
        }
        return count;
      default:
        int count = 0;
        DateTime cursor = startDay;
        final anchor = startDay.day;
        while (!cursor.isAfter(endDay) && count < 1200) {
          count++;
          cursor = advanceDateFrom(cursor, anchorDay: anchor);
        }
        return count;
    }
  }

  // Advances [from] by one recurrence cycle, normalizing singular units,
  // stripping time-of-day, and preserving [anchorDay] (defaults to startDate.day)
  // so Jan 31 -> Feb 28 -> Mar 31 never drifts permanently.
  DateTime advanceDateFrom(DateTime from, {int? anchorDay}) {
    final base = _dateOnly(from);
    if (freqVal <= 0) return DateTime(base.year, base.month, base.day + 30);
    final targetDay = anchorDay ?? startDate.day;
    switch (freqUnit.toLowerCase()) {
      case 'days':
      case 'day':
        return DateTime(base.year, base.month, base.day + freqVal);
      case 'weeks':
      case 'week':
        return DateTime(base.year, base.month, base.day + (freqVal * 7));
      case 'months':
      case 'month':
        final m = base.month + freqVal;
        final y = base.year + (m - 1) ~/ 12;
        final mon = ((m - 1) % 12) + 1;
        final day = targetDay.clamp(1, DateTime(y, mon + 1, 0).day);
        return DateTime(y, mon, day);
      case 'years':
      case 'year':
        final y = base.year + freqVal;
        final day = targetDay.clamp(1, DateTime(y, base.month + 1, 0).day);
        return DateTime(y, base.month, day);
      default:
        return DateTime(base.year, base.month, base.day + (freqVal * 30));
    }
  }

  DateTime calcNextDate() => advanceDateFrom(nextDate, anchorDay: startDate.day);

  List<DateTime> get upcomingPaymentDates {
    if (endDate == null) return const [];
    final rem = remainingPayments ?? 0;
    if (rem <= 0 || freqVal <= 0) return const [];
    final dates = <DateTime>[];
    DateTime current = _dateOnly(nextDate);
    final endDay = _dateOnly(endDate!);
    while (!current.isAfter(endDay) && dates.length < rem) {
      dates.add(current);
      current = advanceDateFrom(current, anchorDay: startDate.day);
    }
    return dates;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'account_id': accountId,
        'category_id': categoryId,
        'amount': amount,
        'payment_type': paymentType,
        'freq_val': freqVal,
        'freq_unit': freqUnit,
        'start_date': startDate.toIso8601String(),
        'next_date': nextDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'paid_payments': paidPayments,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_time': reminderTime,
        'early_reminder_enabled': earlyReminderEnabled ? 1 : 0,
        'notes': notes,
        'recurring_type': recurringType,
        'auto_pay_enabled': autoPayEnabled ? 1 : 0,
        'auto_pay_time': autoPayTime,
        'to_account_id': toAccountId,
        'to_amount': toAmount,
        'is_paused': isPaused ? 1 : 0,
      };

  static RecurringPayment fromMap(Map<String, dynamic> m) => RecurringPayment(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        accountId: (m['account_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        paymentType: (m['payment_type'] as String?) ?? 'expense',
        freqVal: _readIntOrNull(m['freq_val']) ?? 1,
        freqUnit: (m['freq_unit'] as String?) ?? 'months',
        startDate: _readDate(m['start_date']),
        nextDate: _readDate(m['next_date']),
        endDate: _readDateOrNull(m['end_date']),
        paidPayments: _readIntOrNull(m['paid_payments']) ?? 0,
        reminderEnabled: _readBoolFlag(m['reminder_enabled']),
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        earlyReminderEnabled: _readBoolFlag(m['early_reminder_enabled']),
        notes: (m['notes'] as String?) ?? '',
        recurringType: (m['recurring_type'] as String?) ?? 'subscription',
        autoPayEnabled: _readBoolFlag(m['auto_pay_enabled']),
        autoPayTime: (m['auto_pay_time'] as String?) ?? '09:00',
        toAccountId: (m['to_account_id'] as String?)?.isNotEmpty == true
            ? m['to_account_id'] as String
            : null,
        toAmount: (m['to_amount'] as num?)?.toDouble(),
        isPaused: _readBoolFlag(m['is_paused']),
      );

  RecurringPayment copyWith({
    String? id,
    String? name,
    String? accountId,
    String? categoryId,
    double? amount,
    String? paymentType,
    int? freqVal,
    String? freqUnit,
    DateTime? startDate,
    DateTime? nextDate,
    DateTime? endDate,
    bool clearEndDate = false,
    int? paidPayments,
    bool? reminderEnabled,
    String? reminderTime,
    bool? earlyReminderEnabled,
    String? notes,
    String? recurringType,
    bool? autoPayEnabled,
    String? autoPayTime,
    String? toAccountId,
    bool clearToAccountId = false,
    double? toAmount,
    bool clearToAmount = false,
    bool? isPaused,
  }) =>
      RecurringPayment(
        id: id ?? this.id,
        name: name ?? this.name,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        paymentType: paymentType ?? this.paymentType,
        freqVal: freqVal ?? this.freqVal,
        freqUnit: freqUnit ?? this.freqUnit,
        startDate: startDate ?? this.startDate,
        nextDate: nextDate ?? this.nextDate,
        endDate: clearEndDate ? null : (endDate ?? this.endDate),
        paidPayments: paidPayments ?? this.paidPayments,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        earlyReminderEnabled: earlyReminderEnabled ?? this.earlyReminderEnabled,
        notes: notes ?? this.notes,
        recurringType: recurringType ?? this.recurringType,
        autoPayEnabled: autoPayEnabled ?? this.autoPayEnabled,
        autoPayTime: autoPayTime ?? this.autoPayTime,
        toAccountId:
            clearToAccountId ? null : (toAccountId ?? this.toAccountId),
        toAmount: clearToAmount ? null : (toAmount ?? this.toAmount),
        isPaused: isPaused ?? this.isPaused,
      );
}

class WishlistItem {
  final String id;
  String name;
  double targetPrice;
  String priority; // low|medium|high
  bool isPurchased;
  String notes;
  DateTime createdAt;
  String? goalId;

  WishlistItem({
    required this.id,
    required this.name,
    required this.targetPrice,
    required this.priority,
    this.isPurchased = false,
    this.notes = '',
    DateTime? createdAt,
    this.goalId,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'target_price': targetPrice,
        'priority': priority,
        'is_purchased': isPurchased ? 1 : 0,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'goal_id': goalId,
      };

  static WishlistItem fromMap(Map<String, dynamic> m) => WishlistItem(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        targetPrice: (m['target_price'] as num?)?.toDouble() ?? 0.0,
        priority: (m['priority'] as String?) ?? 'low',
        isPurchased: _readBoolFlag(m['is_purchased']),
        notes: (m['notes'] as String?) ?? '',
        createdAt: _readDate(m['created_at']),
        goalId: m['goal_id'] as String?,
      );

  WishlistItem copyWith({
    String? name,
    double? targetPrice,
    String? priority,
    bool? isPurchased,
    String? notes,
    String? goalId,
    bool clearGoalId = false,
  }) =>
      WishlistItem(
        id: id,
        name: name ?? this.name,
        targetPrice: targetPrice ?? this.targetPrice,
        priority: priority ?? this.priority,
        isPurchased: isPurchased ?? this.isPurchased,
        notes: notes ?? this.notes,
        createdAt: createdAt,
        goalId: clearGoalId ? null : (goalId ?? this.goalId),
      );
}

/// A person with whom the user lends/borrows money. Acts like a lightweight
/// "account" that owns a history of [LendedMoney] entries. Not a real
/// [Account] — excluded from net-worth totals, transfer pickers, etc.
class LendedPerson {
  final String id;
  String name;
  int colorValue;
  String notes;
  DateTime createdAt;

  LendedPerson({
    required this.id,
    required this.name,
    required this.colorValue,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'color_value': colorValue,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  static LendedPerson fromMap(Map<String, dynamic> m) => LendedPerson(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? 'Unknown',
        colorValue: _readIntOrNull(m['color_value']) ?? 0xFF6750A4,
        notes: (m['notes'] as String?) ?? '',
        createdAt: _readDate(m['created_at']),
      );

  LendedPerson copyWith({String? name, int? colorValue, String? notes}) =>
      LendedPerson(
        id: id,
        name: name ?? this.name,
        colorValue: colorValue ?? this.colorValue,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );
}

/// A single lend/borrow entry belonging to a [LendedPerson]. Multiple entries
/// per person form that person's ledger history, the same way [AppTransaction]
/// rows form an [Account]'s history.
class LendedMoney {
  final String id;
  String personId;
  double amount;
  String type; // lent|borrowed
  String? accountId;
  bool isSettled;
  DateTime date;
  DateTime? dueDate;
  String notes;
  bool reminderEnabled;

  /// Time of day for the reminder, 'HH:mm' format.
  String reminderTime;
  String currency;

  LendedMoney({
    required this.id,
    required this.personId,
    required this.amount,
    required this.type,
    this.accountId,
    this.isSettled = false,
    required this.date,
    this.dueDate,
    this.notes = '',
    this.reminderEnabled = false,
    this.reminderTime = '09:00',
    this.currency = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'person_id': personId,
        'amount': amount,
        'type': type,
        'account_id': accountId,
        'is_settled': isSettled ? 1 : 0,
        'date': date.toIso8601String(),
        'due_date': dueDate?.toIso8601String(),
        'notes': notes,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_time': reminderTime,
        'currency': currency,
      };

  static LendedMoney fromMap(Map<String, dynamic> m) => LendedMoney(
        id: (m['id'] as String?) ?? '',
        personId: (m['person_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        type: (m['type'] as String?) ?? 'lent',
        accountId: m['account_id'] as String?,
        isSettled: _readBoolFlag(m['is_settled']),
        date: _readDate(m['date']),
        dueDate: _readDateOrNull(m['due_date']),
        notes: (m['notes'] as String?) ?? '',
        reminderEnabled: _readBoolFlag(m['reminder_enabled']),
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        currency: (m['currency'] as String?) ?? '',
      );

  LendedMoney copyWith({
    String? personId,
    double? amount,
    String? type,
    String? accountId,
    bool? isSettled,
    DateTime? dueDate,
    String? notes,
    bool clearAccount = false,
    bool clearDueDate = false,
    bool? reminderEnabled,
    String? reminderTime,
    String? currency,
  }) =>
      LendedMoney(
        id: id,
        personId: personId ?? this.personId,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        isSettled: isSettled ?? this.isSettled,
        date: date,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        notes: notes ?? this.notes,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        currency: currency ?? this.currency,
      );
}

/// A single asset entry (product name + value).
class AssetItem {
  final String id;
  String name;
  double value;
  String currency;
  String notes;
  DateTime createdAt;

  AssetItem({
    required this.id,
    required this.name,
    required this.value,
    required this.currency,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'value': value,
        'currency': currency,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  static AssetItem fromMap(Map<String, dynamic> m) => AssetItem(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        value: (m['value'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        notes: (m['notes'] as String?) ?? '',
        createdAt: _readDate(m['created_at']),
      );

  AssetItem copyWith({
    String? name,
    double? value,
    String? currency,
    String? notes,
  }) =>
      AssetItem(
        id: id,
        name: name ?? this.name,
        value: value ?? this.value,
        currency: currency ?? this.currency,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );
}

// ── Budget ────────────────────────────────────────────────────────────────────
class Budget {
  final String id;
  final String categoryId;
  final double amount;
  final String period; // 'monthly' | 'weekly'
  final DateTime createdAt;
  final bool allowRollover;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.period,
    required this.createdAt,
    this.allowRollover = false,
  });

  Budget copyWith({
    String? categoryId,
    double? amount,
    String? period,
    bool? allowRollover,
  }) =>
      Budget(
        id: id,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        period: period ?? this.period,
        createdAt: createdAt,
        allowRollover: allowRollover ?? this.allowRollover,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'category_id': categoryId,
        'amount': amount,
        'period': period,
        'created_at': createdAt.toIso8601String(),
        'allow_rollover': allowRollover ? 1 : 0,
      };

  static Budget fromMap(Map<String, dynamic> m) => Budget(
        id: (m['id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        period: (m['period'] as String?) ?? 'monthly',
        createdAt: _readDate(m['created_at']),
        allowRollover: _readBoolFlag(m['allow_rollover']),
      );
}

/// Pacing status of a budget relative to elapsed time in the period.
enum BudgetPacingStatus {
  /// Spending rate is equal to or slower than time elapsed (pacing ratio <= 1.0).
  onTrack,

  /// Spending rate is slightly faster than time elapsed (pacing ratio 1.01 - 1.25).
  caution,

  /// Spending rate is significantly faster than time elapsed (pacing ratio > 1.25).
  overPaced,

  /// Current spending has exceeded the total effective budget allowance.
  exceeded,
}

/// Computed daily pacing analysis for a budget or aggregated budgets.
class BudgetPacingInfo {
  final double safeDailyAllowance;
  final double pacingRatio;
  final int daysRemaining;
  final int totalDaysInPeriod;
  final int elapsedDays;
  final double spent;
  final double allowance;
  final double remainingAmount;
  final BudgetPacingStatus status;

  const BudgetPacingInfo({
    required this.safeDailyAllowance,
    required this.pacingRatio,
    required this.daysRemaining,
    required this.totalDaysInPeriod,
    required this.elapsedDays,
    required this.spent,
    required this.allowance,
    required this.remainingAmount,
    required this.status,
  });

  bool get isOnTrack => status == BudgetPacingStatus.onTrack;
  bool get isCaution => status == BudgetPacingStatus.caution;
  bool get isOverPaced => status == BudgetPacingStatus.overPaced;
  bool get isExceeded => status == BudgetPacingStatus.exceeded;
}

class NetWorthSnapshot {
  final String id;
  final String date; // yyyy-MM-dd
  final double totalAccounts;
  final double totalAssets;
  final double netWorth;
  final String currency;

  const NetWorthSnapshot({
    required this.id,
    required this.date,
    required this.totalAccounts,
    required this.totalAssets,
    required this.netWorth,
    required this.currency,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'total_accounts': totalAccounts,
        'total_assets': totalAssets,
        'net_worth': netWorth,
        'currency': currency,
      };

  static NetWorthSnapshot fromMap(Map<String, dynamic> m) => NetWorthSnapshot(
        id: (m['id'] as String?) ?? '',
        date: (m['date'] as String?) ?? '',
        totalAccounts: (m['total_accounts'] as num?)?.toDouble() ?? 0.0,
        totalAssets: (m['total_assets'] as num?)?.toDouble() ?? 0.0,
        netWorth: (m['net_worth'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
      );
}

// ── Recurring History Entry ────────────────────────────────────────────────────
class RecurringHistoryEntry {
  final String id;
  final String recurringId;
  final String action; // 'paid' | 'skipped'
  final DateTime date;
  final double amount;
  final String currency;
  final String? transactionId;

  const RecurringHistoryEntry({
    required this.id,
    required this.recurringId,
    required this.action,
    required this.date,
    required this.amount,
    required this.currency,
    this.transactionId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'recurring_id': recurringId,
        'action': action,
        'date': date.toIso8601String(),
        'amount': amount,
        'currency': currency,
        'transaction_id': transactionId,
      };

  static RecurringHistoryEntry fromMap(Map<String, dynamic> m) =>
      RecurringHistoryEntry(
        id: (m['id'] as String?) ?? '',
        recurringId: (m['recurring_id'] as String?) ?? '',
        action: (m['action'] as String?) ?? 'paid',
        date: _readDate(m['date']),
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        transactionId: m['transaction_id'] as String?,
      );

  RecurringHistoryEntry copyWith({
    String? id,
    String? recurringId,
    String? action,
    DateTime? date,
    double? amount,
    String? currency,
    String? transactionId,
    bool clearTransactionId = false,
  }) =>
      RecurringHistoryEntry(
        id: id ?? this.id,
        recurringId: recurringId ?? this.recurringId,
        action: action ?? this.action,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        transactionId:
            clearTransactionId ? null : (transactionId ?? this.transactionId),
      );
}

// ── Savings Goal ──────────────────────────────────────────────────────────────
class SavingsGoal {
  final String id;
  String name;
  double targetAmount;
  double currentAmount;
  String currency;
  DateTime? targetDate;
  int colorValue;
  bool isCompleted;
  DateTime createdAt;
  DateTime? completedAt;
  String? wishlistItemId;

  SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.currency,
    this.targetDate,
    required this.colorValue,
    this.isCompleted = false,
    DateTime? createdAt,
    this.completedAt,
    this.wishlistItemId,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'target_amount': targetAmount,
        'current_amount': currentAmount,
        'currency': currency,
        'target_date': targetDate?.toIso8601String(),
        'color_value': colorValue,
        'is_completed': isCompleted ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        'wishlist_item_id': wishlistItemId,
      };

  static SavingsGoal fromMap(Map<String, dynamic> m) => SavingsGoal(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        targetAmount: (m['target_amount'] as num?)?.toDouble() ?? 0.0,
        currentAmount: (m['current_amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        targetDate: _readDateOrNull(m['target_date']),
        colorValue: _readIntOrNull(m['color_value']) ?? 0xFF6750A4,
        isCompleted: _readBoolFlag(m['is_completed']),
        createdAt: _readDate(m['created_at']),
        completedAt: _readDateOrNull(m['completed_at']),
        wishlistItemId: m['wishlist_item_id'] as String?,
      );

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? currency,
    DateTime? targetDate,
    int? colorValue,
    bool? isCompleted,
    DateTime? completedAt,
    String? wishlistItemId,
    bool clearTargetDate = false,
    bool clearCompletedAt = false,
    bool clearWishlistItemId = false,
  }) =>
      SavingsGoal(
        id: id,
        name: name ?? this.name,
        targetAmount: targetAmount ?? this.targetAmount,
        currentAmount: currentAmount ?? this.currentAmount,
        currency: currency ?? this.currency,
        targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
        colorValue: colorValue ?? this.colorValue,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt,
        completedAt:
            clearCompletedAt ? null : (completedAt ?? this.completedAt),
        wishlistItemId: clearWishlistItemId
            ? null
            : (wishlistItemId ?? this.wishlistItemId),
      );
}

// ── Savings Contribution ──────────────────────────────────────────────────────
class SavingsContribution {
  final String id;
  String goalId;
  double amount;
  String accountId;
  String type; // 'contribution' | 'withdrawal'
  DateTime date;
  String note;

  SavingsContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.accountId,
    required this.type,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'goal_id': goalId,
        'amount': amount,
        'account_id': accountId,
        'type': type,
        'date': date.toIso8601String(),
        'note': note,
      };

  static SavingsContribution fromMap(Map<String, dynamic> m) =>
      SavingsContribution(
        id: (m['id'] as String?) ?? '',
        goalId: (m['goal_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        accountId: (m['account_id'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'contribution',
        date: _readDate(m['date']),
        note: (m['note'] as String?) ?? '',
      );

  SavingsContribution copyWith({
    String? goalId,
    double? amount,
    String? accountId,
    String? type,
    DateTime? date,
    String? note,
  }) =>
      SavingsContribution(
        id: id,
        goalId: goalId ?? this.goalId,
        amount: amount ?? this.amount,
        accountId: accountId ?? this.accountId,
        type: type ?? this.type,
        date: date ?? this.date,
        note: note ?? this.note,
      );
}

// ── Loans Models ─────────────────────────────────────────────────────────────

class Loan {
  final String id;
  String name;
  double principal;          // original loan amount
  String currency;
  DateTime startDate;
  DateTime endDate;           // duration is derived: endDate - startDate
  double? interestRate;       // annual %, nullable — optional field
  String? accountId;          // account the loan is tied to (nullable — "not linked")
  String? transferAccountId;  // account the loan principal is transferred to (nullable)
  bool reminderEnabled;
  int reminderDay;            // day-of-month (1-31) the payment is due
  String reminderTime;        // 'HH:mm'
  bool isSettled;             // manually markable "paid off" / or auto when totalPaid >= totalOwed
  String notes;
  DateTime createdAt;

  Loan({
    required this.id,
    required this.name,
    required this.principal,
    this.currency = 'EGP',
    required this.startDate,
    required this.endDate,
    this.interestRate,
    this.accountId,
    this.transferAccountId,
    this.reminderEnabled = false,
    this.reminderDay = 1,
    this.reminderTime = '09:00',
    this.isSettled = false,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Whole months between start and end, minimum 1, so a same-month
  /// loan never divides by zero.
  int get durationMonths {
    final months =
        (endDate.year - startDate.year) * 12 + (endDate.month - startDate.month);
    return months < 1 ? 1 : months;
  }

  /// Simple/flat-interest total payable: principal + (principal * annualRate/100 * years).
  /// Only meaningful when interestRate != null.
  double get totalPayable {
    if (interestRate == null || interestRate == 0) return principal;
    final years = durationMonths / 12.0;
    final totalInterest = principal * (interestRate! / 100) * years;
    return principal + totalInterest;
  }

  double get monthlyPayment => totalPayable / durationMonths;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'principal': principal,
        'currency': currency,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'interest_rate': interestRate,
        'account_id': accountId,
        'transfer_account_id': transferAccountId,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_day': reminderDay,
        'reminder_time': reminderTime,
        'is_settled': isSettled ? 1 : 0,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  static Loan fromMap(Map<String, dynamic> m) => Loan(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        principal: (m['principal'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        startDate: _readDate(m['start_date']),
        endDate: _readDate(m['end_date']),
        interestRate: (m['interest_rate'] as num?)?.toDouble(),
        accountId: m['account_id'] as String?,
        transferAccountId: m['transfer_account_id'] as String?,
        reminderEnabled: _readBoolFlag(m['reminder_enabled']),
        reminderDay: _readIntOrNull(m['reminder_day']) ?? 1,
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        isSettled: _readBoolFlag(m['is_settled']),
        notes: (m['notes'] as String?) ?? '',
        createdAt: _readDate(m['created_at']),
      );

  Loan copyWith({
    String? name,
    double? principal,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
    double? interestRate,
    String? accountId,
    String? transferAccountId,
    bool? reminderEnabled,
    int? reminderDay,
    String? reminderTime,
    bool? isSettled,
    String? notes,
    bool clearInterestRate = false,
    bool clearAccount = false,
    bool clearTransferAccount = false,
  }) => Loan(
        id: id,
        name: name ?? this.name,
        principal: principal ?? this.principal,
        currency: currency ?? this.currency,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        interestRate: clearInterestRate ? null : (interestRate ?? this.interestRate),
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        transferAccountId: clearTransferAccount ? null : (transferAccountId ?? this.transferAccountId),
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderDay: reminderDay ?? this.reminderDay,
        reminderTime: reminderTime ?? this.reminderTime,
        isSettled: isSettled ?? this.isSettled,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );
}

class LoanPayment {
  final String id;
  final String loanId;
  final DateTime date;
  final double amount;
  final String currency;
  final String? accountId;   // account debited for this payment, if any
  final String notes;

  const LoanPayment({
    required this.id,
    required this.loanId,
    required this.date,
    required this.amount,
    required this.currency,
    this.accountId,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'loan_id': loanId,
        'date': date.toIso8601String(),
        'amount': amount,
        'currency': currency,
        'account_id': accountId,
        'notes': notes,
      };

  static LoanPayment fromMap(Map<String, dynamic> m) => LoanPayment(
        id: (m['id'] as String?) ?? '',
        loanId: (m['loan_id'] as String?) ?? '',
        date: _readDate(m['date']),
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        accountId: m['account_id'] as String?,
        notes: (m['notes'] as String?) ?? '',
      );
}

class TransactionPreset {
  final String id;
  String title;
  String type; // expense | income | transfer
  double amount;
  String accountId;
  String categoryId;
  String currency;
  String note;
  int colorValue;
  int iconCodePoint;
  int orderIndex;
  DateTime createdAt;
  String? toAccountId;
  double? toAmount;

  bool get isTransfer => type == 'transfer';

  TransactionPreset({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.accountId,
    required this.categoryId,
    this.currency = '',
    this.note = '',
    required this.colorValue,
    this.iconCodePoint = 0,
    this.orderIndex = 0,
    DateTime? createdAt,
    this.toAccountId,
    this.toAmount,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'type': type,
        'amount': amount,
        'account_id': accountId,
        'category_id': categoryId,
        'currency': currency,
        'note': note,
        'color_value': colorValue,
        'icon_code_point': iconCodePoint,
        'order_index': orderIndex,
        'created_at': createdAt.toIso8601String(),
        'to_account_id': toAccountId,
        'to_amount': toAmount,
      };

  static TransactionPreset fromMap(Map<String, dynamic> m) => TransactionPreset(
        id: (m['id'] as String?) ?? '',
        title: (m['title'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'expense',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        accountId: (m['account_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        currency: (m['currency'] as String?) ?? '',
        note: (m['note'] as String?) ?? '',
        colorValue: _readIntOrNull(m['color_value']) ?? 0xFF2196F3,
        iconCodePoint: _readIntOrNull(m['icon_code_point']) ?? 0,
        orderIndex: _readIntOrNull(m['order_index']) ?? 0,
        createdAt: _readDate(m['created_at']),
        toAccountId: (m['to_account_id'] as String?)?.isNotEmpty == true
            ? m['to_account_id'] as String
            : null,
        toAmount: (m['to_amount'] as num?)?.toDouble(),
      );

  TransactionPreset copyWith({
    String? title,
    String? type,
    double? amount,
    String? accountId,
    String? categoryId,
    String? currency,
    String? note,
    int? colorValue,
    int? iconCodePoint,
    int? orderIndex,
    String? toAccountId,
    bool clearToAccountId = false,
    double? toAmount,
    bool clearToAmount = false,
  }) =>
      TransactionPreset(
        id: id,
        title: title ?? this.title,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        currency: currency ?? this.currency,
        note: note ?? this.note,
        colorValue: colorValue ?? this.colorValue,
        iconCodePoint: iconCodePoint ?? this.iconCodePoint,
        orderIndex: orderIndex ?? this.orderIndex,
        createdAt: createdAt,
        toAccountId:
            clearToAccountId ? null : (toAccountId ?? this.toAccountId),
        toAmount: clearToAmount ? null : (toAmount ?? this.toAmount),
      );
}

class TransactionSplit {
  final String id;
  final String transactionId;
  final String categoryId;
  final double amount;
  final String note;

  const TransactionSplit({
    required this.id,
    required this.transactionId,
    required this.categoryId,
    required this.amount,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'transaction_id': transactionId,
        'category_id': categoryId,
        'amount': amount,
        'note': note,
      };

  static TransactionSplit fromMap(Map<String, dynamic> m) => TransactionSplit(
        id: (m['id'] as String?) ?? '',
        transactionId: (m['transaction_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        note: (m['note'] as String?) ?? '',
      );

  TransactionSplit copyWith({
    String? categoryId,
    double? amount,
    String? note,
  }) =>
      TransactionSplit(
        id: id,
        transactionId: transactionId,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        note: note ?? this.note,
      );
}

/// Represents the calculated billing cycle, utilization, and settlement status for a credit card.
class CreditCardStatement {
  final Account account;
  final DateTime? statementDate;
  final DateTime? previousStatementDate;
  final DateTime? dueDate;
  final double statementBalance;
  final double unbilledBalance;
  final double totalOutstandingDebt;
  final double creditLimit;
  final double availableCredit;
  final double utilizationPercent;
  final double minPaymentAmount;
  final int? daysUntilDue;
  final bool isDueSoon;
  final bool isOverdue;
  final bool isFullyPaid;

  const CreditCardStatement({
    required this.account,
    this.statementDate,
    this.previousStatementDate,
    this.dueDate,
    required this.statementBalance,
    required this.unbilledBalance,
    required this.totalOutstandingDebt,
    required this.creditLimit,
    required this.availableCredit,
    required this.utilizationPercent,
    required this.minPaymentAmount,
    this.daysUntilDue,
    required this.isDueSoon,
    required this.isOverdue,
    required this.isFullyPaid,
  });

  String get utilizationTier {
    if (utilizationPercent < 30.0) return 'low';
    if (utilizationPercent <= 70.0) return 'moderate';
    return 'high';
  }
}

/// Monthly story review / digest snapshot model for Expensy Wrapped.
class ExpensyWrappedData {
  final DateTime month;
  final double totalInflow;
  final double totalOutflow;
  final double netSaved;
  final double savingsRate;
  final String? topCategoryId;
  final double topCategoryAmount;
  final double topCategoryPercent;
  final AppTransaction? biggestSplurge;
  final double biggestSplurgeAmount;
  final int zeroSpendDays;
  final int totalDaysInMonth;

  const ExpensyWrappedData({
    required this.month,
    required this.totalInflow,
    required this.totalOutflow,
    required this.netSaved,
    required this.savingsRate,
    this.topCategoryId,
    this.topCategoryAmount = 0.0,
    this.topCategoryPercent = 0.0,
    this.biggestSplurge,
    this.biggestSplurgeAmount = 0.0,
    required this.zeroSpendDays,
    required this.totalDaysInMonth,
  });
}

class Certificate {
  final String id;
  String name;
  double amount;
  String currency;
  DateTime startDate;
  DateTime endDate;
  double interestRate;
  String collectionType; // daily | monthly | yearly
  int collectionDay;
  double? customPayoutAmount;
  String accountId;
  bool reminderEnabled;
  String reminderTime;
  bool reminderEarlyEnabled;
  String notes;
  bool isSettled;
  DateTime createdAt;
  DateTime? lastCollectedDate;
  double totalCollectedAmount;

  Certificate({
    required this.id,
    required this.name,
    required this.amount,
    this.currency = 'EGP',
    required this.startDate,
    required this.endDate,
    required this.interestRate,
    this.collectionType = 'monthly',
    this.collectionDay = 1,
    this.customPayoutAmount,
    required this.accountId,
    this.reminderEnabled = false,
    this.reminderTime = '09:00',
    this.reminderEarlyEnabled = false,
    this.notes = '',
    this.isSettled = false,
    DateTime? createdAt,
    this.lastCollectedDate,
    this.totalCollectedAmount = 0.0,
  }) : createdAt = createdAt ?? DateTime.now();

  double get periodicPayout {
    if (customPayoutAmount != null && customPayoutAmount! > 0) {
      return customPayoutAmount!;
    }
    final annualYield = amount * (interestRate / 100.0);
    switch (collectionType) {
      case 'daily':
        return annualYield / 365.0;
      case 'yearly':
        return annualYield;
      case 'monthly':
      default:
        return annualYield / 12.0;
    }
  }

  int get totalDays => endDate.difference(startDate).inDays.clamp(1, 36500);

  double get totalExpectedReturn {
    final annualYield = amount * (interestRate / 100.0);
    final days = endDate.difference(startDate).inDays;
    if (days <= 0) return 0.0;
    return (annualYield / 365.0) * days;
  }

  double get progress {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0.0;
    if (now.isAfter(endDate)) return 1.0;
    final totalMs = endDate.difference(startDate).inMilliseconds;
    if (totalMs <= 0) return 1.0;
    final elapsedMs = now.difference(startDate).inMilliseconds;
    return (elapsedMs / totalMs).clamp(0.0, 1.0);
  }

  // Returns the single next uncollected period date after [lastCollectedDate ?? startDate]
  // without skipping elapsed cycles, enabling bounded catch-up in [checkAndProcessCertificates].
  DateTime? get nextUncollectedPeriodDate {
    if (isSettled) return null;
    final anchor = lastCollectedDate ?? startDate;
    final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day);
    if (!anchorDay.isBefore(endDay)) return null;

    DateTime candidate;
    switch (collectionType) {
      case 'daily':
        candidate = DateTime(anchorDay.year, anchorDay.month, anchorDay.day + 1);
        break;
      case 'yearly':
        final year = anchor.year + 1;
        final maxDays = DateTime(year, anchor.month + 1, 0).day;
        candidate = DateTime(year, anchor.month, collectionDay.clamp(1, maxDays));
        break;
      case 'monthly':
      default:
        int year = anchor.year;
        int month = anchor.month + 1;
        if (month > 12) {
          year++;
          month = 1;
        }
        final maxDays = DateTime(year, month + 1, 0).day;
        candidate = DateTime(year, month, collectionDay.clamp(1, maxDays));
        break;
    }

    if (candidate.isAfter(endDay)) return endDay;
    return candidate;
  }

  DateTime? get nextCollectionDate => nextCollectionDateAt(DateTime.now());

  // Computes the current/upcoming collection date relative to [nowOverride ?? DateTime.now()].
  // Uses date-only comparison so due-day checks at any time 00:00..23:59 return today.
  DateTime? nextCollectionDateAt([DateTime? nowOverride]) {
    if (isSettled) return null;
    final now = nowOverride ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day);
    if (today.isAfter(endDay)) return null;
    final anchor = lastCollectedDate ?? startDate;

    DateTime candidate;
    switch (collectionType) {
      case 'daily':
        candidate = DateTime(anchor.year, anchor.month, anchor.day + 1);
        if (candidate.isBefore(today)) {
          candidate = today;
        }
        break;
      case 'yearly':
        int year = anchor.year + 1;
        int maxDays = DateTime(year, anchor.month + 1, 0).day;
        candidate = DateTime(year, anchor.month, collectionDay.clamp(1, maxDays));
        while (candidate.isBefore(today)) {
          year++;
          maxDays = DateTime(year, anchor.month + 1, 0).day;
          candidate = DateTime(year, anchor.month, collectionDay.clamp(1, maxDays));
        }
        break;
      case 'monthly':
      default:
        int year = anchor.year;
        int month = anchor.month + 1;
        if (month > 12) {
          year++;
          month = 1;
        }
        final maxDays = DateTime(year, month + 1, 0).day;
        final day = collectionDay.clamp(1, maxDays);
        candidate = DateTime(year, month, day);
        while (candidate.isBefore(today)) {
          month++;
          if (month > 12) {
            year++;
            month = 1;
          }
          final mDays = DateTime(year, month + 1, 0).day;
          candidate = DateTime(year, month, collectionDay.clamp(1, mDays));
        }
        break;
    }

    if (candidate.isAfter(endDay)) return endDate;
    return candidate;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'currency': currency,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'interest_rate': interestRate,
        'collection_type': collectionType,
        'collection_day': collectionDay,
        'custom_payout_amount': customPayoutAmount,
        'account_id': accountId,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_time': reminderTime,
        'reminder_early_enabled': reminderEarlyEnabled ? 1 : 0,
        'notes': notes,
        'is_settled': isSettled ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'last_collected_date': lastCollectedDate?.toIso8601String(),
        'total_collected_amount': totalCollectedAmount,
      };

  static Certificate fromMap(Map<String, dynamic> m) => Certificate(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        startDate: _readDate(m['start_date']),
        endDate: _readDate(
          m['end_date'],
          DateTime.now().add(const Duration(days: 365)),
        ),
        interestRate: (m['interest_rate'] as num?)?.toDouble() ?? 0.0,
        collectionType: (m['collection_type'] as String?) ?? 'monthly',
        collectionDay: _readIntOrNull(m['collection_day']) ?? 1,
        customPayoutAmount: (m['custom_payout_amount'] as num?)?.toDouble(),
        accountId: (m['account_id'] as String?) ?? '',
        reminderEnabled: _readBoolFlag(m['reminder_enabled']),
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        reminderEarlyEnabled: _readBoolFlag(m['reminder_early_enabled']),
        notes: (m['notes'] as String?) ?? '',
        isSettled: _readBoolFlag(m['is_settled']),
        createdAt: _readDate(m['created_at']),
        lastCollectedDate: _readDateOrNull(m['last_collected_date']),
        totalCollectedAmount:
            (m['total_collected_amount'] as num?)?.toDouble() ?? 0.0,
      );

  Certificate copyWith({
    String? name,
    double? amount,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
    double? interestRate,
    String? collectionType,
    int? collectionDay,
    double? customPayoutAmount,
    String? accountId,
    bool? reminderEnabled,
    String? reminderTime,
    bool? reminderEarlyEnabled,
    String? notes,
    bool? isSettled,
    DateTime? lastCollectedDate,
    double? totalCollectedAmount,
    bool clearCustomPayout = false,
  }) =>
      Certificate(
        id: id,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        interestRate: interestRate ?? this.interestRate,
        collectionType: collectionType ?? this.collectionType,
        collectionDay: collectionDay ?? this.collectionDay,
        customPayoutAmount: clearCustomPayout
            ? null
            : (customPayoutAmount ?? this.customPayoutAmount),
        accountId: accountId ?? this.accountId,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        reminderEarlyEnabled: reminderEarlyEnabled ?? this.reminderEarlyEnabled,
        notes: notes ?? this.notes,
        isSettled: isSettled ?? this.isSettled,
        createdAt: createdAt,
        lastCollectedDate: lastCollectedDate ?? this.lastCollectedDate,
        totalCollectedAmount: totalCollectedAmount ?? this.totalCollectedAmount,
      );
}

/// Metadata queued/returned when a recurring expense installment completes its
/// final payment and is automatically removed from active recurring schedules.
class CompletedInstallmentCelebration {
  final String recurringId;
  final String name;
  final double totalPaid;
  final int totalPayments;
  final String currency;
  final int categoryColorValue;
  final DateTime completedAt;

  const CompletedInstallmentCelebration({
    required this.recurringId,
    required this.name,
    required this.totalPaid,
    required this.totalPayments,
    required this.currency,
    required this.categoryColorValue,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'recurringId': recurringId,
        'name': name,
        'totalPaid': totalPaid,
        'totalPayments': totalPayments,
        'currency': currency,
        'categoryColorValue': categoryColorValue,
        'completedAt': completedAt.toIso8601String(),
      };

  static CompletedInstallmentCelebration fromJson(Map<String, dynamic> m) =>
      CompletedInstallmentCelebration(
        recurringId: (m['recurringId'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        totalPaid: (m['totalPaid'] as num?)?.toDouble() ?? 0.0,
        totalPayments: (m['totalPayments'] as int?) ?? 0,
        currency: (m['currency'] as String?) ?? 'EGP',
        categoryColorValue: (m['categoryColorValue'] as int?) ?? 0xFF2E7D32,
        completedAt: m['completedAt'] != null
            ? DateTime.tryParse(m['completedAt'] as String) ?? DateTime.now()
            : DateTime.now(),
      );
}

/// Partial repayment recorded against a [LendedMoney] entry (Schema v32).
class LendedPayment {
  final String id;
  final String lendedId;
  final double amount;
  final String currency;
  final String? accountId;
  final DateTime date;
  final String note;

  const LendedPayment({
    required this.id,
    required this.lendedId,
    required this.amount,
    this.currency = '',
    this.accountId,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'lended_id': lendedId,
        'amount': amount,
        'currency': currency,
        'account_id': accountId,
        'date': date.toIso8601String(),
        'note': note,
      };

  static LendedPayment fromMap(Map<String, dynamic> m) => LendedPayment(
        id: (m['id'] as String?) ?? '',
        lendedId: (m['lended_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? '',
        accountId: (m['account_id'] as String?)?.isNotEmpty == true
            ? m['account_id'] as String
            : null,
        date: _readDate(m['date']),
        note: (m['note'] as String?) ?? '',
      );
}

/// Standalone purchased-item invoice with optional warranty & scanned pages (Schema v32).
class Invoice {
  final String id;
  final String title;
  final String vendor;
  final double amount;
  final String currency;
  final DateTime purchaseDate;
  final int? warrantyMonths;
  final DateTime? warrantyEndDate;
  final bool warrantyReminderEnabled;
  final String categoryTag;
  final String notes;

  /// Relative paths under `<appDocs>/invoices/` stored as JSON array in SQLite.
  final List<String> filePaths;
  final String mimeType;
  final DateTime createdAt;

  const Invoice({
    required this.id,
    required this.title,
    this.vendor = '',
    this.amount = 0.0,
    this.currency = 'EGP',
    required this.purchaseDate,
    this.warrantyMonths,
    this.warrantyEndDate,
    this.warrantyReminderEnabled = false,
    this.categoryTag = '',
    this.notes = '',
    this.filePaths = const [],
    this.mimeType = 'image/jpeg',
    required this.createdAt,
  });

  bool get hasWarranty => warrantyEndDate != null;

  bool get isWarrantyActive {
    if (warrantyEndDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(
        warrantyEndDate!.year, warrantyEndDate!.month, warrantyEndDate!.day);
    return !end.isBefore(today);
  }

  int? get warrantyDaysRemaining {
    if (warrantyEndDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(
        warrantyEndDate!.year, warrantyEndDate!.month, warrantyEndDate!.day);
    return end.difference(today).inDays;
  }

  bool get isWarrantyExpiringSoon {
    final rem = warrantyDaysRemaining;
    return rem != null && rem >= 0 && rem <= 30;
  }

  double get warrantyProgress {
    if (warrantyEndDate == null) return 0.0;
    final total = warrantyEndDate!.difference(purchaseDate).inDays;
    if (total <= 0) return 1.0;
    final elapsed = DateTime.now().difference(purchaseDate).inDays;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  bool get isPdf => mimeType == 'application/pdf';

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'vendor': vendor,
        'amount': amount,
        'currency': currency,
        'purchase_date': purchaseDate.toIso8601String(),
        'warranty_months': warrantyMonths,
        'warranty_end_date': warrantyEndDate?.toIso8601String(),
        'warranty_reminder_enabled': warrantyReminderEnabled ? 1 : 0,
        'category_tag': categoryTag,
        'notes': notes,
        'file_paths': _encodePaths(filePaths),
        'mime_type': mimeType,
        'created_at': createdAt.toIso8601String(),
      };

  static String _encodePaths(List<String> paths) {
    if (paths.isEmpty) return '[]';
    final escaped = paths
        .map((p) => '"${p.replaceAll('\\', '\\\\').replaceAll('"', '\\"')}"')
        .join(',');
    return '[$escaped]';
  }

  static List<String> _decodePaths(dynamic raw) {
    if (raw is List) return raw.map((e) => e.toString()).toList();
    if (raw is! String || raw.trim().isEmpty || raw.trim() == '[]') {
      return const [];
    }
    final s = raw.trim();
    if (s.startsWith('[') && s.endsWith(']')) {
      final inner = s.substring(1, s.length - 1).trim();
      if (inner.isEmpty) return const [];
      final parts = <String>[];
      final re = RegExp(r'"((?:\\.|[^"\\])*)"');
      for (final m in re.allMatches(inner)) {
        parts.add(m
            .group(1)!
            .replaceAll(r'\"', '"')
            .replaceAll(r'\\', '\\'));
      }
      return parts;
    }
    return const [];
  }

  static Invoice fromMap(Map<String, dynamic> m) => Invoice(
        id: (m['id'] as String?) ?? '',
        title: (m['title'] as String?) ?? '',
        vendor: (m['vendor'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        purchaseDate: _readDate(m['purchase_date']),
        warrantyMonths: _readIntOrNull(m['warranty_months']),
        warrantyEndDate: _readDateOrNull(m['warranty_end_date']),
        warrantyReminderEnabled: _readBoolFlag(m['warranty_reminder_enabled']),
        categoryTag: (m['category_tag'] as String?) ?? '',
        notes: (m['notes'] as String?) ?? '',
        filePaths: _decodePaths(m['file_paths']),
        mimeType: (m['mime_type'] as String?) ?? 'image/jpeg',
        createdAt: _readDate(m['created_at']),
      );

  Invoice copyWith({
    String? title,
    String? vendor,
    double? amount,
    String? currency,
    DateTime? purchaseDate,
    int? warrantyMonths,
    bool clearWarranty = false,
    DateTime? warrantyEndDate,
    bool? warrantyReminderEnabled,
    String? categoryTag,
    String? notes,
    List<String>? filePaths,
    String? mimeType,
  }) =>
      Invoice(
        id: id,
        title: title ?? this.title,
        vendor: vendor ?? this.vendor,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        purchaseDate: purchaseDate ?? this.purchaseDate,
        warrantyMonths:
            clearWarranty ? null : (warrantyMonths ?? this.warrantyMonths),
        warrantyEndDate:
            clearWarranty ? null : (warrantyEndDate ?? this.warrantyEndDate),
        warrantyReminderEnabled:
            warrantyReminderEnabled ?? this.warrantyReminderEnabled,
        categoryTag: categoryTag ?? this.categoryTag,
        notes: notes ?? this.notes,
        filePaths: filePaths ?? this.filePaths,
        mimeType: mimeType ?? this.mimeType,
        createdAt: createdAt,
      );
}

/// Immutable snapshot of net-worth assets and liabilities in the main currency.
class WealthSummary {
  final double totalAssets;
  final double totalLiabilities;
  final double netWorth;
  final double liquidAssets;
  final double goldAssets;
  final double fixedAssets;
  final double certificates;
  final double savingsGoals;
  final double lentReceivables;
  final double creditDebt;
  final double loanDebt;
  final double borrowedPayables;

  const WealthSummary({
    required this.totalAssets,
    required this.totalLiabilities,
    required this.netWorth,
    required this.liquidAssets,
    required this.goldAssets,
    required this.fixedAssets,
    this.certificates = 0.0,
    required this.savingsGoals,
    required this.lentReceivables,
    required this.creditDebt,
    required this.loanDebt,
    required this.borrowedPayables,
  });

  static const WealthSummary zero = WealthSummary(
    totalAssets: 0.0,
    totalLiabilities: 0.0,
    netWorth: 0.0,
    liquidAssets: 0.0,
    goldAssets: 0.0,
    fixedAssets: 0.0,
    certificates: 0.0,
    savingsGoals: 0.0,
    lentReceivables: 0.0,
    creditDebt: 0.0,
    loanDebt: 0.0,
    borrowedPayables: 0.0,
  );
}



