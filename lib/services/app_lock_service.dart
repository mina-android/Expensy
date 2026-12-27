// lib/services/app_lock_service.dart
// note: Biometric + custom 4-6 digit PIN lock service backed by Android KeyStore
// (via ExpensySaf) and native BiometricPrompt / FLAG_SECURE (via MethodChannel).
import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:expensy_saf/expensy_saf.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/service_localizations.dart';

class _Pbkdf2Request {
  final String pin;
  final List<int> salt;
  final int iterations;

  const _Pbkdf2Request({
    required this.pin,
    required this.salt,
    required this.iterations,
  });
}

Future<List<int>> _derivePinKeyIsolate(_Pbkdf2Request req) async {
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: req.iterations,
    bits: 256,
  );
  final key = await pbkdf2.deriveKeyFromPassword(
    password: req.pin,
    nonce: req.salt,
  );
  return key.extractBytes();
}

class AppLockService {
  static final AppLockService _instance = AppLockService._();
  factory AppLockService() => _instance;
  AppLockService._();

  static const _channel = MethodChannel('com.ma.expensy/security');
  static const _pinSecretKey = 'app_lock_pin_hash_v1';
  static const _pbkdf2Iterations = 50000;

  static const _failedAttemptsKey = 'app_lock_failed_attempts';
  static const _lockoutUntilMsKey = 'app_lock_lockout_until_ms';
  static const int maxFailedAttempts = 5;
  static const int lockoutDurationSeconds = 30;

  static final RegExp _pinRegex = RegExp(r'^\d{4,6}$');

  Future<bool> canUseBiometrics() async {
    try {
      final res = await _channel.invokeMethod<bool>('canUseBiometrics');
      return res ?? false;
    } catch (e) {
      debugPrint('canUseBiometrics warning: $e');
      return false;
    }
  }

  /// Pass already-localized strings from `AppLocalizations`; when omitted they
  /// fall back to the active [ServiceLocalizations] language.
  Future<bool> authenticateBiometric({
    String? title,
    String? subtitle,
    String? cancelLabel,
  }) async {
    final loc = ServiceLocalizations.current;
    try {
      final res = await _channel.invokeMethod<bool>('authenticateBiometric', {
        'title': title ?? loc.appLock_unlockTitle,
        'subtitle': subtitle ?? loc.appLock_authContinue,
        'cancelLabel': cancelLabel ?? loc.appLock_usePin,
      });
      return res ?? false;
    } catch (e) {
      debugPrint('authenticateBiometric warning: $e');
      return false;
    }
  }

  Future<void> setSecureFlag(bool enabled) async {
    try {
      await _channel.invokeMethod('setSecureFlag', {'enabled': enabled});
    } catch (e) {
      debugPrint('setSecureFlag warning: $e');
    }
  }

  /// Returns true only when the active Android network is confirmed Wi-Fi.
  /// Fails closed (`false`) on error or headless tests so `wifi_only` policy
  /// is never bypassed.
  Future<bool> isOnWifi() async {
    try {
      final res = await _channel.invokeMethod<bool>('isOnWifi');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hasPin() async {
    try {
      final stored = await ExpensySaf.getSecret(_pinSecretKey);
      return stored != null && stored.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setPin(String pin) async {
    if (!_pinRegex.hasMatch(pin)) {
      return false;
    }
    try {
      final rng = Random.secure();
      final salt = List<int>.generate(16, (_) => rng.nextInt(256));
      final hashBytes = await compute(
        _derivePinKeyIsolate,
        _Pbkdf2Request(pin: pin, salt: salt, iterations: _pbkdf2Iterations),
      );
      final payload = jsonEncode({
        's': base64Encode(salt),
        'h': base64Encode(hashBytes),
      });
      final ok = await ExpensySaf.setSecret(_pinSecretKey, payload);
      if (ok) await resetFailedAttempts();
      return ok;
    } catch (e) {
      debugPrint('setPin error: $e');
      return false;
    }
  }

  Future<bool> verifyPin(String pin) async {
    if (!_pinRegex.hasMatch(pin)) return false;
    try {
      final stored = await ExpensySaf.getSecret(_pinSecretKey);
      if (stored == null || stored.isEmpty) return false;
      final map = jsonDecode(stored) as Map<String, dynamic>;
      final salt = base64Decode(map['s'] as String);
      final expectedHash = base64Decode(map['h'] as String);
      final actualHash = await compute(
        _derivePinKeyIsolate,
        _Pbkdf2Request(pin: pin, salt: salt, iterations: _pbkdf2Iterations),
      );
      if (actualHash.length != expectedHash.length) return false;
      int diff = 0;
      for (int i = 0; i < actualHash.length; i++) {
        diff |= actualHash[i] ^ expectedHash[i];
      }
      return diff == 0;
    } catch (e) {
      debugPrint('verifyPin error: $e');
      return false;
    }
  }

  Future<void> clearPin() async {
    try {
      await ExpensySaf.clearSecret(_pinSecretKey);
    } catch (_) {}
    await resetFailedAttempts();
  }

  // ── Persisted Failed-Attempt Cooldown ────────────────────────────────────

  Future<int> getFailedAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_failedAttemptsKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<int> getLockoutRemainingSeconds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final untilMs = prefs.getInt(_lockoutUntilMsKey) ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (untilMs <= nowMs) return 0;
      // Guard against extreme future timestamps from backward clock jumps.
      final maxWindowMs = lockoutDurationSeconds * 1000;
      final remainingMs = (untilMs - nowMs).clamp(0, maxWindowMs);
      return (remainingMs / 1000).ceil();
    } catch (_) {
      return 0;
    }
  }

  /// Increments failed attempts and activates a 30s cooldown once
  /// [maxFailedAttempts] (5) is reached. Returns remaining cooldown seconds.
  Future<int> recordFailedAttempt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final attempts = (prefs.getInt(_failedAttemptsKey) ?? 0) + 1;
      await prefs.setInt(_failedAttemptsKey, attempts);
      if (attempts >= maxFailedAttempts) {
        final untilMs = DateTime.now().millisecondsSinceEpoch +
            lockoutDurationSeconds * 1000;
        await prefs.setInt(_lockoutUntilMsKey, untilMs);
        return lockoutDurationSeconds;
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> resetFailedAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_failedAttemptsKey);
      await prefs.remove(_lockoutUntilMsKey);
    } catch (_) {}
  }
}
