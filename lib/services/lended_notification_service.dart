// lib/services/lended_notification_service.dart
//
// Standalone notification service for lent/borrowed money due-date reminders.
// Shares NotificationCore's single plugin instance so warm deep-link callbacks
// are never overwritten.

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/service_localizations.dart';
import 'notification_core.dart';

class LendedNotificationService {
  // ── Singleton ────────────────────────────────────────────────────────────
  static final LendedNotificationService _instance =
      LendedNotificationService._();
  factory LendedNotificationService() => _instance;
  LendedNotificationService._();

  static const int rangeStart = 3500000;
  static const int rangeEnd = 3899999;

  // ── Channel constants ────────────────────────────────────────────────────
  static const _channelId = 'expensy_lended';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_lended_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_lended_desc;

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

  Future<bool> requestPermissions() =>
      NotificationCore.requestPermissions(exactAlarms: true);

  Future<bool> hasPermission() => NotificationCore.hasPermission();

  // ── Scheduling ──────────────────────────────────────────────────────────

  /// Schedule a reminder for a lent/borrowed record on its due date.
  Future<void> scheduleLendedReminder(
    LendedMoney l,
    String mainCurrency, {
    required String personName,
  }) async {
    await cancelLendedReminder(l.id);
    if (!l.reminderEnabled || l.isSettled || l.dueDate == null) return;
    await _ensureInit();
    await _scheduleOnly(l, mainCurrency, personName: personName);
  }

  Future<void> _scheduleOnly(
    LendedMoney l,
    String mainCurrency, {
    required String personName,
  }) async {
    if (l.dueDate == null) return;
    final parsed = NotificationCore.parseHourMinute(l.reminderTime);
    final emoji = l.type == 'lent' ? '\u{1F4B8}' : '\u{1F4B0}';
    final amount = formatAmount(l.amount, mainCurrency);

    final tzDate = NotificationCore.toUtcTZDate(
      l.dueDate!,
      parsed.hour,
      parsed.minute,
    );
    if (tzDate == null) return;

    final loc = ServiceLocalizations.current;
    final body = l.type == 'lent'
        ? loc.notif_lendedLentDueBody(amount, personName)
        : loc.notif_lendedBorrowedDueBody(amount, personName);

    await NotificationCore.scheduleWithFallback(
      id: _notifId(l.id),
      title: loc.notif_lendedDueTitle(emoji, personName),
      body: body,
      scheduledDate: tzDate,
      notificationDetails: _details,
      payload: 'lended:${l.id}',
    );
  }

  /// Cancel the lended reminder for [lendedId], including legacy orphaned IDs.
  Future<void> cancelLendedReminder(String lendedId) async {
    await _ensureInit();
    await NotificationCore.cancel(_notifId(lendedId));
    await NotificationCore.cancelByPayloads([lendedId, 'lended:$lendedId']);
  }

  /// Cancels all pending lended notifications (range 3,500,000..3,899,999).
  Future<void> cancelAll() async {
    await _ensureInit();
    await NotificationCore.cancelRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'lended:',
    );
  }

  /// Cancel all pending lended notifications (range 3,500,000..3,899,999) once
  /// and reschedule only enabled, unsettled ones with a future due date.
  Future<void> rescheduleAllLended(
    List<LendedMoney> lended,
    String mainCurrency, {
    String Function(String personId)? personNameOf,
    String Function(LendedMoney l)? currencyOf,
  }) async {
    await _ensureInit();
    await NotificationCore.purgeRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'lended:',
    );
    for (final l in lended
        .where((l) => l.reminderEnabled && !l.isSettled && l.dueDate != null)) {
      await _scheduleOnly(
        l,
        currencyOf?.call(l) ?? mainCurrency,
        personName: personNameOf?.call(l.personId) ?? '',
      );
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  @visibleForTesting
  int debugNotifId(String lendedId) => _notifId(lendedId);

  /// Stable positive int ID for lended notifications (range 3,500,000..3,899,999).
  int _notifId(String lendedId) =>
      rangeStart + (NotificationCore.stableHash('lended_$lendedId') % 400000);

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

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }
}
