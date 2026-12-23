// test/backup_zip_and_autobackup_test.dart
import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/auto_backup_service.dart';
import 'package:expensy/services/backup_builder.dart';
import 'package:expensy/services/backup_encryption_service.dart';
import 'package:expensy/services/backup_validator.dart';
import 'package:expensy/services/invoice_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDocs;
  late AppDatabase db;
  late AppProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDocs = await Directory.systemTemp.createTemp('expensy_zip_backup_test_');
    // Stub path_provider via dart-level override or test folder?
    // InvoiceStorageService uses getApplicationDocumentsDirectory; mock MethodChannel.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async {
        if (call.method == 'getApplicationDocumentsDirectory') {
          return tempDocs.path;
        }
        return tempDocs.path;
      },
    );
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
    await provider.load();
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
    if (tempDocs.existsSync()) {
      tempDocs.deleteSync(recursive: true);
    }
  });

  group('ZIP backup archive & invoice files', () {
    test('BackupBuilder.build creates .zip with backup.json and raw invoice files', () async {
      final invId = 'inv-zip-1';
      final jpgRel = '$invId/page_0.jpg';
      final pdfRel = '$invId/doc_1.pdf';
      final jpgBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);
      final pdfBytes = Uint8List.fromList(utf8.encode('%PDF-1.4 fake invoice'));

      final invDir = Directory(p.join(tempDocs.path, 'invoices', invId))
        ..createSync(recursive: true);
      await File(p.join(invDir.path, 'page_0.jpg')).writeAsBytes(jpgBytes);
      await File(p.join(invDir.path, 'doc_1.pdf')).writeAsBytes(pdfBytes);

      await provider.addInvoice(
        Invoice(
          id: invId,
          title: 'Laptop Receipt',
          vendor: 'Tech Store',
          amount: 1500,
          currency: 'EUR',
          purchaseDate: DateTime(2026, 12, 1),
          filePaths: [jpgRel, pdfRel],
          createdAt: DateTime(2026, 12, 1),
        ),
      );

      final artifact = await BackupBuilder.build(
        settingsJson: provider.settings.toJson(),
        namePrefix: 'expensy_backup',
      );

      expect(artifact.fileName.endsWith('.zip'), isTrue);
      expect(artifact.mimeType, 'application/zip');
      expect(BackupBuilder.isZipBytes(artifact.bytes), isTrue);

      final unpacked = BackupBuilder.unpackZipBytes(artifact.bytes);
      final jsonMap = jsonDecode(unpacked.jsonStr) as Map<String, dynamic>;
      expect(jsonMap.containsKey('invoice_files'), isFalse);
      expect(unpacked.invoiceFiles[jpgRel], equals(jpgBytes));
      expect(unpacked.invoiceFiles[pdfRel], equals(pdfBytes));

      // Add an unreferenced stale file on disk and wipe DB row
      final staleFile = File(p.join(tempDocs.path, 'invoices', 'stale_inv', 'old.jpg'));
      staleFile.parent.createSync(recursive: true);
      await staleFile.writeAsBytes([9, 9, 9]);
      await provider.deleteInvoice(invId);
      expect(File(p.join(tempDocs.path, 'invoices', jpgRel)).existsSync(), isFalse);

      // Add a tracked pre-restore invoice to verify Undo Restore recovers both DB row and scan file
      const preId = 'inv-pre-1';
      final preRel = '$preId/pre.jpg';
      final preBytes = Uint8List.fromList([7, 8, 9, 10]);
      final preDir = Directory(p.join(tempDocs.path, 'invoices', preId))
        ..createSync(recursive: true);
      await File(p.join(preDir.path, 'pre.jpg')).writeAsBytes(preBytes);
      await provider.addInvoice(
        Invoice(
          id: preId,
          title: 'Pre-Restore Receipt',
          purchaseDate: DateTime(2026, 11, 20),
          filePaths: [preRel],
          createdAt: DateTime(2026, 11, 20),
        ),
      );

      // Parse & restore from .zip
      final parsed = await provider.parseBackupBytes(artifact.bytes, extension: 'zip');
      final preview = BackupValidator.validate(parsed);
      expect(preview.isValid, isTrue);
      expect(preview.tableCounts['invoice_files'], 2);

      await provider.restoreBackupData(parsed);

      expect(provider.invoices.length, 1);
      expect(provider.invoices.first.id, invId);
      expect(
        await File(p.join(tempDocs.path, 'invoices', jpgRel)).readAsBytes(),
        equals(jpgBytes),
      );
      expect(
        await File(p.join(tempDocs.path, 'invoices', pdfRel)).readAsBytes(),
        equals(pdfBytes),
      );
      // Stale local file and pre-restore file must both be wiped on Full Restore
      expect(staleFile.existsSync(), isFalse);
      expect(File(p.join(tempDocs.path, 'invoices', preRel)).existsSync(), isFalse);

      // Safety snapshot should be a .zip and undoLastRestore() should recover preRestoreInv & scan
      expect(provider.lastPreRestoreSnapshotPath?.endsWith('.zip'), isTrue);
      final undone = await provider.undoLastRestore();
      expect(undone, isTrue);
      expect(provider.invoices.length, 1);
      expect(provider.invoices.first.id, preId);
      expect(
        await File(p.join(tempDocs.path, 'invoices', preRel)).readAsBytes(),
        equals(preBytes),
      );
    });

    test('Encrypted ZIP-in-.enc roundtrip preserves invoice files', () async {
      final invId = 'inv-enc-1';
      final jpgRel = '$invId/page_0.jpg';
      final jpgBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 42, 43, 44]);

      final invDir = Directory(p.join(tempDocs.path, 'invoices', invId))
        ..createSync(recursive: true);
      await File(p.join(invDir.path, 'page_0.jpg')).writeAsBytes(jpgBytes);

      await provider.addInvoice(
        Invoice(
          id: invId,
          title: 'Phone Warranty',
          purchaseDate: DateTime(2026, 12, 5),
          filePaths: [jpgRel],
          createdAt: DateTime(2026, 12, 5),
        ),
      );

      final artifact = await BackupBuilder.build(
        settingsJson: provider.settings.toJson(),
        password: 'StrongPassword!99',
        namePrefix: 'expensy_backup',
      );
      expect(artifact.fileName.endsWith('.enc'), isTrue);
      expect(BackupEncryptionService.isEncrypted(artifact.bytes), isTrue);

      await InvoiceStorageService().clearAllInvoiceFiles();
      await provider.deleteInvoice(invId);

      final parsed = await provider.parseBackupBytes(
        artifact.bytes,
        password: 'StrongPassword!99',
        extension: 'enc',
      );
      await provider.restoreBackupData(parsed);

      expect(provider.invoices.length, 1);
      expect(
        await File(p.join(tempDocs.path, 'invoices', jpgRel)).readAsBytes(),
        equals(jpgBytes),
      );
    });

    test('Backward compatibility: restores legacy plain JSON and JSON-in-.enc', () async {
      final legacyJson = jsonEncode({
        'version': 32,
        'accounts': [
          {
            'id': 'acc-legacy',
            'name': 'Legacy Bank',
            'type': 'bank',
            'balance': 500.0,
            'currency': 'USD',
            'color_value': 0xFF1565C0,
            'created_at': '2026-01-01T00:00:00.000',
          }
        ],
        'invoices': [
          {
            'id': 'inv-legacy',
            'title': 'Legacy Invoice',
            'file_paths': '["inv-legacy/old.jpg"]',
            'purchase_date': '2026-01-01T00:00:00.000',
            'created_at': '2026-01-01T00:00:00.000',
          }
        ],
        'invoice_files': {
          'inv-legacy/old.jpg': base64Encode([1, 2, 3, 4]),
        },
      });

      final parsedJson = await provider.parseBackupBytes(
        utf8.encode(legacyJson),
        extension: 'json',
      );
      await provider.restoreBackupData(parsedJson);
      expect(provider.accountById('acc-legacy')?.balance, 500.0);
      expect(
        await File(p.join(tempDocs.path, 'invoices', 'inv-legacy', 'old.jpg'))
            .readAsBytes(),
        equals([1, 2, 3, 4]),
      );

      final legacyEnc = await BackupEncryptionService.encrypt(
        jsonStr: legacyJson,
        password: 'pw',
      );
      final parsedEnc = await provider.parseBackupBytes(
        legacyEnc,
        password: 'pw',
        extension: 'enc',
      );
      expect(parsedEnc['accounts'], isNotEmpty);
    });
  });

  group('AutoBackupService lock & clock-skew hardening', () {
    test('isLockActive rejects future timestamps and stale same-process locks', () {
      final nowMs = DateTime(2026, 12, 22, 15, 0).millisecondsSinceEpoch;
      // Future timestamp from backward clock jump must NOT lock
      expect(
        AutoBackupService.isLockActive(
          runningSinceMs: nowMs + 86400000,
          storedPid: 9999,
          currentPid: 1234,
          nowMs: nowMs,
          hasInFlightRun: false,
        ),
        isFalse,
      );
      // Same process with no active Future is stale
      expect(
        AutoBackupService.isLockActive(
          runningSinceMs: nowMs - 5000,
          storedPid: 1234,
          currentPid: 1234,
          nowMs: nowMs,
          hasInFlightRun: false,
        ),
        isFalse,
      );
      // Other process within 2 minutes is active
      expect(
        AutoBackupService.isLockActive(
          runningSinceMs: nowMs - 30000,
          storedPid: 9999,
          currentPid: 1234,
          nowMs: nowMs,
          hasInFlightRun: false,
        ),
        isTrue,
      );
      // Other process past 2 minutes is stale
      expect(
        AutoBackupService.isLockActive(
          runningSinceMs: nowMs - AutoBackupService.staleLockMs - 1,
          storedPid: 9999,
          currentPid: 1234,
          nowMs: nowMs,
          hasInFlightRun: false,
        ),
        isFalse,
      );
    });

    test('alreadySucceededForCycle does not let afternoon manual backup skip next 2 AM', () {
      final afternoonManual =
          DateTime(2026, 12, 22, 15, 0).millisecondsSinceEpoch;
      final nextNight205am = DateTime(2026, 12, 23, 2, 5);
      expect(
        AutoBackupService.alreadySucceededForCycle(
          lastSuccessMs: afternoonManual,
          now: nextNight205am,
        ),
        isFalse,
      );
      // Future lastSuccessMs must NOT skip
      expect(
        AutoBackupService.alreadySucceededForCycle(
          lastSuccessMs: nextNight205am.add(const Duration(days: 5)).millisecondsSinceEpoch,
          now: nextNight205am,
        ),
        isFalse,
      );
      // Same-cycle success at 2:01 AM DOES skip at 10:00 AM
      expect(
        AutoBackupService.alreadySucceededForCycle(
          lastSuccessMs: DateTime(2026, 12, 23, 2, 1).millisecondsSinceEpoch,
          now: DateTime(2026, 12, 23, 10, 0),
        ),
        isTrue,
      );
    });

    test('needsReschedule catches schedules drifted >25h in the future', () {
      final now = DateTime(2026, 12, 22, 15, 0);
      final tz = now.timeZoneOffset.inMinutes;
      expect(
        AutoBackupService.needsReschedule(
          storedNextMs: now.add(const Duration(days: 8)).millisecondsSinceEpoch,
          storedTzOffsetMin: tz,
          now: now,
        ),
        isTrue,
      );
      expect(
        AutoBackupService.needsReschedule(
          storedNextMs: DateTime(2026, 12, 23, 2, 0).millisecondsSinceEpoch,
          storedTzOffsetMin: tz,
          now: now,
        ),
        isFalse,
      );
    });
  });

  group('BackupValidator orphan counting', () {
    test('does not falsely report recurring history orphans when only splits are orphaned', () {
      final preview = BackupValidator.validate({
        'version': 32,
        'transactions': [
          {'id': 'tx1'},
        ],
        'transaction_splits': [
          {'id': 's1', 'transaction_id': 'missing-tx'},
        ],
        'recurring_payments': [
          {'id': 'r1'},
        ],
        'recurring_history': [
          {'id': 'h1', 'recurring_id': 'r1'},
        ],
      });
      expect(preview.orphanCount, 1);
      expect(
        preview.warnings.any((w) => w.contains('recurring history')),
        isFalse,
      );
      expect(
        preview.warnings.any((w) => w.contains('transaction splits')),
        isTrue,
      );
    });
  });
}
