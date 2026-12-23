// lib/services/invoice_warranty_reminder_service.dart
// note: Deterministic warranty expiry reminders for the standalone Invoices Vault.
// Uses disjoint notification ID ranges 4,500,000..4,899,999 (on-day) and
// 4,900,000..5,299,999 (7 days before) so it never collides with other services.
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';

class InvoiceWarrantyReminderService {
  static final InvoiceWarrantyReminderService _instance =
      InvoiceWarrantyReminderService._();
  factory InvoiceWarrantyReminderService() => _instance;
  InvoiceWarrantyReminderService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'expensy_invoices';
  static const _channelName = 'Warranty Reminders';
  static const _channelDesc =
      'Reminders before purchased item warranties expire';

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('ic_notification');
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
        playSound: true,
      ));
    } catch (e) {
      debugPrint('InvoiceWarrantyReminderService init warning: $e');
    }
  }

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  static int _stableHash(String input) {
    var hash = 0;
    for (var i = 0; i < input.length; i++) {
      hash = (31 * hash + input.codeUnitAt(i)) & 0x0FFFFFFF;
    }
    return hash;
  }

  int _onDayId(String id) => 4500000 + (_stableHash('inv_$id') % 400000);
  int _earlyId(String id) => 4900000 + (_stableHash('inv_early_$id') % 400000);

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

  NotificationDetails _details() => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
        ),
      );

  Future<void> scheduleReminder(Invoice inv, {int leadDays = 7}) async {
    await cancelReminder(inv.id);
    if (!inv.warrantyReminderEnabled || inv.warrantyEndDate == null) return;
    await _ensureInit();
    if (!_initialized) return;

    final endDate = inv.warrantyEndDate!;
    final onDayTz = _toUtcTZDate(endDate, 9, 0);
    if (onDayTz != null) {
      await _scheduleWithFallback(
        id: _onDayId(inv.id),
        title: 'Warranty expires today: ${inv.title}',
        body: inv.vendor.isNotEmpty
            ? 'Your warranty from ${inv.vendor} ends today.'
            : 'Your warranty period ends today.',
        scheduledDate: onDayTz,
        payload: 'invoice:${inv.id}',
      );
    }

    if (leadDays > 0) {
      final earlyTz =
          _toUtcTZDate(endDate.subtract(Duration(days: leadDays)), 9, 0);
      if (earlyTz != null) {
        await _scheduleWithFallback(
          id: _earlyId(inv.id),
          title: 'Warranty expiring soon: ${inv.title}',
          body: '$leadDays day${leadDays == 1 ? '' : 's'} remaining on your warranty.',
          scheduledDate: earlyTz,
          payload: 'invoice:${inv.id}',
        );
      }
    }
  }

  Future<void> _scheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String payload,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: _details(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      } catch (_) {}
    }
  }

  Future<void> cancelReminder(String invoiceId) async {
    try {
      await _ensureInit();
      if (!_initialized) return;
      await _plugin.cancel(id: _onDayId(invoiceId));
      await _plugin.cancel(id: _earlyId(invoiceId));
    } catch (_) {}
  }

  Future<void> rescheduleAll(List<Invoice> invoices,
      {int leadDays = 7}) async {
    try {
      await _ensureInit();
      if (!_initialized) return;
      final pending = await _plugin.pendingNotificationRequests();
      for (final req in pending) {
        final inRange = req.id >= 4500000 && req.id <= 5299999;
        final isPayload = (req.payload ?? '').startsWith('invoice:');
        if (inRange || isPayload) {
          await _plugin.cancel(id: req.id);
        }
      }
      for (final inv in invoices) {
        if (inv.warrantyReminderEnabled && inv.warrantyEndDate != null) {
          await scheduleReminder(inv, leadDays: leadDays);
        }
      }
    } catch (_) {}
  }
}
