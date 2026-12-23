// lib/services/auto_backup_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import 'package:expensy_saf/expensy_saf.dart';
import '../utils/service_localizations.dart';
import 'backup_builder.dart';

enum BackupTrigger { scheduled, catchUp, manual }

class AutoBackupResult {
  final bool success;
  final bool skipped;
  final String? fileName;
  final int? size;
  final String? error;

  const AutoBackupResult({
    required this.success,
    this.skipped = false,
    this.fileName,
    this.size,
    this.error,
  });
}

class AutoBackupState {
  final bool enabled;
  final String folderUri;
  final String folderName;
  final int retention;
  final bool encrypted;
  final int lastSuccessMs;
  final int lastAttemptMs;
  final String lastError;
  final String lastFile;
  final int lastSize;
  final int nextRunMs;

  const AutoBackupState({
    required this.enabled,
    required this.folderUri,
    required this.folderName,
    required this.retention,
    required this.encrypted,
    required this.lastSuccessMs,
    required this.lastAttemptMs,
    required this.lastError,
    required this.lastFile,
    required this.lastSize,
    required this.nextRunMs,
  });

  factory AutoBackupState.fromPrefs(SharedPreferences prefs) {
    return AutoBackupState(
      enabled: prefs.getBool('ab_enabled') ?? false,
      folderUri: prefs.getString('ab_tree_uri') ?? '',
      folderName: prefs.getString('ab_folder_name') ?? '',
      retention: prefs.getInt('ab_retention') ?? 7,
      encrypted: prefs.getBool('ab_encrypted') ?? false,
      lastSuccessMs: prefs.getInt('ab_last_success_ms') ?? 0,
      lastAttemptMs: prefs.getInt('ab_last_attempt_ms') ?? 0,
      lastError: prefs.getString('ab_last_error') ?? '',
      lastFile: prefs.getString('ab_last_file') ?? '',
      lastSize: prefs.getInt('ab_last_size') ?? 0,
      nextRunMs: prefs.getInt('ab_next_run_ms') ?? 0,
    );
  }
}

class AutoBackupService {
  static const String taskKey = 'com.ma.expensy.autoBackupTask';
  static const String secretKey = 'ab_encryption_password';
  static const String channelId = 'expensy_backup';

  /// Cross-process stale lock timeout (2 minutes).
  static const int staleLockMs = 120000;

  /// Upper bound on scheduled delay before forcing a reschedule (handles backward clock jumps).
  static const int maxScheduleHorizonMs = 25 * 60 * 60 * 1000;

  static Future<AutoBackupResult>? _inFlightRun;

  /// Computes next 02:00 local time.
  static DateTime nextRunAt(DateTime now, {int hour = 2}) {
    final today = DateTime(now.year, now.month, now.day, hour);
    return today.isAfter(now)
        ? today
        : DateTime(now.year, now.month, now.day + 1, hour);
  }

  /// Returns true when a cross-process `ab_running_since_ms` lock is genuinely active.
  /// Handles backward clock jumps (`runningSince > nowMs`) and stale same-process locks.
  @visibleForTesting
  static bool isLockActive({
    required int runningSinceMs,
    required int storedPid,
    required int currentPid,
    required int nowMs,
    required bool hasInFlightRun,
  }) {
    if (runningSinceMs <= 0) return false;
    // Clock jumped backward — stored timestamp is in the future, treat as stale.
    if (runningSinceMs > nowMs) return false;
    // Same process has no active Future — previous run died or exited without cleanup.
    if (storedPid != 0 && storedPid == currentPid && !hasInFlightRun) {
      return false;
    }
    return (nowMs - runningSinceMs) < staleLockMs;
  }

  /// Returns true when a scheduled/catch-up backup has already succeeded for
  /// today's 2:00 AM cycle (bounded by `nowMs` to survive backward clock jumps).
  @visibleForTesting
  static bool alreadySucceededForCycle({
    required int lastSuccessMs,
    required DateTime now,
    int hour = 2,
  }) {
    if (lastSuccessMs <= 0) return false;
    final nowMs = now.millisecondsSinceEpoch;
    // Future timestamp from clock skew must never skip backups.
    if (lastSuccessMs > nowMs) return false;
    final todayCycle = DateTime(now.year, now.month, now.day, hour);
    final cycleStart = now.isBefore(todayCycle)
        ? DateTime(now.year, now.month, now.day - 1, hour)
        : todayCycle;
    return lastSuccessMs >= cycleStart.millisecondsSinceEpoch;
  }

