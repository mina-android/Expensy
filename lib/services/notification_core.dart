// lib/services/notification_core.dart
// note: Shared singleton plugin, timezone guard, deterministic hash, DST-safe
// date math, safe fallback scheduling, and range-purge helpers for all Expensy
// notification services.
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../utils/service_localizations.dart';

class NotificationCore {
  NotificationCore._();

  static final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  static bool _tzInitialized = false;
  static bool _pluginInitialized = false;

  /// Callback invoked when the user taps a notification while the app is alive.
  static void Function(String payload)? onNotificationTap;

  /// Launch payload buffered if the app was cold-started from a notification
  /// before the UI shell registered [onNotificationTap].
  static String? pendingLaunchPayload;

  /// Returns whether the shared plugin has been initialized.
  static bool get isInitialized => _pluginInitialized;

  /// Initializes timezone database exactly once across the entire process.
  static void ensureTimeZones() {
    if (_tzInitialized) return;
    try {
      tz_data.initializeTimeZones();
      _tzInitialized = true;
    } catch (e) {
      debugPrint('NotificationCore ensureTimeZones warning: $e');
    }
  }

  /// Initializes the single shared [FlutterLocalNotificationsPlugin] once,
  /// preserving [onDidReceiveNotificationResponse] so individual services
  /// never wipe warm notification deep-link callbacks.
  static Future<bool> ensureInitialized({bool checkLaunchDetails = false}) async {
    ensureTimeZones();
    if (_pluginInitialized) return true;

    try {
      const androidSettings = AndroidInitializationSettings('ic_notification');
      const initSettings = InitializationSettings(android: androidSettings);
      await plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            final handler = onNotificationTap;
            if (handler != null) {
              handler(payload);
            } else {
              pendingLaunchPayload = payload;
            }
          }
        },
      );
      _pluginInitialized = true;

      if (checkLaunchDetails) {
        try {
          final launch = await plugin.getNotificationAppLaunchDetails();
          if (launch?.didNotificationLaunchApp == true) {
            final p = launch?.notificationResponse?.payload;
            if (p != null && p.isNotEmpty) {
              pendingLaunchPayload = p;
            }
          }
        } catch (e) {
          debugPrint('NotificationCore launch details warning: $e');
        }
      }
      return true;
    } catch (e) {
      debugPrint('NotificationCore ensureInitialized warning: $e');
      return false;
    }
  }

  /// Builds the full list of Android notification channels.
  static List<AndroidNotificationChannel> buildAndroidChannels() {
    final l10n = ServiceLocalizations.current;
    return [
        AndroidNotificationChannel(
          'expensy_recurring',
          l10n.notifChannel_recurring_name,
          description: l10n.notifChannel_recurring_desc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
        AndroidNotificationChannel(
          'expensy_lended',
          l10n.notifChannel_lended_name,
          description: l10n.notifChannel_lended_desc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
        AndroidNotificationChannel(
          'expensy_budget',
          l10n.notifChannel_budget_name,
          description: l10n.notifChannel_budget_desc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          'expensy_daily_reminder',
          l10n.notifChannel_daily_name,
          description: l10n.notifChannel_daily_desc,
          importance: Importance.high,
          playSound: true,
        ),
        AndroidNotificationChannel(
          'expensy_loans',
          l10n.notifChannel_loans_name,
          description: l10n.notifChannel_loans_desc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          'expensy_credit',
          l10n.notifChannel_credit_name,
          description: l10n.notifChannel_credit_desc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          'expensy_certificates',
          l10n.notifChannel_certificates_name,
          description: l10n.notifChannel_certificates_desc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          'expensy_invoices',
          l10n.notifChannel_invoices_name,
          description: l10n.notifChannel_invoices_desc,
          importance: Importance.high,
          playSound: true,
        ),
        AndroidNotificationChannel(
          'expensy_backup',
          l10n.notifChannel_backup_name,
          description: l10n.notifChannel_backup_desc,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      ];
  }

  /// Registers or updates a single Android notification channel safely.
  static Future<void> createChannel(AndroidNotificationChannel channel) async {
    try {
      final ready = await ensureInitialized();
      if (!ready) return;
      final android = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(channel);
    } catch (e) {
      debugPrint('NotificationCore createChannel warning: $e');
    }
  }

  /// Registers or updates multiple Android notification channels safely.
  static Future<void> createChannels(
    List<AndroidNotificationChannel> channels,
  ) async {
    try {
      final ready = await ensureInitialized();
      if (!ready) return;
      final android = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return;
      await Future.wait(channels.map(android.createNotificationChannel));
    } catch (e) {
      debugPrint('NotificationCore createChannels warning: $e');
    }
  }

  /// Whether the app currently holds Android notification permission.
  /// Returns false on non-Android platforms and in headless unit tests.
  static Future<bool> hasPermission() async {
    try {
      if (!Platform.isAndroid) return false;
      final ready = await ensureInitialized();
      if (!ready) return false;
      final android = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return (await android?.areNotificationsEnabled()) ?? false;
    } catch (e) {
      debugPrint('NotificationCore hasPermission warning: $e');
      return false;
    }
  }

  /// Requests POST_NOTIFICATIONS (Android 13+) and optionally
  /// SCHEDULE_EXACT_ALARM (Android 12+). Returns false on failure/headless tests.
  static Future<bool> requestPermissions({bool exactAlarms = false}) async {
    try {
      if (!Platform.isAndroid) return false;
      final ready = await ensureInitialized();
      if (!ready) return false;
      final android = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return false;

      final notifGranted =
          (await android.requestNotificationsPermission()) ?? false;
      if (notifGranted && exactAlarms) {
        try {
          await android.requestExactAlarmsPermission();
        } catch (_) {}
      }
      return notifGranted;
    } catch (e) {
      debugPrint('NotificationCore requestPermissions warning: $e');
      return false;
    }
  }

  /// Deterministic polynomial hash — produces identical non-negative 28-bit
  /// values across app restarts, isolates, and architectures.
  static int stableHash(String input) {
    var hash = 0;
    for (var i = 0; i < input.length; i++) {
      hash = (31 * hash + input.codeUnitAt(i)) & 0x0FFFFFFF;
    }
    return hash;
  }

  /// Parses `"HH:mm"` strings safely into `(hour, minute)`.
  static ({int hour, int minute}) parseHourMinute(
    String timeString, {
    int defaultHour = 9,
    int defaultMinute = 0,
  }) {
    final parts = timeString.split(':');
    final hour = int.tryParse(parts[0]) ?? defaultHour;
    final minute =
        parts.length > 1 ? (int.tryParse(parts[1]) ?? defaultMinute) : defaultMinute;
    return (hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
  }

  /// Subtracts [days] by calendar date rather than fixed 24h duration,
  /// preventing 1-hour shifts across DST spring-forward/fall-back transitions.
  static DateTime subtractDaysCalendar(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day - days);
  }

  /// Converts a local calendar date + wall-clock [hour]:[minute] into a UTC
  /// [tz.TZDateTime] using the target moment's local timezone offset.
  ///
  /// Returns `null` when the target moment is already before [nowOverride]
  /// (or current time when [nowOverride] is null).
  static tz.TZDateTime? toUtcTZDate(
    DateTime date,
    int hour,
    int minute, {
    DateTime? nowOverride,
  }) {
    ensureTimeZones();
    final local = DateTime(date.year, date.month, date.day, hour, minute);
    final utc = local.subtract(local.timeZoneOffset);
    final tzDate = tz.TZDateTime.utc(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
    );

    if (nowOverride != null) {
      final nowUtc = nowOverride.isUtc
          ? tz.TZDateTime.from(nowOverride, tz.UTC)
          : tz.TZDateTime.from(nowOverride.subtract(nowOverride.timeZoneOffset), tz.UTC);
      if (tzDate.isBefore(nowUtc)) return null;
      return tzDate;
    }

    if (tzDate.isBefore(tz.TZDateTime.now(tz.UTC))) return null;
    return tzDate;
  }

  /// Schedules a notification trying [preferredMode] (defaults to
  /// [AndroidScheduleMode.exactAllowWhileIdle]) first, falling back cleanly to
  /// [AndroidScheduleMode.inexactAllowWhileIdle] on [PlatformException] or error.
  /// Safely swallows exceptions in headless test environments.
  static Future<bool> scheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
    AndroidScheduleMode preferredMode = AndroidScheduleMode.exactAllowWhileIdle,
  }) async {
    final ready = await ensureInitialized();
    if (!ready) return false;

    try {
      await plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: preferredMode,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
      return true;
    } on PlatformException catch (e) {
      debugPrint(
        'NotificationCore schedule ($preferredMode) PlatformException: $e',
      );
      if (preferredMode == AndroidScheduleMode.inexactAllowWhileIdle) {
        return false;
      }
    } catch (e) {
      debugPrint('NotificationCore schedule ($preferredMode) warning: $e');
      if (preferredMode == AndroidScheduleMode.inexactAllowWhileIdle) {
        return false;
      }
    }

    try {
      await plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
      return true;
    } catch (e) {
      debugPrint('NotificationCore fallback schedule warning: $e');
      return false;
    }
  }

  /// Displays an immediate notification safely.
  static Future<bool> show({
    required int id,
    required String title,
    required String body,
    required NotificationDetails notificationDetails,
    String? payload,
  }) async {
    try {
      final ready = await ensureInitialized();
      if (!ready) return false;
      await plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: notificationDetails,
        payload: payload,
      );
      return true;
    } catch (e) {
      debugPrint('NotificationCore show warning: $e');
      return false;
    }
  }

  /// Cancels a single notification ID safely.
  static Future<void> cancel(int id) async {
    try {
      final ready = await ensureInitialized();
      if (!ready) return;
      await plugin.cancel(id: id);
    } catch (e) {
      debugPrint('NotificationCore cancel($id) warning: $e');
    }
  }

  /// Cancels all pending notifications whose ID lies in [[start], [end]]
  /// inclusive or whose payload starts with [payloadPrefix] (or matches any
  /// entry in [exactPayloads]). Fetches `pendingNotificationRequests()` once.
  static Future<void> purgeRange(
    int start,
    int end, {
    String? payloadPrefix,
    Iterable<String> exactPayloads = const [],
  }) async {
    try {
      final ready = await ensureInitialized();
      if (!ready) return;
      final exactSet = exactPayloads.isEmpty ? null : exactPayloads.toSet();
      final pending = await plugin.pendingNotificationRequests();
      for (final req in pending) {
        final payload = req.payload ?? '';
        final inRange = req.id >= start && req.id <= end;
        final matchesPrefix =
            payloadPrefix != null && payload.startsWith(payloadPrefix);
        final matchesExact = exactSet != null && exactSet.contains(payload);
        if (inRange || matchesPrefix || matchesExact) {
          await plugin.cancel(id: req.id);
        }
      }
    } catch (e) {
      debugPrint('NotificationCore purgeRange($start..$end) warning: $e');
    }
  }

  /// Alias of [purgeRange] for domain-specific settings toggles.
  static Future<void> cancelRange(
    int start,
    int end, {
    String? payloadPrefix,
  }) =>
      purgeRange(start, end, payloadPrefix: payloadPrefix);

  /// Cancels pending notifications matching [exactPayloads] or [payloadPrefix]
  /// (e.g. legacy orphaned hashCode IDs).
  static Future<void> cancelByPayloads(
    Iterable<String> exactPayloads, {
    String? payloadPrefix,
  }) async {
    try {
      final ready = await ensureInitialized();
      if (!ready) return;
      final exactSet = exactPayloads.toSet();
      final pending = await plugin.pendingNotificationRequests();
      for (final req in pending) {
        final payload = req.payload ?? '';
        if (exactSet.contains(payload) ||
            (payloadPrefix != null && payload.startsWith(payloadPrefix))) {
          await plugin.cancel(id: req.id);
        }
      }
    } catch (e) {
      debugPrint('NotificationCore cancelByPayloads warning: $e');
    }
  }
}
