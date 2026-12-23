// lib/services/notification_service.dart
//
// Singleton notification service for RECURRING PAYMENT reminders only.
// Lent/borrowed money reminders are handled by the separate
// LendedNotificationService (lended_notification_service.dart).
//
// Uses Dart's built-in DateTime.timeZoneOffset to compute the correct UTC
// moment without needing flutter_timezone (which has a Kotlin 2.x
// incompatibility). On Android, AlarmManager stores absolute epoch
// milliseconds, so a correctly-computed TZDateTime.utc(...) fires at the
// right local wall-clock time regardless of the IANA location name.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/service_localizations.dart';

class NotificationService {
  // Singleton
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'expensy_recurring';
  static const _channelName = 'Recurring Payment Reminders';
  static const _channelDesc =
      'Reminders for your scheduled recurring payments and income';

  // ── Initialization ──────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;

    // Load timezone definitions. We don't need setLocalLocation() because
    // _toUtcTZDate() converts local times to UTC using the device offset directly.
    try {
      tz_data.initializeTimeZones();

      const androidSettings =
          AndroidInitializationSettings('ic_notification');
      await _plugin
          .initialize(settings: const InitializationSettings(android: androidSettings));
      _initialized = true;

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        await android.createNotificationChannel(const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ));
        await android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_backup',
          'Automatic Backup Alerts',
          description: 'Notifications for automated backup status and error alerts',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ));
      }
    } catch (e) {
      debugPrint('Notification initialize warning: $e');
    }
  }

  // ── Permissions ─────────────────────────────────────────────────────────

  /// Request POST_NOTIFICATIONS (Android 13+) and SCHEDULE_EXACT_ALARM
  /// (Android 12+). Returns true when the app can post notifications.
  Future<bool> requestPermissions() async {
    if (!Platform.isAndroid) return false;
    await _ensureInit();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;

    final notifGranted =
        await android.requestNotificationsPermission() ?? false;
    if (notifGranted) await android.requestExactAlarmsPermission();
    return notifGranted;
  }

  /// Whether the app currently holds notification permission.
  Future<bool> hasPermission() async {
    if (!Platform.isAndroid) return false;
    await _ensureInit();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.areNotificationsEnabled() ?? false;
  }

  // ── Scheduling ──────────────────────────────────────────────────────────

  /// Schedule up to two notifications for [r]:
  ///   1. On-due-date notification at [r.reminderTime] on [r.nextDate].
  ///   2. (when [r.earlyReminderEnabled]) an advance notification at the same
  ///      time 2 days before [r.nextDate].
  Future<void> scheduleReminder(
    RecurringPayment r,
    String mainCurrency, {
    int leadDays = 2,
  }) async {
    await cancelReminder(r.id);
    if (!r.reminderEnabled) return;
    await _ensureInit();

    if (r.isEnded || r.isInstallmentEnded) return;

    final parts = r.reminderTime.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    final emoji = r.isTransfer
        ? '\u{1F504}'
        : (r.paymentType == 'expense' ? '\u{1F4B8}' : '\u{1F4B0}');
    final amount = formatAmount(r.amount, mainCurrency);
    final details = _buildDetails();

    final loc = ServiceLocalizations.current;

    // ── 1. On-due-date notification ──────────────────────────────────────
    final tzDate = _toUtcTZDate(r.nextDate, hour, minute);
    if (tzDate != null) {
      final body = r.isTransfer
          ? loc.notif_recurringTransferBody(amount)
          : (r.paymentType == 'expense'
              ? loc.notif_recurringExpenseBody(amount)
              : loc.notif_recurringIncomeBody(amount));
      try {
        await _plugin.zonedSchedule(
          id: _notifId(r.id),
          title: '$emoji ${r.name}',
          body: body,
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: 'recurring:${r.id}',
        );
      } catch (e) {
        debugPrint('Notification scheduleReminder warning: $e');
      }
    }

    // ── 2. Advance notification (leadDays before due date) ────────────────
    if (r.earlyReminderEnabled && leadDays > 0) {
      final advanceDay = r.nextDate.subtract(Duration(days: leadDays));
      final advTzDate = _toUtcTZDate(advanceDay, hour, minute);
      if (advTzDate != null) {
        final body = r.isTransfer
            ? loc.notif_recurringTransferDueSoonBody(amount)
            : (r.paymentType == 'expense'
                ? loc.notif_recurringExpenseDueSoonBody(amount)
                : loc.notif_recurringIncomeDueSoonBody(amount));
        try {
          await _plugin.zonedSchedule(
            id: _advanceId(r.id),
            title: '$emoji ${r.name}',
            body: body,
            scheduledDate: advTzDate,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            payload: 'recurring:${r.id}',
          );
        } catch (e) {
          debugPrint('Notification scheduleAdvanceReminder warning: $e');
        }
      }
    }
  }

  /// Cancel both the on-day and the advance notification for [paymentId],
  /// including any orphaned alarms scheduled under legacy random hashCode IDs.
  Future<void> cancelReminder(String paymentId) async {
    try {
      await _ensureInit();
      await _plugin.cancel(id: _notifId(paymentId));
      await _plugin.cancel(id: _advanceId(paymentId));
      final pending = await _plugin.pendingNotificationRequests();
      for (final req in pending) {
        final payload = req.payload ?? '';
        if (payload == paymentId || payload == 'recurring:$paymentId') {
          await _plugin.cancel(id: req.id);
        }
      }
    } catch (e) {
      debugPrint('Notification cancelReminder warning: $e');
    }
  }

  /// Purge all pending recurring payment notifications (range 100,000..899,999
  /// and matching payloads) and reschedule only enabled, non-ended ones.
  Future<void> rescheduleAll(
    List<RecurringPayment> payments,
    String mainCurrency, {
    String Function(RecurringPayment)? currencyOf,
    int leadDays = 2,
  }) async {
    try {
      await _ensureInit();
      final pending = await _plugin.pendingNotificationRequests();
      for (final req in pending) {
        final inRange = req.id >= 100000 && req.id <= 899999;
        final isRecPayload = (req.payload ?? '').startsWith('recurring:');
        if (inRange || isRecPayload) {
          await _plugin.cancel(id: req.id);
        }
      }
      for (final r in payments) {
        await _plugin.cancel(id: _notifId(r.id));
        await _plugin.cancel(id: _advanceId(r.id));
      }
      for (final r in payments.where((p) => p.reminderEnabled && !p.isEnded && !p.isInstallmentEnded)) {
        final cur = currencyOf?.call(r) ?? mainCurrency;
        await scheduleReminder(r, cur, leadDays: leadDays);
      }
    } catch (e) {
      debugPrint('Notification rescheduleAll warning: $e');
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  /// Convert a local date + hour + minute into a UTC-based TZDateTime so the
  /// alarm fires at the correct wall-clock time without needing the IANA
  /// timezone name (avoids flutter_timezone Kotlin incompatibility).
  ///
  /// Returns null if the computed moment is already in the past.
  tz.TZDateTime? _toUtcTZDate(DateTime date, int hour, int minute) {
    // Build the target moment in local time (no timezone info yet).
    final local = DateTime(date.year, date.month, date.day, hour, minute);

    // Shift to UTC by subtracting the local time's offset (fixes DST bugs).
    final offset = local.timeZoneOffset;
    final utc = local.subtract(offset);

    final tzDate = tz.TZDateTime.utc(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
    );

    // Return null (skip scheduling) if the moment has already passed.
    if (tzDate.isBefore(tz.TZDateTime.now(tz.UTC))) return null;
    return tzDate;
  }

  /// Deterministic polynomial hash — unlike Dart's String.hashCode, produces
  /// identical values across app restarts and background isolates.
  static int stableHash(String input) {
    var hash = 0;
    for (var i = 0; i < input.length; i++) {
      hash = (31 * hash + input.codeUnitAt(i)) & 0x0FFFFFFF;
    }
    return hash;
  }

  @visibleForTesting
  int debugNotifId(String paymentId) => _notifId(paymentId);

  @visibleForTesting
  int debugAdvanceId(String paymentId) => _advanceId(paymentId);

  /// Stable positive int ID derived from the payment UUID (range 100,000..499,999).
  int _notifId(String paymentId) =>
      100000 + (stableHash(paymentId) % 400000);

  /// Stable positive int ID for the 2-days-before advance notification (range 500,000..899,999).
  /// Uses a distinct partition & suffix so it never collides with [_notifId] or other services.
  int _advanceId(String paymentId) =>
      500000 + (stableHash('${paymentId}_adv') % 400000);

  /// Builds the shared [NotificationDetails] for recurring payment reminders.
  NotificationDetails _buildDetails() => const NotificationDetails(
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

  Future<void> _ensureInit() async {
    try {
      if (!_initialized) await initialize();
    } catch (e) {
      debugPrint('Notification _ensureInit warning: $e');
    }
  }
}
