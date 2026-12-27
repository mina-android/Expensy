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

bool _isSqliteLockError(Object err) {
  final msg = err.toString().toLowerCase();
  return msg.contains('sqliteexception(5)') ||
      msg.contains('sqliteexception(6)') ||
      msg.contains('database is locked') ||
      msg.contains('database table is locked') ||
      msg.contains('database is busy');
}

Future<T> _retryOnDbLock<T>(Future<T> Function() action) async {
  const delays = [
    Duration(milliseconds: 250),
    Duration(milliseconds: 600),
    Duration(milliseconds: 1200),
    Duration(milliseconds: 2000),
  ];
  for (int attempt = 0; attempt <= delays.length; attempt++) {
    try {
      return await action();
    } catch (e) {
      if (!_isSqliteLockError(e) || attempt == delays.length) rethrow;
      debugPrint(
        'Workmanager SQLite lock/busy (attempt ${attempt + 1}), resetting DB: $e',
      );
      try {
        await AppDatabase.resetInstance();
      } catch (_) {}
      await Future<void>.delayed(delays[attempt]);
    }
  }
  throw StateError('Unreachable');
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      if (task == autoPayTaskKey) {
        String defaultCurrency = 'EGP';
        int reminderLeadDays = 2;
        bool recurringRemindersEnabled = true;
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
            final lead = (map['reminderLeadDays'] as num?)?.toInt();
            if (lead != null) reminderLeadDays = lead.clamp(0, 30);
            final recEnabled = map['recurringRemindersEnabled'] as bool?;
            if (recEnabled != null) recurringRemindersEnabled = recEnabled;
          }
        } catch (_) {}

        final result = await _retryOnDbLock(() async {
          final db = AppDatabase.instance;
          final processor = RecurringPaymentProcessor(db);
          return processor.processDuePaymentsBatch(
            defaultCurrency: defaultCurrency,
          );
        });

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
            final updatedRecurring =
                await _retryOnDbLock(() => AppDatabase.instance.getRecurring());
            final accounts =
                await _retryOnDbLock(() => AppDatabase.instance.getAccounts());
            final accMap = {for (final a in accounts) a.id: a};
            for (final id in result.processedIds) {
              await notif.cancelReminder(id);
              final rec =
                  updatedRecurring.where((r) => r.id == id).firstOrNull;
              if (recurringRemindersEnabled &&
                  rec != null &&
                  rec.reminderEnabled &&
                  !rec.isPaused &&
                  !rec.isEnded &&
                  !rec.isInstallmentEnded) {
                final cur = accMap[rec.accountId]?.currency ?? defaultCurrency;
                await notif.scheduleReminder(
                  rec,
                  cur,
                  leadDays: reminderLeadDays,
                );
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
        final result = await _retryOnDbLock(
          () => AutoBackupService.runNow(BackupTrigger.scheduled),
        );
        // Return true when succeeded, skipped, or permanently misconfigured so
        // WorkManager does not retry-storm; return false on transient failures so
        // WorkManager executes Result.retry() with exponential backoff.
        return result.success || result.skipped || result.isPermanentError;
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
      // Always advance wm_autopay_registered_ms when nowMs > lastRegMs so a
      // forward jump followed by a smaller backward jump is still caught.
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final lastRegMs = prefs.getInt('wm_autopay_registered_ms') ?? 0;
      final clockMovedBackward = lastRegMs > 0 && lastRegMs > nowMs;

      await Workmanager().registerPeriodicTask(
        'expensy_autopay_periodic',
        autoPayTaskKey,
        frequency: const Duration(hours: 12),
        // Delay first background run so it never races AppProvider.load()'s
        // first-launch DB creation on a fresh install (AppProvider.load()
        // already processes due auto-pays on every foreground open).
        initialDelay: const Duration(minutes: 30),
        existingWorkPolicy: clockMovedBackward
            ? ExistingWorkPolicy.replace
            : ExistingWorkPolicy.keep,
        constraints: Constraints(
          networkType: NetworkType.not_required,
          requiresBatteryNotLow: true,
        ),
      );
      if (lastRegMs == 0 || clockMovedBackward || nowMs > lastRegMs) {
        await prefs.setInt('wm_autopay_registered_ms', nowMs);
      }

      _initialized = true;
    } catch (e) {
      debugPrint('Workmanager initialize error: $e');
    }
  }
}
