// lib/services/app_lock_service.dart
// note: Biometric + custom 4-6 digit PIN lock service backed by Android KeyStore
// (via ExpensySaf) and native BiometricPrompt / FLAG_SECURE (via MethodChannel).
import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:expensy_saf/expensy_saf.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AppLockService {
  static final AppLockService _instance = AppLockService._();
  factory AppLockService() => _instance;
  AppLockService._();

  static const _channel = MethodChannel('com.ma.expensy/security');
  static const _pinSecretKey = 'app_lock_pin_hash_v1';
  static const _pbkdf2Iterations = 50000;

  final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _pbkdf2Iterations,
    bits: 256,
  );

  Future<bool> canUseBiometrics() async {
    try {
      final res = await _channel.invokeMethod<bool>('canUseBiometrics');
      return res ?? false;
    } catch (e) {
      debugPrint('canUseBiometrics warning: $e');
      return false;
    }
  }

  Future<bool> authenticateBiometric({
    String title = 'Unlock Expensy',
    String subtitle = 'Authenticate to continue',
    String cancelLabel = 'Use PIN',
  }) async {
    try {
      final res = await _channel.invokeMethod<bool>('authenticateBiometric', {
        'title': title,
        'subtitle': subtitle,
        'cancelLabel': cancelLabel,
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

  /// Returns true when the active Android network is Wi-Fi (false on headless tests/errors).
  Future<bool> isOnWifi() async {
    try {
      final res = await _channel.invokeMethod<bool>('isOnWifi');
      return res ?? false;
    } catch (_) {
      return true;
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
    if (pin.length < 4 || pin.length > 6 || int.tryParse(pin) == null) {
      return false;
    }
    try {
      final rng = Random.secure();
      final salt = List<int>.generate(16, (_) => rng.nextInt(256));
      final key = await _pbkdf2.deriveKeyFromPassword(
        password: pin,
        nonce: salt,
      );
      final hashBytes = await key.extractBytes();
      final payload = jsonEncode({
        's': base64Encode(salt),
        'h': base64Encode(hashBytes),
      });
      return await ExpensySaf.setSecret(_pinSecretKey, payload);
    } catch (e) {
      debugPrint('setPin error: $e');
      return false;
    }
  }

  Future<bool> verifyPin(String pin) async {
    try {
      final stored = await ExpensySaf.getSecret(_pinSecretKey);
      if (stored == null || stored.isEmpty) return false;
      final map = jsonDecode(stored) as Map<String, dynamic>;
      final salt = base64Decode(map['s'] as String);
      final expectedHash = base64Decode(map['h'] as String);
      final derived = await _pbkdf2.deriveKeyFromPassword(
        password: pin,
        nonce: salt,
      );
      final actualHash = await derived.extractBytes();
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
  }
}
