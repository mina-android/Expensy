import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/services/backup_builder.dart';
import 'package:expensy/services/backup_validator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('two concurrent AppDatabase instances on same file do not throw SQLITE_BUSY', () async {
    final tmpDir = await Directory.systemTemp.createTemp('expensy_concurrent_db_');
    addTearDown(() async {
      try {
        await tmpDir.delete(recursive: true);
      } catch (_) {}
    });
    final dbFile = File(p.join(tmpDir.path, 'expensy.db'));

    final prevWarn = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = prevWarn);

    final db1 = AppDatabase(
      NativeDatabase.createInBackground(
        dbFile,
        setup: configureSqliteForTesting,
      ),
    );
    final db2 = AppDatabase(
      NativeDatabase.createInBackground(
        dbFile,
        setup: configureSqliteForTesting,
      ),
    );
    addTearDown(() async {
      await db1.close();
      await db2.close();
    });

    // Simulate main UI isolate + WorkManager background isolate opening
    // the exact same fresh DB file simultaneously.
    final results = await Future.wait([
      db1.getAccounts(),
      db2.getAccounts(),
      db1.getCategories(),
      db2.getCategories(),
    ]);

    expect(results[0], isEmpty);
    expect(results[1], isEmpty);
    expect(results[2], isNotEmpty);
    expect(results[3], isNotEmpty);

    // Confirm WAL mode and busy_timeout took effect.
    final mode = await db1.customSelect('PRAGMA journal_mode;').getSingle();
    final timeout = await db1.customSelect('PRAGMA busy_timeout;').getSingle();
    expect(mode.data.values.first.toString().toLowerCase(), 'wal');
    expect((timeout.data.values.first as num).toInt(), greaterThanOrEqualTo(10000));
  });

  test('synthesized v34 golden backup zip validates, imports all 20 tables, and preserves row counts', () async {
    final goldenFile = File('test/fixtures/expensy_v34_full_golden.json');
    expect(goldenFile.existsSync(), isTrue);
    final rawJson = await goldenFile.readAsString();
    final goldenMap = jsonDecode(rawJson) as Map<String, dynamic>;

    final zipBytes = BackupBuilder.buildZipFromData(
      goldenMap,
      invoiceFiles: {
        'inv-1/receipt.jpg': Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]),
      },
    );

    final unpacked = BackupBuilder.unpackZipBytes(zipBytes);
    final data = jsonDecode(unpacked.jsonStr) as Map<String, dynamic>;
    data['_invoice_files_bytes'] = unpacked.invoiceFiles;

    final preview = BackupValidator.validate(data);
    expect(preview.isValid, isTrue, reason: preview.errorMessage);
    expect(preview.schemaVersion, 34);
    expect(preview.orphanCount, 0, reason: preview.warnings.join('; '));
    expect(preview.warnings, isEmpty, reason: preview.warnings.join('; '));
    expect(preview.tableCounts['invoice_files'], 1);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    await db.importAll(data);

    expect((await db.getAccounts()).length, 6);
    expect((await db.getCategories()).length, 8);
    expect((await db.getTransactions()).length, 7);
    expect((await db.getRecurring()).length, 2);
    expect(await db.getRecurringHistoryCount(), 2);
    expect((await db.getWishlist()).length, 1);
    expect((await db.getSavingsGoals()).length, 1);
    expect((await db.getAllSavingsContributions()).length, 1);
    expect((await db.getLoans()).length, 1);
    expect((await db.getAllLoanPayments()).length, 1);
    expect((await db.getLendedPeople()).length, 1);
    expect((await db.getLended()).length, 1);
    expect((await db.getAllLendedPayments()).length, 1);
    expect((await db.getAssets()).length, 1);
    expect((await db.getBudgets()).length, 2);
    expect((await db.getPresets()).length, 2);
    expect((await db.getAllSplits()).length, 2);
    expect((await db.getCertificates()).length, 1);
    expect((await db.getNetWorthSnapshots()).length, 2);
    expect((await db.getInvoices()).length, 1);
  });
}
