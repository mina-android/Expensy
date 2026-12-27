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

class ExportedInvoiceFiles {
  final Map<String, Uint8List> bytes;
  final List<String> skipped;

  const ExportedInvoiceFiles({
    required this.bytes,
    required this.skipped,
  });
}

class InvoiceStorageService {
  static const int maxSingleFileBytes = 20 * 1024 * 1024;
  static final RegExp _windowsDrivePrefix = RegExp(r'^[a-zA-Z]:');

  static final InvoiceStorageService _instance = InvoiceStorageService._();
  factory InvoiceStorageService() => _instance;
  InvoiceStorageService._();

  static const _channel = MethodChannel('com.ma.expensy/invoices');

  /// Validates that [rawRel] is a safe relative path without traversal segments,
  /// leading separators, Windows drive letters, or NUL bytes.
  /// Allows legitimate filenames containing consecutive dots (e.g. `receipt..1.jpg`).
  static bool isSafeRelativePath(String rawRel) {
    if (rawRel.isEmpty || rawRel.contains('\x00')) return false;
    final norm = rawRel.replaceAll('\\', '/');
    if (norm.startsWith('/') ||
        norm.endsWith('/') ||
        _windowsDrivePrefix.hasMatch(norm) ||
        p.isAbsolute(rawRel)) {
      return false;
    }
    final segments = norm.split('/');
    for (final seg in segments) {
      if (seg.isEmpty || seg == '.' || seg == '..') return false;
    }
    return true;
  }

  /// Normalizes path separators to POSIX `/` after stripping optional leading `./`.
  static String normalizeRelativePath(String rawRel) {
    var norm = rawRel.replaceAll('\\', '/');
    while (norm.startsWith('./')) {
      norm = norm.substring(2);
    }
    return norm;
  }

  String _detectImageExtension(String sourcePath) {
    try {
      final f = File(sourcePath);
      if (f.existsSync()) {
        final raf = f.openSync(mode: FileMode.read);
        try {
          final header = raf.readSync(12);
          // PNG: 89 50 4E 47
          if (header.length >= 4 &&
              header[0] == 0x89 &&
              header[1] == 0x50 &&
              header[2] == 0x4E &&
              header[3] == 0x47) {
            return 'png';
          }
          // WEBP: RIFF....WEBP
          if (header.length >= 12 &&
              header[0] == 0x52 &&
              header[1] == 0x49 &&
              header[2] == 0x46 &&
              header[3] == 0x46 &&
              header[8] == 0x57 &&
              header[9] == 0x45 &&
              header[10] == 0x42 &&
              header[11] == 0x50) {
            return 'webp';
          }
          // JPEG: FF D8 FF
          if (header.length >= 3 &&
              header[0] == 0xFF &&
              header[1] == 0xD8 &&
              header[2] == 0xFF) {
            return 'jpg';
          }
        } finally {
          raf.closeSync();
        }
      }
    } catch (_) {}
    final ext = p.extension(sourcePath).toLowerCase().replaceFirst('.', '');
    if (ext == 'png' || ext == 'webp' || ext == 'jpeg' || ext == 'jpg') {
      return ext == 'jpeg' ? 'jpg' : ext;
    }
    return 'jpg';
  }

  Future<Directory>? _baseDirFuture;
  Directory? _cachedBaseDir;

  Future<Directory> _resolveBaseDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'invoices'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<Directory> _baseDir() async {
    final cached = _cachedBaseDir;
    if (cached != null) {
      if (cached.existsSync()) return cached;
      _cachedBaseDir = null;
      _baseDirFuture = null;
    }
    final future = _baseDirFuture ??= _resolveBaseDir();
    final dir = await future;
    _cachedBaseDir = dir;
    return dir;
  }

  @visibleForTesting
  void resetBaseDirCache() {
    _cachedBaseDir = null;
    _baseDirFuture = null;
  }

  Future<String> absolutePath(String relativePath) async {
    final base = await _baseDir();
    return p.join(base.path, relativePath);
  }

