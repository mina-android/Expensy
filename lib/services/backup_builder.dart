// lib/services/backup_builder.dart
import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../utils/service_localizations.dart';
import 'backup_encryption_service.dart';
import 'invoice_storage_service.dart';

class BackupArtifact {
  final Uint8List bytes;
  final String fileName;
  final String mimeType;
  final List<String> skippedInvoiceFiles;

  const BackupArtifact({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
    this.skippedInvoiceFiles = const [],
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

class _BuildZipRequest {
  final Map<String, dynamic> data;
  final Map<String, Uint8List> invoiceFiles;
  final String languageCode;

  const _BuildZipRequest({
    required this.data,
    required this.invoiceFiles,
    required this.languageCode,
  });
}

class _UnpackZipRequest {
  final Uint8List zipBytes;
  final String languageCode;

  const _UnpackZipRequest({
    required this.zipBytes,
    required this.languageCode,
  });
}

Uint8List _buildZipIsolate(_BuildZipRequest req) {
  // Isolates do not inherit static state: restore the caller's language.
  ServiceLocalizations.setLanguageCode(req.languageCode);
  return BackupBuilder.buildZipFromData(req.data,
      invoiceFiles: req.invoiceFiles);
}

UnpackedZipBackup _unpackZipIsolate(_UnpackZipRequest req) {
  ServiceLocalizations.setLanguageCode(req.languageCode);
  return BackupBuilder.unpackZipBytes(req.zipBytes);
}

class BackupBuilder {
  static const String backupJsonEntry = 'backup.json';
  static const String invoicesPrefix = 'invoices/';

  /// Safety caps against zip bombs during archive unpacking.
  static const int maxTotalDecompressedBytes = 512 * 1024 * 1024;
  static const int maxSingleEntryBytes = 64 * 1024 * 1024;

  /// Strips a leading UTF-8 BOM (`\uFEFF`) if present.
  static String stripUtf8Bom(String s) =>
      BackupEncryptionService.stripUtf8Bom(s);

  /// Returns true when [bytes] begin with the ZIP local file header (`PK\x03\x04`).
  static bool isZipBytes(List<int> bytes) {
    return bytes.length >= 4 &&
        bytes[0] == 0x50 &&
        bytes[1] == 0x4B &&
        bytes[2] == 0x03 &&
        bytes[3] == 0x04;
  }

  /// Decodes an invoice row's `file_paths` field directly without constructing
  /// a full `Invoice` model (resilient to unrelated column type differences).
  static List<String> decodeInvoiceFilePaths(dynamic raw) {
    if (raw is List) {
      return raw
          .where((e) => e != null)
          .map((e) => e.toString())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (raw is! String) return const [];
    final s = raw.trim();
    if (s.isEmpty || s == '[]') return const [];
    try {
      final decoded = jsonDecode(s);
      if (decoded is List) {
        return decoded
            .where((e) => e != null)
            .map((e) => e.toString())
            .where((str) => str.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Fallback for legacy escaped-string arrays.
      if (s.startsWith('[') && s.endsWith(']')) {
        final inner = s.substring(1, s.length - 1).trim();
        if (inner.isEmpty) return const [];
        final parts = <String>[];
        final re = RegExp(r'"((?:\\.|[^"\\])*)"');
        for (final m in re.allMatches(inner)) {
          final val = m
              .group(1)!
              .replaceAll(r'\"', '"')
              .replaceAll(r'\\', '\\');
          if (val.isNotEmpty) parts.add(val);
        }
        return parts;
      }
    }
    return const [];
  }

  /// Collects all relative invoice file paths referenced by `data['invoices']`.
  static List<String> collectInvoiceRelativePaths(Map<String, dynamic> data) {
    final invRows = data['invoices'];
    if (invRows is! List) return const [];
    final relPaths = <String>[];
    for (final row in invRows) {
      if (row is Map) {
        relPaths.addAll(decodeInvoiceFilePaths(row['file_paths']));
      }
    }
    return relPaths;
  }

  /// Packages [data] as `backup.json` plus raw [invoiceFiles] under `invoices/`
  /// into a portable `.zip` archive byte array (synchronous).
  static Uint8List buildZipFromData(
    Map<String, dynamic> data, {
    Map<String, Uint8List> invoiceFiles = const {},
  }) {
    final cleanData = Map<String, dynamic>.from(data)
      ..remove('invoice_files')
      ..remove('_invoice_files_bytes');

    // Compact JSON reduces memory pressure and archive size significantly.
    final jsonBytes = Uint8List.fromList(utf8.encode(jsonEncode(cleanData)));

    final archive = Archive();
    archive.addFile(ArchiveFile(backupJsonEntry, jsonBytes.length, jsonBytes));

    for (final entry in invoiceFiles.entries) {
      final normRel = InvoiceStorageService.normalizeRelativePath(entry.key);
      if (!InvoiceStorageService.isSafeRelativePath(normRel)) continue;
      final zipPath = '$invoicesPrefix$normRel';
      final bytes = entry.value;
      final lower = normRel.toLowerCase();
      final isAlreadyCompressed = lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.png') ||
          lower.endsWith('.webp') ||
          lower.endsWith('.pdf');
      if (isAlreadyCompressed) {
        archive.addFile(ArchiveFile.noCompress(zipPath, bytes.length, bytes));
      } else {
        archive.addFile(ArchiveFile(zipPath, bytes.length, bytes));
      }
    }

    final encoded = ZipEncoder().encode(archive);
    if (encoded == null) {
      throw StateError(ServiceLocalizations.current.backup_zipEncodeFailed);
    }
    return Uint8List.fromList(encoded);
  }

  /// Offloads JSON + ZIP encoding to a background isolate so UI never freezes.
  static Future<Uint8List> buildZipFromDataAsync(
    Map<String, dynamic> data, {
    Map<String, Uint8List> invoiceFiles = const {},
  }) =>
      compute(
        _buildZipIsolate,
        _BuildZipRequest(
          data: data,
          invoiceFiles: invoiceFiles,
          languageCode: ServiceLocalizations.effectiveLanguageCode,
        ),
      );

  /// Unpacks a `.zip` backup archive into its JSON metadata and raw invoice files (synchronous).
  /// Supports both root-level (`backup.json` + `invoices/*`) and single wrapper-folder
  /// (`folder/backup.json` + `folder/invoices/*`) archives, ignores `.json` files inside
  /// `invoices/` when locating the backup JSON, strips UTF-8 BOM, and enforces decompressed
  /// size limits against zip bombs.
  static UnpackedZipBackup unpackZipBytes(List<int> zipBytes) {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final entries = <({ArchiveFile file, String normName})>[];

    for (final file in archive.files) {
      if (!file.isFile) continue;
      final name = InvoiceStorageService.normalizeRelativePath(file.name);
      if (!InvoiceStorageService.isSafeRelativePath(name)) continue;
      entries.add((file: file, normName: name));
    }

    // Pass 1: Locate the backup JSON (prefer root `backup.json`, then single-folder
    // `<wrapper>/backup.json`, then any `.json` NOT inside an `invoices/` directory).
    ArchiveFile? jsonFile;
    String wrapperPrefix = '';

    for (final e in entries) {
      if (e.normName == backupJsonEntry) {
        jsonFile = e.file;
        wrapperPrefix = '';
        break;
      }
    }

    if (jsonFile == null) {
      for (final e in entries) {
        final slashIdx = e.normName.indexOf('/');
        if (slashIdx > 0 &&
            e.normName.indexOf('/', slashIdx + 1) == -1 &&
            e.normName.substring(slashIdx + 1) == backupJsonEntry) {
          jsonFile = e.file;
          wrapperPrefix = e.normName.substring(0, slashIdx + 1);
          break;
        }
      }
    }

    if (jsonFile == null) {
      for (final e in entries) {
        final lower = e.normName.toLowerCase();
        if (!lower.endsWith('.json')) continue;
        // Never mistake an attachment inside invoices/ for backup.json.
        if (lower.startsWith(invoicesPrefix) ||
            lower.contains('/$invoicesPrefix')) {
          continue;
        }
        jsonFile = e.file;
        final slashIdx = e.normName.indexOf('/');
        if (slashIdx > 0 && e.normName.indexOf('/', slashIdx + 1) == -1) {
          wrapperPrefix = e.normName.substring(0, slashIdx + 1);
        }
        break;
      }
    }

    if (jsonFile == null) {
      throw FormatException(ServiceLocalizations.current.backup_zipMissingJson);
    }

    // Pre-check declared uncompressed sizes before decompressing.
    int totalBytes = 0;
    if (jsonFile.size > maxSingleEntryBytes) {
      throw const FormatException(
        'Backup archive JSON entry exceeds the maximum safe size limit.',
      );
    }

    final jsonContent = jsonFile.content;
    if (jsonContent is! List<int>) {
      throw FormatException(
        ServiceLocalizations.current.backup_zipReadJsonFailed,
      );
    }
    if (jsonContent.length > maxSingleEntryBytes) {
      throw const FormatException(
        'Backup archive JSON entry exceeds the maximum safe size limit.',
      );
    }
    totalBytes += jsonContent.length;

    // Pass 2: Extract invoice attachments relative to root or detected single wrapper folder.
    final invoiceFiles = <String, Uint8List>{};
    final effectiveInvoicesPrefix = '$wrapperPrefix$invoicesPrefix';
    for (final e in entries) {
      if (identical(e.file, jsonFile)) continue;
      if (!e.normName.startsWith(effectiveInvoicesPrefix)) continue;
      final rel = e.normName.substring(effectiveInvoicesPrefix.length);
      if (!InvoiceStorageService.isSafeRelativePath(rel)) continue;
      if (e.file.size > maxSingleEntryBytes ||
          totalBytes + e.file.size > maxTotalDecompressedBytes) {
        throw const FormatException(
          'Backup archive exceeds the maximum safe decompressed size limit.',
        );
      }
      final content = e.file.content;
      if (content is List<int>) {
        if (content.length > maxSingleEntryBytes ||
            totalBytes + content.length > maxTotalDecompressedBytes) {
          throw const FormatException(
            'Backup archive exceeds the maximum safe decompressed size limit.',
          );
        }
        totalBytes += content.length;
        invoiceFiles[rel] =
            content is Uint8List ? content : Uint8List.fromList(content);
      }
    }

    return UnpackedZipBackup(
      jsonStr: stripUtf8Bom(utf8.decode(jsonContent)),
      invoiceFiles: invoiceFiles,
    );
  }

  /// Offloads ZIP decoding + UTF-8 extraction to a background isolate.
  static Future<UnpackedZipBackup> unpackZipBytesAsync(List<int> zipBytes) =>
      compute(
        _unpackZipIsolate,
        _UnpackZipRequest(
          zipBytes:
              zipBytes is Uint8List ? zipBytes : Uint8List.fromList(zipBytes),
          languageCode: ServiceLocalizations.effectiveLanguageCode,
        ),
      );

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
    List<String> skippedInvoiceFiles = const [];
    final relPaths = collectInvoiceRelativePaths(data);
    if (relPaths.isNotEmpty) {
      try {
        final exported = await InvoiceStorageService().exportFilesWithReport(relPaths);
        invoiceFiles = exported.bytes;
        skippedInvoiceFiles = exported.skipped;
        if (skippedInvoiceFiles.isNotEmpty) {
          debugPrint(
            'BackupBuilder: skipped ${skippedInvoiceFiles.length} invoice file(s): '
            '${skippedInvoiceFiles.join(', ')}',
          );
        }
      } catch (e) {
        debugPrint('BackupBuilder: failed exporting invoice attachments: $e');
        skippedInvoiceFiles = List<String>.unmodifiable(relPaths.toSet());
      }
    }

    data['settings'] = settingsJson;
    data['exported_at'] = dt.toIso8601String();

    final zipBytes =
        await buildZipFromDataAsync(data, invoiceFiles: invoiceFiles);

    if (password != null && password.isNotEmpty) {
      final encryptedBytes = await BackupEncryptionService.encryptBytes(
        data: zipBytes,
        password: password,
      );
      return BackupArtifact(
        bytes: encryptedBytes,
        fileName: '${namePrefix}_$timestamp.enc',
        mimeType: 'application/octet-stream',
        skippedInvoiceFiles: skippedInvoiceFiles,
      );
    } else {
      return BackupArtifact(
        bytes: zipBytes,
        fileName: '${namePrefix}_$timestamp.zip',
        mimeType: 'application/zip',
        skippedInvoiceFiles: skippedInvoiceFiles,
      );
    }
  }
}
