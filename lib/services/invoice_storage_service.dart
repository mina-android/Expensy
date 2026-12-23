// lib/services/invoice_storage_service.dart
// note: Manages local invoice scan/PDF storage, native ML Kit scanning/OCR channel,
// compression, cleanup, and self-contained base64 backup embedding.
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum ScanStatus { ok, cancelled, error }

class ScanDocumentResult {
  final ScanStatus status;
  final List<String> filePaths;
  final String ocrText;
  final String? errorMessage;

  const ScanDocumentResult({
    this.status = ScanStatus.ok,
    this.filePaths = const [],
    this.ocrText = '',
    this.errorMessage,
  });

  bool get isOk => status == ScanStatus.ok && filePaths.isNotEmpty;
  bool get isCancelled => status == ScanStatus.cancelled;
}

class InvoiceStorageService {
  static final InvoiceStorageService _instance = InvoiceStorageService._();
  factory InvoiceStorageService() => _instance;
  InvoiceStorageService._();

  static const _channel = MethodChannel('com.ma.expensy/invoices');

  Future<Directory> _baseDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'invoices'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<String> absolutePath(String relativePath) async {
    final base = await _baseDir();
    return p.join(base.path, relativePath);
  }

  /// Launches native ML Kit Document Scanner (with automatic native camera fallback
  /// and offline OCR on page 1). Distinguishes user cancellation from real errors.
  Future<ScanDocumentResult> scanWithMlKit() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('scanDocument');
      if (res == null) {
        return const ScanDocumentResult(status: ScanStatus.cancelled);
      }
      final statusStr = (res['status'] as String?) ?? 'ok';
      if (statusStr == 'cancelled') {
        return const ScanDocumentResult(status: ScanStatus.cancelled);
      }
      if (statusStr == 'error') {
        return ScanDocumentResult(
          status: ScanStatus.error,
          errorMessage: res['message'] as String?,
        );
      }
      final paths = (res['filePaths'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [];
      final text = (res['ocrText'] as String?) ?? '';
      if (paths.isEmpty) {
        return const ScanDocumentResult(status: ScanStatus.cancelled);
      }
      return ScanDocumentResult(
        status: ScanStatus.ok,
        filePaths: paths,
        ocrText: text,
      );
    } on PlatformException catch (e) {
      debugPrint('scanWithMlKit PlatformException: ${e.code} ${e.message}');
      return ScanDocumentResult(
        status: ScanStatus.error,
        errorMessage: e.message ?? e.code,
      );
    } catch (e) {
      debugPrint('scanWithMlKit warning: $e');
      return ScanDocumentResult(
        status: ScanStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Runs 100% offline ML Kit OCR on an image file path.
  Future<String> runOcr(String absoluteFilePath) async {
    try {
      final text = await _channel.invokeMethod<String>(
        'runOcrOnImage',
        {'path': absoluteFilePath},
      );
      return text ?? '';
    } catch (e) {
      debugPrint('runOcr warning: $e');
      return '';
    }
  }

  /// Copies & compresses a picked/scanned image or PDF into `<appDocs>/invoices/<invoiceId>/`.
  /// Returns the relative path (e.g. `<invoiceId>/page_0.jpg`).
  Future<String> persistFile({
    required String invoiceId,
    required String sourcePath,
    required int index,
    bool isPdf = false,
  }) async {
    final base = await _baseDir();
    final invDir = Directory(p.join(base.path, invoiceId));
    if (!invDir.existsSync()) invDir.createSync(recursive: true);

    final ext = isPdf ? 'pdf' : 'jpg';
    final relPath = '$invoiceId/page_${DateTime.now().millisecondsSinceEpoch}_$index.$ext';
    final destPath = p.join(base.path, relPath);

    if (isPdf) {
      await File(sourcePath).copy(destPath);
      return relPath;
    }

    // Attempt native JPEG compression (max 1600px, quality 78)
    try {
      final ok = await _channel.invokeMethod<bool>('compressInvoiceImage', {
        'sourcePath': sourcePath,
        'destPath': destPath,
        'maxDim': 1600,
        'quality': 78,
      });
      if (ok == true && File(destPath).existsSync()) {
        return relPath;
      }
    } catch (_) {}

    // Fallback: direct copy
    await File(sourcePath).copy(destPath);
    return relPath;
  }

  Future<void> deleteInvoiceFiles(String invoiceId) async {
    try {
      final base = await _baseDir();
      final invDir = Directory(p.join(base.path, invoiceId));
      if (invDir.existsSync()) {
        await invDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('deleteInvoiceFiles warning: $e');
    }
  }

  Future<void> deleteSingleFile(String relativePath) async {
    try {
      final full = await absolutePath(relativePath);
      final f = File(full);
      if (f.existsSync()) await f.delete();
    } catch (_) {}
  }

  /// Exports all invoice files referenced by [relativePaths] as raw binary bytes
  /// `{relativePath: Uint8List}` for compact `.zip` backup archives.
  Future<Map<String, Uint8List>> exportFilesAsBytes(
    Iterable<String> relativePaths,
  ) async {
    final out = <String, Uint8List>{};
    final base = await _baseDir();
    for (final rel in relativePaths) {
      try {
        if (rel.contains('..')) continue;
        final f = File(p.join(base.path, rel));
        if (!f.existsSync()) continue;
        final bytes = await f.readAsBytes();
        // Safety cap: skip corrupted >20MB single file
        if (bytes.length > 20 * 1024 * 1024) continue;
        out[rel] = bytes;
      } catch (e) {
        debugPrint('exportFilesAsBytes warning ($rel): $e');
      }
    }
    return out;
  }

  /// Safely deletes all files and subdirectories under `<appDocs>/invoices/`.
  Future<void> clearAllInvoiceFiles() async {
    try {
      final base = await _baseDir();
      if (!base.existsSync()) return;
      for (final entity in base.listSync()) {
        try {
          entity.deleteSync(recursive: true);
        } catch (e) {
          debugPrint('clearAllInvoiceFiles entry warning (${entity.path}): $e');
        }
      }
    } catch (e) {
      debugPrint('clearAllInvoiceFiles warning: $e');
    }
  }

  /// Restores raw binary `{relativePath: Uint8List}` invoice files from a `.zip` backup.
  Future<void> restoreFilesFromBytes(
    Map<String, Uint8List> filesMap, {
    bool clearExisting = false,
  }) async {
    if (clearExisting) {
      await clearAllInvoiceFiles();
    }
    final base = await _baseDir();
    for (final entry in filesMap.entries) {
      try {
        final rel = entry.key;
        if (rel.contains('..') || rel.startsWith('/') || rel.startsWith('\\')) {
          continue; // path traversal safety guard
        }
        final bytes = entry.value;
        if (bytes.isEmpty) continue;
        final dest = File(p.join(base.path, rel));
        dest.parent.mkdirsSync();
        await dest.writeAsBytes(bytes, flush: true);
      } catch (e) {
        debugPrint('restoreFilesFromBytes warning (${entry.key}): $e');
      }
    }
  }

  /// Exports all invoice files referenced by [relativePaths] into a
  /// `{relativePath: base64Bytes}` map for legacy self-contained JSON backups.
  Future<Map<String, String>> exportFilesAsBase64(
    Iterable<String> relativePaths,
  ) async {
    final raw = await exportFilesAsBytes(relativePaths);
    return raw.map((k, v) => MapEntry(k, base64Encode(v)));
  }

  /// Restores embedded `{relativePath: base64Bytes}` files from a legacy JSON backup.
  Future<void> restoreFilesFromBase64(
    Map<String, dynamic> filesMap, {
    bool clearExisting = false,
  }) async {
    if (clearExisting) {
      await clearAllInvoiceFiles();
    }
    final base = await _baseDir();
    for (final entry in filesMap.entries) {
      try {
        final rel = entry.key;
        if (rel.contains('..') || rel.startsWith('/') || rel.startsWith('\\')) {
          continue; // path traversal safety guard
        }
        final val = entry.value;
        if (val is! String || val.isEmpty) continue;
        final bytes = base64Decode(val);
        final dest = File(p.join(base.path, rel));
        dest.parent.mkdirsSync();
        await dest.writeAsBytes(bytes, flush: true);
      } catch (e) {
        debugPrint('restoreFilesFromBase64 warning (${entry.key}): $e');
      }
    }
  }
}

extension on Directory {
  void mkdirsSync() {
    if (!existsSync()) createSync(recursive: true);
  }
}
