// lib/services/notification_bootstrap.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'budget_notification_service.dart';
import 'certificate_reminder_service.dart';
import 'credit_reminder_service.dart';
import 'daily_reminder_service.dart';
import 'lended_notification_service.dart';
import 'loan_reminder_service.dart';
import 'notification_service.dart';
import 'invoice_warranty_reminder_service.dart';

class NotificationBootstrap {
  static bool _initialized = false;
  static void Function(String payload)? onNotificationTap;
  static String? pendingLaunchPayload;

  /// Consolidates notification plugin, timezone, and service initialization into
  /// a single unified pass during app boot, avoiding redundant serial initializations.
  static Future<void> init() async {
    if (_initialized) return;

    // Initialize timezones once
    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('ic_notification');
    const initSettings = InitializationSettings(android: androidSettings);
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          if (onNotificationTap != null) {
            onNotificationTap!(payload);
          } else {
            pendingLaunchPayload = payload;
          }
        }
      },
    );
    try {
      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        final p = launch?.notificationResponse?.payload;
        if (p != null && p.isNotEmpty) {
          pendingLaunchPayload = p;
        }
      }
    } catch (_) {}

    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await Future.wait([
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_recurring',
          'Recurring Payment Reminders',
          description: 'Reminders for bills and recurring expenses',
          importance: Importance.high,
          playSound: true,
        )),
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_lended',
          'Lent & Borrowed Reminders',
          description: 'Reminders for lent and borrowed money due dates',
          importance: Importance.high,
          playSound: true,
        )),
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_budget',
          'Budget & Goal Alerts',
          description: 'Immediate alerts for exceeded budgets and completed goals.',
          importance: Importance.high,
        )),
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_daily_reminder',
          'Daily Transaction Reminder',
          description: 'Nightly nudge to log your daily spending.',
          importance: Importance.high,
          playSound: true,
        )),
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_loans',
          'Loan Payment Reminders',
          description: 'Reminders when a loan installment is due',
          importance: Importance.high,
        )),
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_credit',
          'Credit Card Reminders',
          description: 'Reminders to pay credit card bills',
          importance: Importance.high,
        )),
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_certificates',
          'Time Deposit Reminders',
          description: 'Reminders when a certificate or deposit payout is due',
          importance: Importance.high,
        )),
        android.createNotificationChannel(const AndroidNotificationChannel(
          'expensy_invoices',
          'Warranty Reminders',
          description: 'Reminders before purchased item warranties expire',
          importance: Importance.high,
          playSound: true,
        )),
      ]);
    }

    await Future.wait([
      NotificationService().initialize(),
      LendedNotificationService().initialize(),
      BudgetNotificationService().initialize(),
      DailyReminderService().initialize(),
      LoanReminderService().initialize(),
      CreditReminderService().initialize(),
      CertificateReminderService().initialize(),
      InvoiceWarrantyReminderService().initialize(),
    ]);

    _initialized = true;
  }
}