  /// Returns true when the stored `ab_next_run_ms` should be rescheduled.
  @visibleForTesting
  static bool needsReschedule({
    required int storedNextMs,
    required int storedTzOffsetMin,
    required DateTime now,
  }) {
    final nowMs = now.millisecondsSinceEpoch;
    if (storedNextMs <= nowMs) return true;
    if (storedTzOffsetMin != now.timeZoneOffset.inMinutes) return true;
    if ((storedNextMs - nowMs) > maxScheduleHorizonMs) return true;
    return false;
  }

  static Future<void> scheduleNext({bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final enabled = prefs.getBool('ab_enabled') ?? false;

    if (!enabled) {
      try {
        await Workmanager().cancelByUniqueName('expensy_auto_backup');
      } catch (_) {}
      await prefs.remove('ab_next_run_ms');
      await prefs.remove('ab_next_run_tz_offset_min');
      return;
    }

    final now = DateTime.now();
    final storedNextMs = prefs.getInt('ab_next_run_ms') ?? 0;
    final storedTzOffset = prefs.getInt('ab_next_run_tz_offset_min') ?? 0;
    final currentTzOffset = now.timeZoneOffset.inMinutes;

    if (!force &&
        !needsReschedule(
          storedNextMs: storedNextMs,
          storedTzOffsetMin: storedTzOffset,
          now: now,
        )) {
      return;
    }

    final next = nextRunAt(now);
    final delay = next.difference(now);

    try {
      await Workmanager().registerOneOffTask(
        'expensy_auto_backup',
        taskKey,
        initialDelay: delay,
        existingWorkPolicy: ExistingWorkPolicy.replace,
        constraints: Constraints(
          networkType: NetworkType.not_required,
          requiresBatteryNotLow: false,
          requiresStorageNotLow: false,
        ),
        backoffPolicy: BackoffPolicy.exponential,
      );

      await prefs.setInt('ab_next_run_ms', next.millisecondsSinceEpoch);
      await prefs.setInt('ab_next_run_tz_offset_min', currentTzOffset);
    } catch (e) {
      debugPrint('Workmanager scheduleNext error: $e');
    }
  }

  static Future<AutoBackupResult> runNow(BackupTrigger trigger) {
    // Coalesce concurrent in-process triggers (e.g. catch-up/enable-time + manual tap)
    // instead of returning a bogus `already_running` error.
    final existing = _inFlightRun;
    if (existing != null) return existing;

    final future = _executeRun(trigger);
    _inFlightRun = future;
    future.whenComplete(() {
      if (identical(_inFlightRun, future)) {
        _inFlightRun = null;
      }
    });
    return future;
  }

  static Future<AutoBackupResult> _executeRun(BackupTrigger trigger) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final enabled = prefs.getBool('ab_enabled') ?? false;
    if (!enabled && trigger != BackupTrigger.manual) {
      return const AutoBackupResult(
        success: false,
        skipped: true,
        error: 'disabled',
      );
    }

    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    final runningSince = prefs.getInt('ab_running_since_ms') ?? 0;
    final storedPid = prefs.getInt('ab_running_pid') ?? 0;

    if (isLockActive(
      runningSinceMs: runningSince,
      storedPid: storedPid,
      currentPid: pid,
      nowMs: nowMs,
      hasInFlightRun: false,
    )) {
      return const AutoBackupResult(
        success: false,
        skipped: true,
        error: 'already_running',
      );
    }

    // Clear any stale lock and acquire a fresh one tagged with current PID.
    await prefs.setInt('ab_running_since_ms', nowMs);
    await prefs.setInt('ab_running_pid', pid);
    await prefs.setInt('ab_last_attempt_ms', nowMs);

    try {
      // Skip duplicate scheduled/catch-up runs only if today's 2:00 AM cycle already succeeded.
      final lastSuccessMs = prefs.getInt('ab_last_success_ms') ?? 0;
      if (trigger != BackupTrigger.manual &&
          alreadySucceededForCycle(lastSuccessMs: lastSuccessMs, now: now)) {
        return const AutoBackupResult(
          success: true,
          skipped: true,
          error: 'recently_completed',
        );
      }

      final treeUri = prefs.getString('ab_tree_uri') ?? '';
      if (treeUri.isEmpty) {
        await _recordError(prefs, 'no_folder_selected', notify: true);
        return const AutoBackupResult(
          success: false,
          error: 'no_folder_selected',
        );
      }

      final access = await ExpensySaf.checkAccess(treeUri);
      if (!access.ok) {
        await _recordError(prefs, access.reason, notify: true);
        return AutoBackupResult(success: false, error: access.reason);
      }

      final encrypted = prefs.getBool('ab_encrypted') ?? false;
      String? password;
      if (encrypted) {
        password = await ExpensySaf.getSecret(secretKey);
        if (password == null || password.isEmpty) {
          await _recordError(prefs, 'secret_missing', notify: true);
          return const AutoBackupResult(
            success: false,
            error: 'secret_missing',
          );
        }
      }

      // Settings JSON from prefs
      final settingsRaw = prefs.getString('settings');
      final settingsJson = settingsRaw != null
          ? jsonDecode(settingsRaw) as Map<String, dynamic>
          : <String, dynamic>{};

      // Build self-contained .zip (or AES-GCM-256 encrypted .enc) backup artifact
      final artifact = await BackupBuilder.build(
        settingsJson: settingsJson,
        password: password,
        namePrefix: 'expensy_auto',
      );

      // Write via SAF
      final writeResult = await ExpensySaf.writeFile(
        treeUri: treeUri,
        name: artifact.fileName,
        mime: artifact.mimeType,
        bytes: artifact.bytes,
      );

      // Retention pruning (ignore temporary .part files)
      final retention = prefs.getInt('ab_retention') ?? 7;
      final files = (await ExpensySaf.listFiles(
        treeUri: treeUri,
        prefix: 'expensy_auto_',
      ))
          .where((f) => !f.name.endsWith('.part'))
          .toList();

      files.sort((a, b) => b.name.compareTo(a.name));
      if (files.length > retention) {
        final toDelete = files.sublist(retention);
        for (final file in toDelete) {
          try {
            await ExpensySaf.deleteFile(file.uri);
          } catch (_) {}
        }
      }

      // Record success
      await prefs.setInt(
          'ab_last_success_ms', DateTime.now().millisecondsSinceEpoch);
      await prefs.setString('ab_last_file', artifact.fileName);
      await prefs.setInt('ab_last_size', writeResult.size);
      await prefs.remove('ab_last_error');
      await prefs.setInt('ab_attempt_count', 0);

      return AutoBackupResult(
        success: true,
        fileName: artifact.fileName,
        size: writeResult.size,
      );
    } catch (e, stack) {
      debugPrint('Auto backup execution failed: $e\n$stack');
      await _recordError(prefs, e.toString(), notify: true);
      return AutoBackupResult(success: false, error: e.toString());
    } finally {
      await prefs.remove('ab_running_since_ms');
      await prefs.remove('ab_running_pid');
      if (trigger == BackupTrigger.scheduled) {
        await scheduleNext(force: true);
      }
    }
  }

