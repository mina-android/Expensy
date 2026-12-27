// lib/services/auto_backup_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:expensy_saf/expensy_saf.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:workmanager/workmanager.dart';
import '../utils/service_localizations.dart';
import 'backup_builder.dart';
import 'notification_core.dart';

enum BackupTrigger { scheduled, catchUp, manual }

class AutoBackupResult {
  final bool success;
  final bool skipped;
  final bool isPermanentError;
  final String? fileName;
  final int? size;
  final String? error;
  final List<String> skippedInvoiceFiles;

  const AutoBackupResult({
    required this.success,
    this.skipped = false,
    this.isPermanentError = false,
    this.fileName,
    this.size,
    this.error,
    this.skippedInvoiceFiles = const [],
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
      retention: (prefs.getInt('ab_retention') ?? 7).clamp(1, 365),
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
  static const int failureNotificationId = 99201;

  static const String lockTokenKey = 'ab_lock_token';
  static const String lockPidKey = 'ab_lock_pid';
  static const String lockMsKey = 'ab_lock_ms';

  /// Strict auto-backup filename pattern (ignores `.part`, `.part.zip`, stray files).
  static final RegExp backupFileNamePattern =
      RegExp(r'^expensy_auto_\d{8}_\d{6}\.(zip|enc|json)$');

  /// Cross-process/cross-isolate stale lock timeout (2 minutes).
  static const int staleLockMs = 120000;

  /// Age after which orphaned `.part` files are deleted during retention pruning.
  static const int stalePartFileMs = 60 * 60 * 1000;

  /// Upper bound on scheduled delay before forcing a reschedule (handles backward clock jumps).
  static const int maxScheduleHorizonMs = 25 * 60 * 60 * 1000;

  static const Uuid _uuid = Uuid();
  static Future<AutoBackupResult>? _inFlightRun;
  static bool _prefsInitialized = false;

  /// Loads SharedPreferences and avoids a redundant `prefs.reload()` on cold boot,
  /// while reloading on subsequent warm calls to pick up cross-isolate worker writes.
  static Future<SharedPreferences> _getPrefs({bool forceReload = false}) async {
    final prefs = await SharedPreferences.getInstance();
    if (_prefsInitialized || forceReload) {
      await prefs.reload();
    } else {
      _prefsInitialized = true;
    }
    return prefs;
  }

  /// Computes next 02:00 local time, handling DST spring-forward gaps and fall-back overlaps.
  static DateTime nextRunAt(DateTime now, {int hour = 2}) {
    DateTime candidateForDay(int year, int month, int day) {
      var candidate = DateTime(year, month, day, hour);
      // On spring-forward DST days, DateTime(y, m, d, 2) may normalize away from `hour`
      // (e.g. to 03:00 or 01:00). If it moved backward, advance past the gap.
      if (candidate.hour < hour) {
        candidate = DateTime(year, month, day, hour + 1);
      }
      return candidate;
    }

    final today = candidateForDay(now.year, now.month, now.day);
    if (today.isAfter(now)) return today;

    final tomorrow = candidateForDay(now.year, now.month, now.day + 1);
    return tomorrow.isAfter(now) ? tomorrow : now.add(const Duration(hours: 24));
  }

  /// Returns true when a cross-process or cross-isolate lock is genuinely active.
  ///
  /// When [storedToken] is provided, locks are tracked by unique run token so two
  /// Dart isolates inside the same Android process/PID (foreground UI + WorkManager
  /// `FlutterEngine`) properly block each other. When [storedToken] is null/empty,
  /// falls back to the legacy PID check for backward compatibility.
  @visibleForTesting
  static bool isLockActive({
    required int runningSinceMs,
    required int storedPid,
    required int currentPid,
    required int nowMs,
    required bool hasInFlightRun,
    String? storedToken,
    String? currentToken,
  }) {
    if (runningSinceMs <= 0) return false;
    // Clock jumped backward — stored timestamp is in the future, treat as stale.
    if (runningSinceMs > nowMs) return false;
    if ((nowMs - runningSinceMs) >= staleLockMs) return false;

    if (storedToken != null && storedToken.isNotEmpty) {
      // Same isolate/run re-checking its own token is not blocked.
      if (currentToken != null && storedToken == currentToken) {
        return false;
      }
      // A different token within the lease window is ALWAYS active, even in the same PID.
      return true;
    }

    // Legacy PID-only lock fallback (when no UUID token was stored).
    if (storedPid != 0 && storedPid == currentPid && !hasInFlightRun) {
      return false;
    }
    return true;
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

  /// Disables auto backup, cancels scheduled Workmanager task, releases the
  /// persisted SAF directory grant, removes stored encryption secret, and clears
  /// all `ab_*` preferences (for factory reset).
  static Future<void> disableAndClearConfig() async {
    try {
      await Workmanager().cancelByUniqueName('expensy_auto_backup');
    } catch (_) {}
    final prefs = await _getPrefs(forceReload: true);
    final oldUri = prefs.getString('ab_tree_uri') ?? '';
    if (oldUri.isNotEmpty) {
      try {
        await ExpensySaf.releaseDirectory(oldUri);
      } catch (_) {}
    }
    try {
      await ExpensySaf.clearSecret(secretKey);
    } catch (_) {}
    for (final key in const [
      'ab_enabled',
      'ab_tree_uri',
      'ab_folder_name',
      'ab_retention',
      'ab_encrypted',
      'ab_last_success_ms',
      'ab_last_attempt_ms',
      'ab_last_error',
      'ab_last_file',
      'ab_last_size',
      'ab_next_run_ms',
      'ab_next_run_tz_offset_min',
      'ab_attempt_count',
      'ab_running_since_ms',
      'ab_running_pid',
      lockTokenKey,
      lockPidKey,
      lockMsKey,
    ]) {
      await prefs.remove(key);
    }
  }

  static Future<void> scheduleNext({bool force = false}) async {
    final prefs = await _getPrefs(forceReload: true);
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
    // Coalesce concurrent in-isolate triggers (e.g. catch-up/enable-time + manual tap).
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

  static Future<void> _releaseLockIfOwned(
    SharedPreferences prefs,
    String runToken,
  ) async {
    try {
      await prefs.reload();
      if (prefs.getString(lockTokenKey) == runToken) {
        await prefs.remove(lockTokenKey);
        await prefs.remove(lockPidKey);
        await prefs.remove(lockMsKey);
        await prefs.remove('ab_running_since_ms');
        await prefs.remove('ab_running_pid');
      }
    } catch (_) {}
  }

  static Future<void> _pruneRetentionSafely({
    required String treeUri,
    required int retention,
    required int nowMs,
  }) async {
    try {
      final allFiles = await ExpensySaf.listFiles(
        treeUri: treeUri,
        prefix: 'expensy_auto_',
      );

      // Best-effort cleanup of stale orphaned `.part` files (>1 hour old).
      for (final f in allFiles) {
        if (f.name.endsWith('.part') || f.name.contains('.part.')) {
          if (f.modified > 0 && (nowMs - f.modified) > stalePartFileMs) {
            try {
              await ExpensySaf.deleteFile(f.uri);
            } catch (_) {}
          }
        }
      }

      final backups = allFiles
          .where((f) => backupFileNamePattern.hasMatch(f.name))
          .toList()
        ..sort((a, b) => b.name.compareTo(a.name));

      final effectiveRetention = retention.clamp(1, 365);
      if (backups.length > effectiveRetention) {
        for (final file in backups.sublist(effectiveRetention)) {
          try {
            await ExpensySaf.deleteFile(file.uri);
          } catch (_) {}
        }
      }
    } catch (e) {
      debugPrint('Auto backup retention pruning warning: $e');
    }
  }

  static Future<AutoBackupResult> _executeRun(BackupTrigger trigger) async {
    final prefs = await _getPrefs(forceReload: true);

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
    final storedToken = prefs.getString(lockTokenKey);
    final runningSince =
        prefs.getInt(lockMsKey) ?? prefs.getInt('ab_running_since_ms') ?? 0;
    final storedPid =
        prefs.getInt(lockPidKey) ?? prefs.getInt('ab_running_pid') ?? 0;
    final runToken = _uuid.v4();

    if (isLockActive(
      runningSinceMs: runningSince,
      storedPid: storedPid,
      currentPid: pid,
      nowMs: nowMs,
      hasInFlightRun: false,
      storedToken: storedToken,
      currentToken: runToken,
    )) {
      return const AutoBackupResult(
        success: false,
        skipped: true,
        error: 'already_running',
      );
    }

    // Acquire lock tagged with unique UUID token (protects same-PID multi-engine isolates).
    await prefs.setString(lockTokenKey, runToken);
    await prefs.setInt(lockPidKey, pid);
    await prefs.setInt(lockMsKey, nowMs);
    await prefs.setInt('ab_running_since_ms', nowMs);
    await prefs.setInt('ab_running_pid', pid);

    // Confirm ownership after a brief yield in case another isolate raced simultaneously.
    await Future<void>.delayed(const Duration(milliseconds: 25));
    await prefs.reload();
    if (prefs.getString(lockTokenKey) != runToken) {
      return const AutoBackupResult(
        success: false,
        skipped: true,
        error: 'already_running',
      );
    }

    bool shouldReschedule = false;
    await prefs.setInt('ab_last_attempt_ms', nowMs);

    try {
      // Skip duplicate scheduled/catch-up runs only if today's 2:00 AM cycle already succeeded.
      final lastSuccessMs = prefs.getInt('ab_last_success_ms') ?? 0;
      if (trigger != BackupTrigger.manual &&
          alreadySucceededForCycle(lastSuccessMs: lastSuccessMs, now: now)) {
        shouldReschedule = trigger == BackupTrigger.scheduled;
        return const AutoBackupResult(
          success: true,
          skipped: true,
          error: 'recently_completed',
        );
      }

      final treeUri = prefs.getString('ab_tree_uri') ?? '';
      if (treeUri.isEmpty) {
        shouldReschedule = trigger == BackupTrigger.scheduled;
        await _recordError(prefs, 'no_folder_selected', notify: true);
        return const AutoBackupResult(
          success: false,
          isPermanentError: true,
          error: 'no_folder_selected',
        );
      }

      final access = await ExpensySaf.checkAccess(treeUri);
      if (!access.ok) {
        final permanent = access.reason == 'permission_lost' ||
            access.reason == 'folder_missing' ||
            access.reason == 'not_writable' ||
            access.reason == 'invalid_uri';
        shouldReschedule = trigger == BackupTrigger.scheduled && permanent;
        await _recordError(prefs, access.reason, notify: true);
        return AutoBackupResult(
          success: false,
          isPermanentError: permanent,
          error: access.reason,
        );
      }

      final encrypted = prefs.getBool('ab_encrypted') ?? false;
      String? password;
      if (encrypted) {
        password = await ExpensySaf.getSecret(secretKey);
        if (password == null || password.isEmpty) {
          shouldReschedule = trigger == BackupTrigger.scheduled;
          await _recordError(prefs, 'secret_missing', notify: true);
          return const AutoBackupResult(
            success: false,
            isPermanentError: true,
            error: 'secret_missing',
          );
        }
      }

      // Safely parse settings JSON from prefs (tolerate corrupt/non-object payloads).
      Map<String, dynamic> settingsJson = <String, dynamic>{};
      final settingsRaw = prefs.getString('settings');
      if (settingsRaw != null && settingsRaw.isNotEmpty) {
        try {
          final decoded = jsonDecode(settingsRaw);
          if (decoded is Map) {
            settingsJson = Map<String, dynamic>.from(decoded);
          }
        } catch (e) {
          debugPrint('Auto backup settings decode warning: $e');
        }
      }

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

      // Retention pruning is isolated so a transient listing error never marks
      // an already-written backup as failed.
      final retention = (prefs.getInt('ab_retention') ?? 7).clamp(1, 365);
      await _pruneRetentionSafely(
        treeUri: treeUri,
        retention: retention,
        nowMs: DateTime.now().millisecondsSinceEpoch,
      );

      // Verify auto-backup was not disabled/reset mid-run before committing metadata.
      await prefs.reload();
      final stillEnabled = prefs.getBool('ab_enabled') ?? false;
      if ((stillEnabled || trigger == BackupTrigger.manual) &&
          prefs.getString(lockTokenKey) == runToken) {
        await prefs.setInt(
            'ab_last_success_ms', DateTime.now().millisecondsSinceEpoch);
        await prefs.setString('ab_last_file', artifact.fileName);
        await prefs.setInt('ab_last_size', writeResult.size);
        await prefs.remove('ab_last_error');
        await prefs.setInt('ab_attempt_count', 0);
      }

      shouldReschedule = trigger == BackupTrigger.scheduled;
      return AutoBackupResult(
        success: true,
        fileName: artifact.fileName,
        size: writeResult.size,
        skippedInvoiceFiles: artifact.skippedInvoiceFiles,
      );
    } catch (e, stack) {
      debugPrint('Auto backup execution failed: $e\n$stack');
      // Leave shouldReschedule=false on transient errors so WorkManager Result.retry() fires!
      await prefs.reload();
      final stillEnabled = prefs.getBool('ab_enabled') ?? false;
      if ((stillEnabled || trigger == BackupTrigger.manual) &&
          prefs.getString(lockTokenKey) == runToken) {
        await _recordError(prefs, e.toString(), notify: true);
      }
      return AutoBackupResult(
        success: false,
        isPermanentError: false,
        error: e.toString(),
      );
    } finally {
      await _releaseLockIfOwned(prefs, runToken);
      if (shouldReschedule) {
        await scheduleNext(force: true);
      }
    }
  }

  static Future<AutoBackupResult?> runCatchUpIfNeeded() async {
    final prefs = await _getPrefs(forceReload: true);
    final enabled = prefs.getBool('ab_enabled') ?? false;
    if (!enabled) return null;

    AutoBackupResult? result;
    final now = DateTime.now();
    final lastSuccessMs = prefs.getInt('ab_last_success_ms') ?? 0;

    // Uses active cycle start (yesterday 02:00 between 00:00-02:00, today 02:00
    // thereafter) to close the 00:00-02:00 catch-up blind spot.
    if (!alreadySucceededForCycle(lastSuccessMs: lastSuccessMs, now: now)) {
      result = await runNow(BackupTrigger.catchUp);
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
      await _showFailureNotification(error);
    }
  }

  static Future<void> _showFailureNotification(String error) async {
    try {
      await NotificationCore.ensureInitialized();
      final loc = ServiceLocalizations.current;
      final androidDetails = AndroidNotificationDetails(
        channelId,
        loc.notifChannel_backup_name,
        channelDescription: loc.notifChannel_backup_desc,
        importance: Importance.high,
        priority: Priority.high,
        icon: 'ic_notification',
      );
      await NotificationCore.show(
        id: failureNotificationId,
        title: loc.notif_autoBackupFailedTitle,
        body: loc.notif_autoBackupFailedBody(error),
        notificationDetails: NotificationDetails(android: androidDetails),
      );
    } catch (e) {
      debugPrint('Notification error in AutoBackupService: $e');
    }
  }
}
