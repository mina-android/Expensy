// lib/services/backup_builder.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/models.dart';
import 'backup_encryption_service.dart';
import 'invoice_storage_service.dart';

class BackupArtifact {
  final Uint8List bytes;
  final String fileName;
  final String mimeType;

  const BackupArtifact({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });
}

class UnpackedZipBackup {
  final String jsonStr;
  final Map<String, Uint8List> invoiceFiles;

  const UnpackedZipBackup({
    required this.jsonStr,
    required this.invoiceFiles,
  });
}

class BackupBuilder {
  static const String backupJsonEntry = 'backup.json';
  static const String invoicesPrefix = 'invoices/';

  /// Returns true when [bytes] begin with the ZIP local file header (`PK\x03\x04`).
  static bool isZipBytes(List<int> bytes) {
    return bytes.length >= 4 &&
        bytes[0] == 0x50 &&
        bytes[1] == 0x4B &&
        bytes[2] == 0x03 &&
        bytes[3] == 0x04;
  }

  /// Collects all relative invoice file paths referenced by `data['invoices']`.
  static List<String> collectInvoiceRelativePaths(Map<String, dynamic> data) {
    final invRows = data['invoices'] as List<dynamic>? ?? const [];
    final relPaths = <String>[];
    for (final row in invRows) {
      if (row is Map) {
        final inv = Invoice.fromMap(Map<String, dynamic>.from(row));
        relPaths.addAll(inv.filePaths);
      }
    }
    return relPaths;
  }

  /// Packages [data] as `backup.json` plus raw [invoiceFiles] under `invoices/`
  /// into a portable `.zip` archive byte array.
  static Uint8List buildZipFromData(
    Map<String, dynamic> data, {
    Map<String, Uint8List> invoiceFiles = const {},
  }) {
    final cleanData = Map<String, dynamic>.from(data)
      ..remove('invoice_files')
      ..remove('_invoice_files_bytes');

    final jsonBytes = Uint8List.fromList(
      utf8.encode(const JsonEncoder.withIndent('  ').convert(cleanData)),
    );

    final archive = Archive();
    archive.addFile(ArchiveFile(backupJsonEntry, jsonBytes.length, jsonBytes));

    for (final entry in invoiceFiles.entries) {
      final normRel = entry.key.replaceAll('\\', '/');
      if (normRel.contains('..') || normRel.startsWith('/')) continue;
      final zipPath = '$invoicesPrefix$normRel';
      final bytes = entry.value;
      final lower = normRel.toLowerCase();
      final isAlreadyCompressed = lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.png') ||
          lower.endsWith('.webp');
      if (isAlreadyCompressed) {
        archive.addFile(ArchiveFile.noCompress(zipPath, bytes.length, bytes));
      } else {
        archive.addFile(ArchiveFile(zipPath, bytes.length, bytes));
      }
    }

    final encoded = ZipEncoder().encode(archive);
    if (encoded == null) {
      throw StateError('Failed to encode backup ZIP archive.');
    }
    return Uint8List.fromList(encoded);
  }

  /// Unpacks a `.zip` backup archive into its JSON metadata and raw invoice files.
  static UnpackedZipBackup unpackZipBytes(List<int> zipBytes) {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    ArchiveFile? jsonFile;
    final invoiceFiles = <String, Uint8List>{};

    for (final file in archive.files) {
      if (!file.isFile) continue;
      final name = file.name.replaceAll('\\', '/');
      if (name.contains('..') || name.startsWith('/')) continue;

      if (name == backupJsonEntry) {
        jsonFile = file;
      } else if (jsonFile == null && name.toLowerCase().endsWith('.json')) {
        jsonFile = file;
      } else if (name.startsWith(invoicesPrefix)) {
        final rel = name.substring(invoicesPrefix.length);
        if (rel.isEmpty || rel.contains('..') || rel.startsWith('/')) continue;
        final content = file.content;
        if (content is List<int>) {
          invoiceFiles[rel] = Uint8List.fromList(content);
        }
      }
    }

    if (jsonFile == null) {
      throw const FormatException(
        'Invalid backup archive: backup.json not found inside ZIP.',
      );
    }

    final jsonContent = jsonFile.content;
    if (jsonContent is! List<int>) {
      throw const FormatException(
        'Invalid backup archive: could not read backup.json.',
      );
    }

    return UnpackedZipBackup(
      jsonStr: utf8.decode(jsonContent),
      invoiceFiles: invoiceFiles,
    );
  }

  /// Builds a full self-contained `.zip` backup (or AES-GCM-256 encrypted `.enc`
  /// wrapping the `.zip` bytes when [password] is provided).
  static Future<BackupArtifact> build({
    required Map<String, dynamic> settingsJson,
    String? password,
    String namePrefix = 'expensy_backup',
    DateTime? now,
  }) async {
    final dt = now ?? DateTime.now();
    final timestamp = DateFormat('yyyyMMdd_HHmmss', 'en_US').format(dt);
    final data = await DBHelper.exportAll();

    Map<String, Uint8List> invoiceFiles = const {};
    try {
      final relPaths = collectInvoiceRelativePaths(data);
      if (relPaths.isNotEmpty) {
        invoiceFiles =
            await InvoiceStorageService().exportFilesAsBytes(relPaths);
      }
    } catch (_) {}

    data['settings'] = settingsJson;
    data['exported_at'] = dt.toIso8601String();

    final zipBytes = buildZipFromData(data, invoiceFiles: invoiceFiles);

    if (password != null && password.isNotEmpty) {
      final encryptedBytes = await BackupEncryptionService.encryptBytes(
        data: zipBytes,
        password: password,
      );
      return BackupArtifact(
        bytes: encryptedBytes,
        fileName: '${namePrefix}_$timestamp.enc',
        mimeType: 'application/octet-stream',
      );
    } else {
      return BackupArtifact(
        bytes: zipBytes,
        fileName: '${namePrefix}_$timestamp.zip',
        mimeType: 'application/zip',
      );
    }
  }
}
