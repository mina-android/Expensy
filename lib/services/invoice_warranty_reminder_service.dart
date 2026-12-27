// lib/services/invoice_warranty_reminder_service.dart
// note: Deterministic warranty expiry reminders for the standalone Invoices Vault.
// Uses disjoint notification ID ranges 4,500,000..4,899,999 (on-day) and
// 4,900,000..5,299,999 (lead days before) so it never collides with other services.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import '../utils/service_localizations.dart';
import 'notification_core.dart';

class InvoiceWarrantyReminderService {
  static final InvoiceWarrantyReminderService _instance =
      InvoiceWarrantyReminderService._();
  factory InvoiceWarrantyReminderService() => _instance;
  InvoiceWarrantyReminderService._();

  static const int rangeStart = 4500000;
  static const int rangeEnd = 5299999;

  static const _channelId = 'expensy_invoices';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_invoices_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_invoices_desc;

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
      playSound: true,
    ));
    _initialized = true;
  }

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  int _onDayId(String id) =>
      4500000 + (NotificationCore.stableHash('inv_$id') % 400000);
  int _earlyId(String id) =>
      4900000 + (NotificationCore.stableHash('inv_early_$id') % 400000);

  static NotificationDetails get _details => NotificationDetails(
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
    await _scheduleOnly(inv, leadDays: leadDays);
  }

  Future<void> _scheduleOnly(Invoice inv, {int leadDays = 7}) async {
    final endDate = inv.warrantyEndDate;
    if (endDate == null) return;

    final loc = ServiceLocalizations.current;

    final onDayTz = NotificationCore.toUtcTZDate(endDate, 9, 0);
    if (onDayTz != null) {
      await NotificationCore.scheduleWithFallback(
        id: _onDayId(inv.id),
        title: loc.notif_warrantyExpiresTodayTitle(inv.title),
        body: inv.vendor.isNotEmpty
            ? loc.notif_warrantyExpiresTodayVendorBody(inv.vendor)
            : loc.notif_warrantyExpiresTodayBody,
        scheduledDate: onDayTz,
        notificationDetails: _details,
        payload: 'invoice:${inv.id}',
      );
    }

    if (leadDays > 0) {
      final earlyDay = NotificationCore.subtractDaysCalendar(endDate, leadDays);
      final earlyTz = NotificationCore.toUtcTZDate(earlyDay, 9, 0);
      if (earlyTz != null) {
        await NotificationCore.scheduleWithFallback(
          id: _earlyId(inv.id),
          title: loc.notif_warrantyExpiringSoonTitle(inv.title),
          body: loc.notif_warrantyExpiringSoonBody(leadDays),
          scheduledDate: earlyTz,
          notificationDetails: _details,
          payload: 'invoice:${inv.id}',
        );
      }
    }
  }

  Future<void> cancelReminder(String invoiceId) async {
    await _ensureInit();
    await NotificationCore.cancel(_onDayId(invoiceId));
    await NotificationCore.cancel(_earlyId(invoiceId));
  }

  Future<void> cancelAll() async {
    await _ensureInit();
    await NotificationCore.cancelRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'invoice:',
    );
  }

  Future<void> rescheduleAll(
    List<Invoice> invoices, {
    int leadDays = 7,
  }) async {
    await _ensureInit();
    await NotificationCore.purgeRange(
      rangeStart,
      rangeEnd,
      payloadPrefix: 'invoice:',
    );
    for (final inv in invoices) {
      if (inv.warrantyReminderEnabled && inv.warrantyEndDate != null) {
        await _scheduleOnly(inv, leadDays: leadDays);
      }
    }
  }
}
