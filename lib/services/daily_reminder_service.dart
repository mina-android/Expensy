// lib/services/daily_reminder_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../utils/service_localizations.dart';
import 'notification_core.dart';

class DailyReminderService {
  static final DailyReminderService _instance =
      DailyReminderService._internal();
  factory DailyReminderService() => _instance;
  DailyReminderService._internal();

  static const int dailyReminderId = 999999; // Stable ID
  static const _channelId = 'expensy_daily_reminder';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_daily_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_daily_desc;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    final ready = await NotificationCore.ensureInitialized();
    if (!ready) return;
    _initialized = true;
  }

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  Future<void> requestPermissions() async {
    await _ensureInit();
    await NotificationCore.requestPermissions(exactAlarms: true);
  }

  Future<bool> hasPermission() async {
    await _ensureInit();
    return NotificationCore.hasPermission();
  }

  tz.TZDateTime _nextDailyUtcTZDate(int hour, int minute) {
    NotificationCore.ensureTimeZones();
    final nowLocal = DateTime.now();
    var localTarget =
        DateTime(nowLocal.year, nowLocal.month, nowLocal.day, hour, minute);

    // If passed for today in local time, advance by 1 local calendar day
    if (!localTarget.isAfter(nowLocal)) {
      localTarget = DateTime(
        nowLocal.year,
        nowLocal.month,
        nowLocal.day + 1,
        hour,
        minute,
      );
    }

    final utc = localTarget.subtract(localTarget.timeZoneOffset);
    return tz.TZDateTime.utc(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
    );
  }

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      playSound: true,
      enableVibration: true,
      styleInformation: BigTextStyleInformation(''),
    ),
  );

  Future<void> scheduleDailyReminder(String timeString) async {
    await _ensureInit();
    if (!(await hasPermission())) return;

    final parts = timeString.split(':');
    if (parts.length != 2) return;
    final parsed = NotificationCore.parseHourMinute(
      timeString,
      defaultHour: 22,
      defaultMinute: 0,
    );

    final scheduledDate = _nextDailyUtcTZDate(parsed.hour, parsed.minute);
    final loc = ServiceLocalizations.current;

    await NotificationCore.scheduleWithFallback(
      id: dailyReminderId,
      title: loc.notif_dailyReminderTitle,
      body: loc.notif_dailyReminderBody,
      scheduledDate: scheduledDate,
      notificationDetails: _details,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async {
    await _ensureInit();
    await NotificationCore.cancel(dailyReminderId);
  }
}
