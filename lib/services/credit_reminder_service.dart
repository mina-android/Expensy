// lib/services/credit_reminder_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import '../utils/service_localizations.dart';
import 'date_scheduling.dart';
import 'notification_core.dart';

class CreditReminderService {
  static final CreditReminderService _instance = CreditReminderService._();
  factory CreditReminderService() => _instance;
  CreditReminderService._();

  static const int rangeStart = 1000000;
  static const int rangeEnd = 1799999;

  static const _channelId = 'expensy_credit';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_credit_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_credit_desc;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    final ready = await NotificationCore.ensureInitialized();
    if (!ready) return;
    await NotificationCore.createChannel(AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.high,
    ));
    _initialized = true;
  }

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  Future<bool> hasPermission() async {
    await _ensureInit();
    return NotificationCore.hasPermission();
  }

  int _notifId(String accountId) =>
      1000000 + (NotificationCore.stableHash(accountId) % 400000);

  int _advanceId(String accountId) =>
      1400000 + (NotificationCore.stableHash(accountId) % 400000);

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> scheduleReminder(Account acc, {int leadDays = 2}) async {
    await cancelReminder(acc.id);
    if (acc.type != 'credit' ||
        !acc.creditReminderEnabled ||
        acc.dueDay == null ||
        acc.balance >= 0) {
      return;
    }
    await _ensureInit();
    if (!(await hasPermission())) return;
    await _scheduleOnly(acc, leadDays: leadDays);
  }

  Future<void> _scheduleOnly(Account acc, {int leadDays = 2}) async {
    if (acc.type != 'credit' ||
        !acc.creditReminderEnabled ||
        acc.dueDay == null ||
        acc.balance >= 0) {
      return;
    }

    final parsed = NotificationCore.parseHourMinute(acc.creditReminderTime);
    final loc = ServiceLocalizations.current;

    // 1. On due date reminder
    final tzDate = nextMonthlyReminderTzDate(
      dueDay: acc.dueDay!,
      daysBefore: 0,
      hour: parsed.hour,
      minute: parsed.minute,
    );
    if (tzDate != null) {
      await NotificationCore.scheduleWithFallback(
        id: _notifId(acc.id),
        title: loc.notif_creditBillDueTodayTitle,
        body: loc.notif_creditBillDueTodayBody(acc.name),
        scheduledDate: tzDate,
        notificationDetails: _details,
        payload: 'credit:${acc.id}',
      );
    }

    // 2. Early reminder (leadDays before due date)
    if (acc.creditEarlyReminderEnabled && leadDays > 0) {
      final advTzDate = nextMonthlyReminderTzDate(
        dueDay: acc.dueDay!,
        daysBefore: leadDays,
        hour: parsed.hour,
        minute: parsed.minute,
      );
      if (advTzDate != null) {
        await NotificationCore.scheduleWithFallback(
          id: _advanceId(acc.id),
          title: loc.notif_creditBillDueSoonTitle,
          body: loc.notif_creditBillDueSoonBody(acc.name),
          scheduledDate: advTzDate,
          notificationDetails: _details,
          payload: 'credit:${acc.id}',
        );
      }
    }
  }

  Future<void> cancelReminder(String accountId) async {
    await _ensureInit();
    await NotificationCore.cancel(_notifId(accountId));
    await NotificationCore.cancel(_advanceId(accountId));
  }

  Future<void> cancelAll() async {
    await _ensureInit();
    await NotificationCore.cancelRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'credit:',
    );
  }

  Future<void> rescheduleAll(List<Account> accounts, {int leadDays = 2}) async {
    await _ensureInit();
    await NotificationCore.purgeRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'credit:',
    );
    if (!(await hasPermission())) return;
    for (final acc in accounts) {
      if (acc.type == 'credit' &&
          acc.creditReminderEnabled &&
          acc.dueDay != null &&
          acc.balance < 0) {
        await _scheduleOnly(acc, leadDays: leadDays);
      }
    }
  }
}
