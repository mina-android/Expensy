import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';
import '../utils/service_localizations.dart';

class CertificateReminderService {
  static final CertificateReminderService _instance =
      CertificateReminderService._();
  factory CertificateReminderService() => _instance;
  CertificateReminderService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'expensy_certificates';
  static const _channelName = 'Time Deposit Reminders';
  static const _channelDesc = 'Reminders when a certificate or deposit payout is due';

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('ic_notification');
      await _plugin.initialize(
          settings: const InitializationSettings(android: androidSettings));
      _initialized = true;

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.high,
      ));
    } catch (e) {
      debugPrint('CertificateReminderService initialize warning: $e');
    }
  }

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  Future<bool> hasPermission() async {
    await _ensureInit();
    if (!_initialized) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return (await android?.areNotificationsEnabled()) ?? false;
  }

  int _notifId(String certId, {bool early = false}) {
    var hash = 0;
    for (var i = 0; i < certId.length; i++) {
      hash = 31 * hash + certId.codeUnitAt(i);
    }
    final offset = early ? 2900000 : 2500000;
    return offset + ((hash & 0x0FFFFFFF) % 400000);
  }

  tz.TZDateTime? _toUtcTZDate(DateTime date, int hour, int minute) {
    final local = DateTime(date.year, date.month, date.day, hour, minute);
    final utc = local.subtract(local.timeZoneOffset);
    final tzDate = tz.TZDateTime.utc(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
    );
    if (tzDate.isBefore(tz.TZDateTime.now(tz.UTC))) return null;
    return tzDate;
  }

  NotificationDetails _buildDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
  }

  Future<void> scheduleReminder(Certificate c, {int leadDays = 2}) async {
    await cancelReminder(c.id);
    if (!c.reminderEnabled || c.isSettled) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
    if (today.isAfter(endDay)) return;

    await _ensureInit();
    if (!_initialized || !(await hasPermission())) return;

    final nextDate = c.nextCollectionDateAt(now);
    if (nextDate == null) return;

    final parts = c.reminderTime.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    final loc = ServiceLocalizations.current;

    // Day of payout
    final tzDate = _toUtcTZDate(nextDate, hour, minute);
    if (tzDate != null) {
      try {
        await _plugin.zonedSchedule(
          id: _notifId(c.id, early: false),
          title: loc.notif_certPayoutDueTitle,
          body: loc.notif_certPayoutBody(c.name),
          scheduledDate: tzDate,
          notificationDetails: _buildDetails(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: 'cert:${c.id}',
        );
      } catch (_) {}
    }

    // Early reminder (leadDays before payout)
    if (c.reminderEarlyEnabled && leadDays > 0) {
      final earlyDate = _toUtcTZDate(
        nextDate.subtract(Duration(days: leadDays)),
        hour,
        minute,
      );
      if (earlyDate != null) {
        try {
          await _plugin.zonedSchedule(
            id: _notifId(c.id, early: true),
            title: loc.notif_certPayoutUpcomingTitle,
            body: loc.notif_certPayoutSoonBody(c.name),
            scheduledDate: earlyDate,
            notificationDetails: _buildDetails(),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            payload: 'cert:${c.id}',
          );
        } catch (_) {}
      }
    }
  }

  Future<void> cancelReminder(String certId) async {
    await _ensureInit();
    if (!_initialized) return;
    await _plugin.cancel(id: _notifId(certId, early: false));
    await _plugin.cancel(id: _notifId(certId, early: true));
  }

  Future<void> rescheduleAllCertificates(List<Certificate> certs,
      {int leadDays = 2}) async {
    try {
      await _ensureInit();
      if (!_initialized) return;
      final pending = await _plugin.pendingNotificationRequests();
      for (final req in pending) {
        final inRange = req.id >= 2500000 && req.id <= 3299999;
        final isPayload = (req.payload ?? '').startsWith('cert:');
        if (inRange || isPayload) {
          await _plugin.cancel(id: req.id);
        }
      }
      for (final c in certs) {
        if (c.reminderEnabled && !c.isSettled) {
          await scheduleReminder(c, leadDays: leadDays);
        }
      }
    } catch (_) {}
  }
}