  String? _normalizeLangHint(String? langHint) {
    final trimmed = langHint?.trim();
    if (trimmed == null || trimmed.isEmpty || trimmed == 'system') {
      return null;
    }
    return trimmed;
  }

  /// Launches native ML Kit Document Scanner (with automatic native camera fallback
  /// and offline OCR across scanned pages). Distinguishes user cancellation from real errors.
  Future<ScanDocumentResult> scanWithMlKit({String? langHint}) async {
    try {
      final normalizedLang = _normalizeLangHint(langHint);
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'scanDocument',
        normalizedLang != null ? {'langHint': normalizedLang} : null,
      );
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

  /// Runs 100% offline OCR (ML Kit + Tesseract Arabic when applicable) on an image file path.
  Future<String> runOcr(String absoluteFilePath, {String? langHint}) async {
    try {
      final normalizedLang = _normalizeLangHint(langHint);
      final text = await _channel.invokeMethod<String>(
        'runOcrOnImage',
        {
          'path': absoluteFilePath,
          if (normalizedLang != null) 'langHint': normalizedLang,
        },
      );
      return text ?? '';
    } catch (e) {
      debugPrint('runOcr warning: $e');
      return '';
    }
  }

  /// Runs 100% offline OCR across multiple image paths (native caps at 5 pages,
  /// prioritizing page 1 and the last page).
  Future<String> runOcrMulti(List<String> paths, {String? langHint}) async {
    if (paths.isEmpty) return '';
    try {
      final normalizedLang = _normalizeLangHint(langHint);
      final text = await _channel.invokeMethod<String>(
        'runOcrMulti',
        {
          'paths': paths,
          if (normalizedLang != null) 'langHint': normalizedLang,
        },
      );
      return text ?? '';
    } catch (e) {
      debugPrint('runOcrMulti warning: $e');
      return '';
    }
  }

  /// Copies & compresses a picked/scanned image or PDF into `<appDocs>/invoices/<invoiceId>/`.
  /// Returns the relative path (e.g. `<invoiceId>/page_...jpg`).
  Future<String> persistFile({
    required String invoiceId,
    required String sourcePath,
    required int index,
    bool isPdf = false,
  }) async {
    if (!isSafeRelativePath(invoiceId) || invoiceId.contains('/') || invoiceId.contains('\\')) {
      throw ArgumentError.value(invoiceId, 'invoiceId', 'Invalid invoiceId');
    }
    final base = await _baseDir();
    final invDir = Directory(p.join(base.path, invoiceId));
    if (!invDir.existsSync()) invDir.createSync(recursive: true);

    final ts = DateTime.now().millisecondsSinceEpoch;

    if (isPdf) {
      final relPath = '$invoiceId/page_${ts}_$index.pdf';
      final destPath = p.join(base.path, relPath);
      await File(sourcePath).copy(destPath);
      return relPath;
    }

    final jpgRelPath = '$invoiceId/page_${ts}_$index.jpg';
    final jpgDestPath = p.join(base.path, jpgRelPath);

    // Attempt native JPEG compression using thermal-friendly native defaults
    // (shortEdgeCap: 1200, maxEdgeCap: 2400, quality: 82; skips re-compressing upright <=650 KB files).
    try {
      final ok = await _channel.invokeMethod<bool>('compressInvoiceImage', {
        'sourcePath': sourcePath,
        'destPath': jpgDestPath,
      });
      if (ok == true && File(jpgDestPath).existsSync()) {
        return jpgRelPath;
      }
    } catch (_) {}

    // Fallback: direct copy preserving actual image format extension (.png/.webp/.jpg).
    final ext = _detectImageExtension(sourcePath);
    final relPath = '$invoiceId/page_${ts}_$index.$ext';
    final destPath = p.join(base.path, relPath);
    await File(sourcePath).copy(destPath);
    return relPath;
  }

  Future<void> deleteInvoiceFiles(String invoiceId) async {
    try {
      if (!isSafeRelativePath(invoiceId) ||
          invoiceId.contains('/') ||
          invoiceId.contains('\\')) {
        return;
      }
      final base = await _baseDir();
      final invDir = Directory(p.join(base.path, invoiceId));
      if (!p.isWithin(base.path, invDir.path)) return;
      if (invDir.existsSync()) {
        await invDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('deleteInvoiceFiles warning: $e');
    }
  }

  Future<void> deleteSingleFile(String relativePath) async {
    try {
      final norm = normalizeRelativePath(relativePath);
      if (!isSafeRelativePath(norm)) return;
      final base = await _baseDir();
      final full = p.normalize(p.join(base.path, norm));
      if (!p.isWithin(base.path, full)) return;
      final f = File(full);
      if (f.existsSync()) await f.delete();
    } catch (_) {}
  }

  /// Exports all invoice files referenced by [relativePaths] as raw binary bytes
  /// along with a list of any skipped/missing/oversized/unreadable relative paths.
  Future<ExportedInvoiceFiles> exportFilesWithReport(
    Iterable<String> relativePaths,
  ) async {
    final out = <String, Uint8List>{};
    final skipped = <String>[];
    final base = await _baseDir();
    final seen = <String>{};

    for (final rawRel in relativePaths) {
      final rel = normalizeRelativePath(rawRel);
      if (!seen.add(rel)) continue;
      try {
        if (!isSafeRelativePath(rel)) {
          skipped.add(rawRel);
          continue;
        }
        final fullPath = p.normalize(p.join(base.path, rel));
        if (!p.isWithin(base.path, fullPath)) {
          skipped.add(rawRel);
          continue;
        }
        final f = File(fullPath);
        if (!await f.exists()) {
          skipped.add(rawRel);
          continue;
        }
        // Check size BEFORE reading into memory to avoid OOM on huge files.
        final len = await f.length();
        if (len > maxSingleFileBytes) {
          skipped.add(rawRel);
          continue;
        }
        final bytes = await f.readAsBytes();
        if (bytes.length > maxSingleFileBytes) {
          skipped.add(rawRel);
          continue;
        }
        out[rel] = bytes;
      } catch (e) {
        debugPrint('exportFilesWithReport warning ($rawRel): $e');
        skipped.add(rawRel);
      }
    }
    return ExportedInvoiceFiles(bytes: out, skipped: skipped);
  }

  /// Exports all invoice files referenced by [relativePaths] as raw binary bytes
  /// `{relativePath: Uint8List}` for compact `.zip` backup archives.
  Future<Map<String, Uint8List>> exportFilesAsBytes(
    Iterable<String> relativePaths,
  ) async =>
      (await exportFilesWithReport(relativePaths)).bytes;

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

  Future<void> _atomicSwapDirectory({
    required Directory base,
    required Directory staging,
  }) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final oldDir = Directory(p.join(base.parent.path, 'invoices_old_$ts'));
    bool movedOld = false;
    try {
      if (base.existsSync()) {
        await base.rename(oldDir.path);
        movedOld = true;
      }
      await staging.rename(base.path);
      resetBaseDirCache();
      if (movedOld && oldDir.existsSync()) {
        try {
          await oldDir.delete(recursive: true);
        } catch (e) {
          debugPrint('Cleanup old invoice dir warning: $e');
        }
      }
    } catch (e) {
      // Roll back to previous directory so existing attachments are preserved.
      if (movedOld && oldDir.existsSync() && !base.existsSync()) {
        try {
          await oldDir.rename(base.path);
        } catch (_) {}
      }
      if (staging.existsSync()) {
        try {
          await staging.delete(recursive: true);
        } catch (_) {}
      }
      resetBaseDirCache();
      throw FileSystemException(
        'Failed to commit restored invoice files: $e',
        base.path,
      );
    }
  }

  Future<void> _writeSingleFileAtomic(File dest, Uint8List bytes) async {
    dest.parent.mkdirsSync();
    final tmp = File('${dest.path}.tmp_${DateTime.now().microsecondsSinceEpoch}');
    try {
      await tmp.writeAsBytes(bytes, flush: true);
      if (dest.existsSync()) {
        await dest.delete();
      }
      await tmp.rename(dest.path);
    } catch (e) {
      if (tmp.existsSync()) {
        try {
          await tmp.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Restores raw binary `{relativePath: Uint8List}` invoice files from a `.zip` backup.
  /// When [clearExisting] is true, stages all files into a sibling directory and swaps
  /// atomically so a mid-restore failure never wipes existing local attachments.
  Future<void> restoreFilesFromBytes(
    Map<String, Uint8List> filesMap, {
    bool clearExisting = false,
  }) async {
    final base = await _baseDir();
    final targetRoot = clearExisting
        ? Directory(p.join(
            base.parent.path,
            'invoices_staging_${DateTime.now().millisecondsSinceEpoch}',
          ))
        : base;

    if (clearExisting) {
      if (targetRoot.existsSync()) {
        await targetRoot.delete(recursive: true);
      }
      targetRoot.createSync(recursive: true);
    }

    final failed = <String>[];
    try {
      for (final entry in filesMap.entries) {
        final rel = normalizeRelativePath(entry.key);
        if (!isSafeRelativePath(rel)) {
          debugPrint('restoreFilesFromBytes skipped unsafe path: ${entry.key}');
          continue;
        }
        final bytes = entry.value;
        if (bytes.isEmpty) {
          debugPrint('restoreFilesFromBytes warning: empty file skipped ($rel)');
          continue;
        }
        final destPath = p.normalize(p.join(targetRoot.path, rel));
        if (!p.isWithin(targetRoot.path, destPath)) {
          debugPrint('restoreFilesFromBytes skipped out-of-root path: ${entry.key}');
          continue;
        }
        try {
          final dest = File(destPath);
          if (clearExisting) {
            dest.parent.mkdirsSync();
            await dest.writeAsBytes(bytes, flush: true);
          } else {
            await _writeSingleFileAtomic(dest, bytes);
          }
        } catch (e) {
          debugPrint('restoreFilesFromBytes error ($rel): $e');
          failed.add(rel);
        }
      }

      if (failed.isNotEmpty) {
        throw FileSystemException(
          'Failed to restore ${failed.length} invoice file(s): ${failed.join(', ')}',
          base.path,
        );
      }

      if (clearExisting) {
        await _atomicSwapDirectory(base: base, staging: targetRoot);
      }
    } catch (_) {
      if (clearExisting && targetRoot.existsSync()) {
        try {
          await targetRoot.delete(recursive: true);
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Restores embedded `{relativePath: base64Bytes}` files from a legacy JSON backup.
  /// When [clearExisting] is true, stages all files into a sibling directory and swaps
  /// atomically so a mid-restore failure never wipes existing local attachments.
  Future<void> restoreFilesFromBase64(
    Map<String, dynamic> filesMap, {
    bool clearExisting = false,
  }) async {
    final decoded = <String, Uint8List>{};
    final failed = <String>[];
    for (final entry in filesMap.entries) {
      final rel = normalizeRelativePath(entry.key);
      if (!isSafeRelativePath(rel)) {
        debugPrint('restoreFilesFromBase64 skipped unsafe path: ${entry.key}');
        continue;
      }
      final val = entry.value;
      if (val is! String || val.isEmpty) continue;
      try {
        decoded[rel] = base64Decode(val);
      } catch (e) {
        debugPrint('restoreFilesFromBase64 decode error ($rel): $e');
        failed.add(rel);
      }
    }
    if (failed.isNotEmpty) {
      throw FormatException(
        'Failed to decode ${failed.length} embedded invoice file(s): ${failed.join(', ')}',
      );
    }
    await restoreFilesFromBytes(decoded, clearExisting: clearExisting);
  }
}

extension on Directory {
  void mkdirsSync() {
    if (!existsSync()) createSync(recursive: true);
  }
}
