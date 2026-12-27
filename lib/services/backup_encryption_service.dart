// lib/services/backup_encryption_service.dart
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import '../utils/service_localizations.dart';

class _EncryptRequest {
  final Uint8List data;
  final String password;
  final Uint8List magicHeaderBytes;
  final int iterations;

  const _EncryptRequest({
    required this.data,
    required this.password,
    required this.magicHeaderBytes,
    required this.iterations,
  });
}

class _DecryptRequest {
  final Uint8List bytes;
  final String password;
  final Uint8List magicHeaderBytes;
  final int iterations;
  final String languageCode;

  const _DecryptRequest({
    required this.bytes,
    required this.password,
    required this.magicHeaderBytes,
    required this.iterations,
    required this.languageCode,
  });
}

bool _matchesHeader(List<int> bytes, Uint8List headerBytes) {
  if (bytes.length < headerBytes.length) return false;
  for (int i = 0; i < headerBytes.length; i++) {
    if (bytes[i] != headerBytes[i]) return false;
  }
  return true;
}

Future<Uint8List> _encryptInIsolate(_EncryptRequest req) async {
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: req.iterations,
    bits: 256,
  );
  final aesGcm = AesGcm.with256bits();

  final rng = Random.secure();
  final salt = Uint8List.fromList(List<int>.generate(16, (_) => rng.nextInt(256)));
  final derivedSecretKey = await pbkdf2.deriveKey(
    secretKey: SecretKey(utf8.encode(req.password)),
    nonce: salt,
  );

  final secretBox = await aesGcm.encrypt(
    req.data,
    secretKey: derivedSecretKey,
  );

  final builder = BytesBuilder(copy: false);
  builder.add(req.magicHeaderBytes);
  builder.add(salt);
  builder.add(secretBox.nonce);
  builder.add(secretBox.cipherText);
  builder.add(secretBox.mac.bytes);

  return builder.takeBytes();
}

Future<Uint8List> _decryptInIsolate(_DecryptRequest req) async {
  // Isolates do not inherit static state: restore the caller's language.
  ServiceLocalizations.setLanguageCode(req.languageCode);
  final l10n = ServiceLocalizations.current;
  final headerLength = req.magicHeaderBytes.length;
  final bytes = req.bytes;
  if (bytes.length < headerLength + 16 + 12 + 16) {
    throw FormatException(l10n.backup_encFileTooShort);
  }

  if (!_matchesHeader(bytes, req.magicHeaderBytes)) {
    throw FormatException(l10n.backup_encInvalidFormat);
  }

  int offset = headerLength;
  final salt = Uint8List.sublistView(bytes, offset, offset + 16);
  offset += 16;

  final nonce = Uint8List.sublistView(bytes, offset, offset + 12);
  offset += 12;

  const macLength = 16;
  final cipherTextLength = bytes.length - offset - macLength;
  if (cipherTextLength <= 0) {
    throw FormatException(l10n.backup_encCorrupted);
  }

  final cipherText =
      Uint8List.sublistView(bytes, offset, offset + cipherTextLength);
  final macBytes = Uint8List.sublistView(bytes, bytes.length - macLength);

  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: req.iterations,
    bits: 256,
  );
  final aesGcm = AesGcm.with256bits();

  final derivedSecretKey = await pbkdf2.deriveKey(
    secretKey: SecretKey(utf8.encode(req.password)),
    nonce: salt,
  );

  final secretBox = SecretBox(
    cipherText,
    nonce: nonce,
    mac: Mac(macBytes),
  );

  try {
    final decryptedBytes = await aesGcm.decrypt(
      secretBox,
      secretKey: derivedSecretKey,
    );
    return decryptedBytes is Uint8List
        ? decryptedBytes
        : Uint8List.fromList(decryptedBytes);
  } on SecretBoxAuthenticationError {
    throw FormatException(l10n.backup_encWrongPassword);
  } on OutOfMemoryError {
    rethrow;
  } on FormatException {
    rethrow;
  } catch (e) {
    throw FormatException('${l10n.backup_encCorrupted} ($e)');
  }
}

class BackupEncryptionService {
  static const String magicHeader = 'EXPENSY_ENC_V1';
  static final Uint8List _magicHeaderBytes =
      Uint8List.fromList(utf8.encode(magicHeader));
  static const int _pbkdf2Iterations = 100000;

  /// Strips a leading UTF-8 BOM (`\uFEFF`) if present.
  static String stripUtf8Bom(String s) =>
      s.isNotEmpty && s.codeUnitAt(0) == 0xFEFF ? s.substring(1) : s;

  /// Determines if raw bytes represent an encrypted Expensy backup file.
  static bool isEncrypted(List<int> bytes) =>
      _matchesHeader(bytes, _magicHeaderBytes);

  /// Encrypts raw binary [data] (e.g. a ZIP archive or UTF-8 JSON bytes) using
  /// [password] with PBKDF2 (100k rounds) + AES-GCM-256 on a background isolate.
  /// Binary format:
  /// [magicHeader: 14 bytes ASCII]
  /// [salt: 16 bytes]
  /// [nonce/iv: 12 bytes]
  /// [ciphertext + 16 bytes auth tag]
  static Future<Uint8List> encryptBytes({
    required Uint8List data,
    required String password,
  }) {
    if (password.isEmpty) {
      throw ArgumentError.value(
        password,
        'password',
        'Backup encryption password cannot be empty',
      );
    }
    return compute(
      _encryptInIsolate,
      _EncryptRequest(
        data: data,
        password: password,
        magicHeaderBytes: _magicHeaderBytes,
        iterations: _pbkdf2Iterations,
      ),
    );
  }

  /// Encrypts plaintext [jsonStr] using [password] with PBKDF2 (100k rounds) + AES-GCM-256.
  static Future<Uint8List> encrypt({
    required String jsonStr,
    required String password,
  }) =>
      encryptBytes(
        data: Uint8List.fromList(utf8.encode(jsonStr)),
        password: password,
      );

  /// Decrypts encrypted backup bytes into raw plaintext bytes using [password]
  /// on a background isolate.
  /// Throws [FormatException] if password or payload is invalid.
  static Future<Uint8List> decryptBytes({
    required List<int> bytes,
    required String password,
  }) =>
      compute(
        _decryptInIsolate,
        _DecryptRequest(
          bytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
          password: password,
          magicHeaderBytes: _magicHeaderBytes,
          iterations: _pbkdf2Iterations,
          languageCode: ServiceLocalizations.effectiveLanguageCode,
        ),
      );

  /// Decrypts encrypted backup bytes into a UTF-8 string using [password],
  /// stripping a leading UTF-8 BOM if present.
  static Future<String> decrypt({
    required List<int> bytes,
    required String password,
  }) async {
    final decrypted = await decryptBytes(bytes: bytes, password: password);
    return stripUtf8Bom(utf8.decode(decrypted));
  }
}
