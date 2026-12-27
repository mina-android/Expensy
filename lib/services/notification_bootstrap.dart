// lib/services/notification_bootstrap.dart
import 'budget_notification_service.dart';
import 'certificate_reminder_service.dart';
import 'credit_reminder_service.dart';
import 'daily_reminder_service.dart';
import 'invoice_warranty_reminder_service.dart';
import 'lended_notification_service.dart';
import 'loan_reminder_service.dart';
import 'notification_core.dart';
import 'notification_service.dart';

class NotificationBootstrap {
  static bool _initialized = false;

  static void Function(String payload)? get onNotificationTap =>
      NotificationCore.onNotificationTap;
  static set onNotificationTap(void Function(String payload)? handler) {
    NotificationCore.onNotificationTap = handler;
  }

  static String? get pendingLaunchPayload =>
      NotificationCore.pendingLaunchPayload;
  static set pendingLaunchPayload(String? payload) {
    NotificationCore.pendingLaunchPayload = payload;
  }

  /// Consolidates notification plugin, timezone, channel registration, and
  /// service initialization into a single unified pass during app boot.
  /// All services share [NotificationCore.plugin] so tap handlers are never wiped.
  static Future<void> init() async {
    if (_initialized) return;

    await NotificationCore.ensureInitialized(checkLaunchDetails: true);
    await NotificationCore.createChannels(
      NotificationCore.buildAndroidChannels(),
    );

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

  /// Re-registers all Android notification channels using the active locale.
  /// Wave 4 will wire [NotificationCore.buildAndroidChannels] to localized strings.
  static Future<void> refreshChannelsForLocale() async {
    await NotificationCore.createChannels(
      NotificationCore.buildAndroidChannels(),
    );
  }
}
