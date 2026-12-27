// lib/services/certificate_reminder_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import '../utils/service_localizations.dart';
import 'notification_core.dart';

class CertificateReminderService {
  static final CertificateReminderService _instance =
      CertificateReminderService._();
  factory CertificateReminderService() => _instance;
  CertificateReminderService._();

  static const int rangeStart = 2500000;
  static const int rangeEnd = 3299999;

  static const _channelId = 'expensy_certificates';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_certificates_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_certificates_desc;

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

  int _notifId(String certId, {bool early = false}) {
    final offset = early ? 2900000 : 2500000;
    return offset + (NotificationCore.stableHash(certId) % 400000);
  }

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> scheduleReminder(Certificate c, {int leadDays = 2}) async {
    await cancelReminder(c.id);
    if (!c.reminderEnabled || c.isSettled) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
    if (today.isAfter(endDay)) return;

    await _ensureInit();
    if (!(await hasPermission())) return;
    await _scheduleOnly(c, now: now, leadDays: leadDays);
  }

  Future<void> _scheduleOnly(
    Certificate c, {
    required DateTime now,
    int leadDays = 2,
  }) async {
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
    if (today.isAfter(endDay)) return;

    final nextDate = c.nextCollectionDateAt(now);
    if (nextDate == null) return;

    final parsed = NotificationCore.parseHourMinute(c.reminderTime);
    final loc = ServiceLocalizations.current;

    // Day of payout
    final tzDate =
        NotificationCore.toUtcTZDate(nextDate, parsed.hour, parsed.minute);
    if (tzDate != null) {
      await NotificationCore.scheduleWithFallback(
        id: _notifId(c.id, early: false),
        title: loc.notif_certPayoutDueTitle,
        body: loc.notif_certPayoutBody(c.name),
        scheduledDate: tzDate,
        notificationDetails: _details,
        payload: 'cert:${c.id}',
      );
    }

    // Early reminder (leadDays before payout)
    if (c.reminderEarlyEnabled && leadDays > 0) {
      final earlyDay =
          NotificationCore.subtractDaysCalendar(nextDate, leadDays);
      final earlyDate =
          NotificationCore.toUtcTZDate(earlyDay, parsed.hour, parsed.minute);
      if (earlyDate != null) {
        await NotificationCore.scheduleWithFallback(
          id: _notifId(c.id, early: true),
          title: loc.notif_certPayoutUpcomingTitle,
          body: loc.notif_certPayoutSoonBody(c.name),
          scheduledDate: earlyDate,
          notificationDetails: _details,
          payload: 'cert:${c.id}',
        );
      }
    }
  }

  Future<void> cancelReminder(String certId) async {
    await _ensureInit();
    await NotificationCore.cancel(_notifId(certId, early: false));
    await NotificationCore.cancel(_notifId(certId, early: true));
  }

  Future<void> cancelAll() async {
    await _ensureInit();
    await NotificationCore.cancelRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'cert:',
    );
  }

  Future<void> rescheduleAllCertificates(
    List<Certificate> certs, {
    int leadDays = 2,
  }) async {
    await _ensureInit();
    await NotificationCore.purgeRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'cert:',
    );
    if (!(await hasPermission())) return;
    final now = DateTime.now();
    for (final c in certs) {
      if (c.reminderEnabled && !c.isSettled) {
        await _scheduleOnly(c, now: now, leadDays: leadDays);
      }
    }
  }
}
