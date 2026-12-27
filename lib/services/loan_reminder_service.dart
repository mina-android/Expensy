// lib/services/loan_reminder_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import '../utils/service_localizations.dart';
import 'date_scheduling.dart';
import 'notification_core.dart';

class LoanReminderService {
  static final LoanReminderService _instance = LoanReminderService._();
  factory LoanReminderService() => _instance;
  LoanReminderService._();

  static const int rangeStart = 2000000;
  static const int rangeEnd = 2399999;

  static const _channelId = 'expensy_loans';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_loans_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_loans_desc;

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

  int _notifId(String loanId) =>
      rangeStart + (NotificationCore.stableHash(loanId) % 400000);

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> scheduleReminder(Loan l) async {
    await cancelReminder(l.id);
    if (!l.reminderEnabled || l.isSettled) return;
    await _ensureInit();
    if (!(await hasPermission())) return;
    await _scheduleOnly(l);
  }

  Future<void> _scheduleOnly(Loan l) async {
    final parsed = NotificationCore.parseHourMinute(l.reminderTime);
    final tzDate = nextMonthlyReminderTzDate(
      dueDay: l.reminderDay,
      daysBefore: 0,
      hour: parsed.hour,
      minute: parsed.minute,
    );
    if (tzDate != null) {
      final loc = ServiceLocalizations.current;
      await NotificationCore.scheduleWithFallback(
        id: _notifId(l.id),
        title: loc.notif_loanPaymentDueTitle,
        body: loc.notif_loanPaymentDueBody(l.name),
        scheduledDate: tzDate,
        notificationDetails: _details,
        payload: 'loan:${l.id}',
      );
    }
  }

  Future<void> cancelReminder(String loanId) async {
    await _ensureInit();
    await NotificationCore.cancel(_notifId(loanId));
  }

  Future<void> cancelAll() async {
    await _ensureInit();
    await NotificationCore.cancelRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'loan:',
    );
  }

  Future<void> rescheduleAllLoans(List<Loan> loans) async {
    await _ensureInit();
    await NotificationCore.purgeRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'loan:',
    );
    if (!(await hasPermission())) return;
    for (final l in loans) {
      if (l.reminderEnabled && !l.isSettled) {
        await _scheduleOnly(l);
      }
    }
  }
}