  static Future<AutoBackupResult?> runCatchUpIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final enabled = prefs.getBool('ab_enabled') ?? false;
    if (!enabled) return null;

    AutoBackupResult? result;
    final now = DateTime.now();
    final today2am = DateTime(now.year, now.month, now.day, 2);

    if (now.isAfter(today2am)) {
      final lastSuccessMs = prefs.getInt('ab_last_success_ms') ?? 0;
      if (!alreadySucceededForCycle(lastSuccessMs: lastSuccessMs, now: now)) {
        result = await runNow(BackupTrigger.catchUp);
      }
    }

    await scheduleNext(force: false);
    return result;
  }

  static Future<void> _recordError(
    SharedPreferences prefs,
    String error, {
    bool notify = false,
  }) async {
    await prefs.setString('ab_last_error', error);
    final count = (prefs.getInt('ab_attempt_count') ?? 0) + 1;
    await prefs.setInt('ab_attempt_count', count);

    if (notify) {
      _showFailureNotification(error);
    }
  }

  static Future<void> _showFailureNotification(String error) async {
    try {
      final plugin = FlutterLocalNotificationsPlugin();
      const androidSettings = AndroidInitializationSettings('ic_notification');
      await plugin.initialize(
        settings: const InitializationSettings(android: androidSettings),
      );
      const androidDetails = AndroidNotificationDetails(
        channelId,
        'Automatic Backup Alerts',
        channelDescription:
            'Notifications for automated backup status and error alerts',
        importance: Importance.high,
        priority: Priority.high,
        icon: 'ic_notification',
      );
      final loc = ServiceLocalizations.current;
      await plugin.show(
        id: 99201,
        title: loc.notif_autoBackupFailedTitle,
        body: loc.notif_autoBackupFailedBody(error),
        notificationDetails: const NotificationDetails(android: androidDetails),
      );
    } catch (e) {
      debugPrint('Notification error in AutoBackupService: $e');
    }
  }
}
