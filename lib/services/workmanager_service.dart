// lib/services/workmanager_service.dart
// note: Workmanager dispatcher for background tasks: periodic auto-pay and nightly auto-backup.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../database/app_database.dart';
import 'recurring_payment_processor.dart';
import 'auto_backup_service.dart';
import 'notification_service.dart';
import '../utils/service_localizations.dart';

const String autoPayTaskKey = 'com.ma.expensy.autoPayTask';
const String pendingInstallmentCelebrationsKey =
    'pending_installment_celebrations';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      if (task == autoPayTaskKey) {
        String defaultCurrency = 'EGP';
        SharedPreferences? prefs;
        try {
          prefs = await SharedPreferences.getInstance();
          final raw = prefs.getString('settings');
          if (raw != null) {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            final cur = map['currency'] as String?;
            if (cur != null && cur.isNotEmpty) defaultCurrency = cur;
            final lang = map['languageCode'] as String?;
            if (lang != null && lang.isNotEmpty) {
              ServiceLocalizations.setLanguageCode(lang);
            }
          }
        } catch (_) {}
        final db = AppDatabase.instance;
        final processor = RecurringPaymentProcessor(db);
        final result = await processor.processDuePaymentsBatch(
          defaultCurrency: defaultCurrency,
        );

        // Queue completed installment celebrations for next app open
        if (result.completedInstallments.isNotEmpty && prefs != null) {
          try {
            final existingRaw =
                prefs.getString(pendingInstallmentCelebrationsKey);
            final existing = existingRaw != null
                ? (jsonDecode(existingRaw) as List<dynamic>)
                : <dynamic>[];
            for (final c in result.completedInstallments) {
              existing.add(c.toJson());
            }
            await prefs.setString(
              pendingInstallmentCelebrationsKey,
              jsonEncode(existing),
            );
          } catch (_) {}
        }

        // Sync OS alarms for processed & completed recurring payments
        if (result.processedIds.isNotEmpty) {
          try {
            final notif = NotificationService();
            await notif.initialize();
            final updatedRecurring = await db.getRecurring();
            final accounts = await db.getAccounts();
            final accMap = {for (final a in accounts) a.id: a};
            for (final id in result.processedIds) {
              await notif.cancelReminder(id);
              final rec =
                  updatedRecurring.where((r) => r.id == id).firstOrNull;
              if (rec != null &&
                  rec.reminderEnabled &&
                  !rec.isEnded &&
                  !rec.isInstallmentEnded) {
                final cur = accMap[rec.accountId]?.currency ?? defaultCurrency;
                await notif.scheduleReminder(rec, cur);
              }
            }
          } catch (e) {
            debugPrint('Workmanager recurring notif sync warning: $e');
          }
        }
        return true;
      } else if (task == AutoBackupService.taskKey) {
        try {
          final prefs = await SharedPreferences.getInstance();
          final raw = prefs.getString('settings');
          if (raw != null) {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            final lang = map['languageCode'] as String?;
            if (lang != null && lang.isNotEmpty) {
              ServiceLocalizations.setLanguageCode(lang);
            }
          }
        } catch (_) {}
        final result = await AutoBackupService.runNow(BackupTrigger.scheduled);
        // Return true when disabled or skipped so WorkManager does not retry-storm
        return result.success || result.skipped;
      }
      return true;
    } catch (e) {
      debugPrint('Workmanager task execution error ($task): $e');
      return false;
    }
  });
}

class WorkmanagerService {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: false,
      );

      // Periodic Auto-Pay task (every 12 hours).
      // Detect backward clock skew (which leaves periodic WorkManager jobs stuck
      // days in the future) and replace only when clock drift is detected.
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final lastRegMs = prefs.getInt('wm_autopay_registered_ms') ?? 0;
      final clockMovedBackward = lastRegMs > 0 && lastRegMs > nowMs;

      await Workmanager().registerPeriodicTask(
        'expensy_autopay_periodic',
        autoPayTaskKey,
        frequency: const Duration(hours: 12),
        existingWorkPolicy: clockMovedBackward
            ? ExistingWorkPolicy.replace
            : ExistingWorkPolicy.keep,
        constraints: Constraints(
          networkType: NetworkType.not_required,
          requiresBatteryNotLow: true,
        ),
      );
      await prefs.setInt('wm_autopay_registered_ms', nowMs);

      _initialized = true;
    } catch (e) {
      debugPrint('Workmanager initialize error: $e');
    }
  }
}
