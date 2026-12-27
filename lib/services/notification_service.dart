// lib/services/notification_service.dart
//
// Singleton notification service for RECURRING PAYMENT reminders only.
// Lent/borrowed money reminders are handled by LendedNotificationService.
// Shares NotificationCore's single plugin instance so warm deep-link callbacks
// are never overwritten.

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/service_localizations.dart';
import 'notification_core.dart';

class NotificationService {
  // Singleton
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  static const int rangeStart = 100000;
  static const int rangeEnd = 899999;

  static const _channelId = 'expensy_recurring';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_recurring_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_recurring_desc;

  bool _initialized = false;

  // ── Initialization ──────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;
    final ready = await NotificationCore.ensureInitialized();
    if (!ready) return;
    await NotificationCore.createChannel(AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    ));
    _initialized = true;
  }

  // ── Permissions ─────────────────────────────────────────────────────────

  /// Request POST_NOTIFICATIONS (Android 13+) and SCHEDULE_EXACT_ALARM
  /// (Android 12+). Returns true when the app can post notifications.
  Future<bool> requestPermissions() =>
      NotificationCore.requestPermissions(exactAlarms: true);

  /// Whether the app currently holds notification permission.
  Future<bool> hasPermission() => NotificationCore.hasPermission();

  // ── Scheduling ──────────────────────────────────────────────────────────

  /// Schedule up to two notifications for [r]:
  ///   1. On-due-date notification at [r.reminderTime] on [r.nextDate].
  ///   2. (when [r.earlyReminderEnabled]) an advance notification at the same
  ///      time [leadDays] days before [r.nextDate].
  Future<void> scheduleReminder(
    RecurringPayment r,
    String mainCurrency, {
    int leadDays = 2,
  }) async {
    await cancelReminder(r.id);
    if (!r.reminderEnabled || r.isEnded || r.isInstallmentEnded) return;
    await _ensureInit();
    await _scheduleOnly(r, mainCurrency, leadDays: leadDays);
  }

  Future<void> _scheduleOnly(
    RecurringPayment r,
    String mainCurrency, {
    int leadDays = 2,
  }) async {
    final parsed = NotificationCore.parseHourMinute(r.reminderTime);
    final emoji = r.isTransfer
        ? '\u{1F504}'
        : (r.paymentType == 'expense' ? '\u{1F4B8}' : '\u{1F4B0}');
    final amount = formatAmount(r.amount, mainCurrency);
    final details = _buildDetails();
    final loc = ServiceLocalizations.current;

    // ── 1. On-due-date notification ──────────────────────────────────────
    final tzDate = NotificationCore.toUtcTZDate(
      r.nextDate,
      parsed.hour,
      parsed.minute,
    );
    if (tzDate != null) {
      final body = r.isTransfer
          ? loc.notif_recurringTransferBody(amount)
          : (r.paymentType == 'expense'
              ? loc.notif_recurringExpenseBody(amount)
              : loc.notif_recurringIncomeBody(amount));
      await NotificationCore.scheduleWithFallback(
        id: _notifId(r.id),
        title: '$emoji ${r.name}',
        body: body,
        scheduledDate: tzDate,
        notificationDetails: details,
        payload: 'recurring:${r.id}',
      );
    }

    // ── 2. Advance notification (leadDays before due date) ────────────────
    if (r.earlyReminderEnabled && leadDays > 0) {
      final advanceDay =
          NotificationCore.subtractDaysCalendar(r.nextDate, leadDays);
      final advTzDate = NotificationCore.toUtcTZDate(
        advanceDay,
        parsed.hour,
        parsed.minute,
      );
      if (advTzDate != null) {
        final body = r.isTransfer
            ? loc.notif_recurringTransferDueSoonBody(amount)
            : (r.paymentType == 'expense'
                ? loc.notif_recurringExpenseDueSoonBody(amount)
                : loc.notif_recurringIncomeDueSoonBody(amount));
        await NotificationCore.scheduleWithFallback(
          id: _advanceId(r.id),
          title: '$emoji ${r.name}',
          body: body,
          scheduledDate: advTzDate,
          notificationDetails: details,
          payload: 'recurring:${r.id}',
        );
      }
    }
  }

  /// Cancel both the on-day and the advance notification for [paymentId],
  /// including any orphaned alarms scheduled under legacy random hashCode IDs.
  Future<void> cancelReminder(String paymentId) async {
    await _ensureInit();
    await NotificationCore.cancel(_notifId(paymentId));
    await NotificationCore.cancel(_advanceId(paymentId));
    await NotificationCore.cancelByPayloads(
      [paymentId, 'recurring:$paymentId'],
    );
  }

  /// Cancels all pending recurring notifications in range 100,000..899,999.
  Future<void> cancelAll() async {
    await _ensureInit();
    await NotificationCore.cancelRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'recurring:',
    );
  }

  /// Purge all pending recurring payment notifications (range 100,000..899,999
  /// and matching payloads) once and reschedule only enabled, non-ended ones.
  Future<void> rescheduleAll(
    List<RecurringPayment> payments,
    String mainCurrency, {
    String Function(RecurringPayment)? currencyOf,
    int leadDays = 2,
  }) async {
    await _ensureInit();
    await NotificationCore.purgeRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'recurring:',
    );
    for (final r in payments
        .where((p) => p.reminderEnabled && !p.isEnded && !p.isInstallmentEnded)) {
      final cur = currencyOf?.call(r) ?? mainCurrency;
      await _scheduleOnly(r, cur, leadDays: leadDays);
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  /// Deterministic polynomial hash — delegates to [NotificationCore.stableHash].
  static int stableHash(String input) => NotificationCore.stableHash(input);

  @visibleForTesting
  int debugNotifId(String paymentId) => _notifId(paymentId);

  @visibleForTesting
  int debugAdvanceId(String paymentId) => _advanceId(paymentId);

  /// Stable positive int ID derived from the payment UUID (range 100,000..499,999).
  int _notifId(String paymentId) =>
      100000 + (stableHash(paymentId) % 400000);

  /// Stable positive int ID for the advance notification (range 500,000..899,999).
  int _advanceId(String paymentId) =>
      500000 + (stableHash('${paymentId}_adv') % 400000);

  NotificationDetails _buildDetails() => NotificationDetails(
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
    if (!_initialized) await initialize();
  }
}
