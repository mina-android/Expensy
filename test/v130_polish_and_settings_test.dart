// test/v130_polish_and_settings_test.dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/invoices_screen.dart';
import 'package:expensy/services/backup_validator.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/fintech_components.dart';
import 'package:expensy/widgets/shared_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.load();
    setNumberFormatConfig('standard');
    setDateFormatConfig('system');
  });

  tearDown(() async {
    setNumberFormatConfig('standard');
    setDateFormatConfig('system');
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('exactCategoryChartColors preserves configured color even for close hues', () {
    const c1 = 0xFF1565C0;
    const c2 = 0xFF1566C1;
    final colors = exactCategoryChartColors([c1, c2, null]);
    expect(colors[0], const Color(c1));
    expect(colors[1], const Color(c2));
    expect(colors[2], kChartFallbackPalette[0]);
  });

  test('AppSettings round-trips all v1.3.0 settings with safe defaults', () {
    final legacy = AppSettings.fromJson({'currency': 'USD'});
    expect(legacy.monthStartDay, 1);
    expect(legacy.numberFormat, 'standard');
    expect(legacy.dateFormat, 'system');
    expect(legacy.budgetAlertThreshold, 100);
    expect(legacy.defaultStartTab, 0);
    expect(legacy.rateSyncPolicy, 'daily');
    expect(legacy.smartCategorySuggestions, isTrue);
    expect(legacy.compactLists, isFalse);
    expect(legacy.recurringSortBy, 'due_asc');
    expect(legacy.reminderLeadDays, 2);

    final custom = AppSettings(
      monthStartDay: 25,
      numberFormat: 'compact',
      dateFormat: 'dd/MM/yyyy',
      budgetAlertThreshold: 80,
      defaultStartTab: 2,
      rateSyncPolicy: 'wifi_only',
      smartCategorySuggestions: false,
      compactLists: true,
      recurringSortBy: 'amount_desc',
      recurringRemindersEnabled: false,
      invoiceRemindersEnabled: false,
      reminderLeadDays: 7,
    );
    final decoded = AppSettings.fromJson(custom.toJson());
    expect(decoded.monthStartDay, 25);
    expect(decoded.numberFormat, 'compact');
    expect(decoded.dateFormat, 'dd/MM/yyyy');
    expect(decoded.budgetAlertThreshold, 80);
    expect(decoded.defaultStartTab, 2);
    expect(decoded.rateSyncPolicy, 'wifi_only');
    expect(decoded.smartCategorySuggestions, isFalse);
    expect(decoded.compactLists, isTrue);
    expect(decoded.recurringSortBy, 'amount_desc');
    expect(decoded.recurringRemindersEnabled, isFalse);
    expect(decoded.invoiceRemindersEnabled, isFalse);
    expect(decoded.reminderLeadDays, 7);
  });

  test('billingMonthRange aligns cycle around custom payday monthStartDay (1..30)', () {
    app.settings.monthStartDay = 25;
    final (s1, e1) = app.billingMonthRange(DateTime(2026, 12, 26));
    expect(s1, DateTime(2026, 12, 25));
    expect(e1, DateTime(2027, 1, 25));

    final (s2, e2) = app.billingMonthRange(DateTime(2026, 12, 10));
    expect(s2, DateTime(2026, 11, 25));
    expect(e2, DateTime(2026, 12, 25));

    // Days 29 and 30 clamp safely to February's last day without drifting March.
    app.settings.monthStartDay = 30;
    final (febS, febE) = app.billingMonthRange(DateTime(2026, 2, 28));
    expect(febS, DateTime(2026, 2, 28));
    expect(febE, DateTime(2026, 3, 30));

    app.settings.monthStartDay = 35;
    final (clampedS, clampedE) = app.billingMonthRange(DateTime(2026, 4, 30));
    expect(clampedS, DateTime(2026, 4, 30));
    expect(clampedE, DateTime(2026, 5, 30));
  });

  test('formatAmount and formatAppDate respect user formatting preferences', () {
    setNumberFormatConfig('whole');
    expect(formatAmount(1250.75, 'USD'), contains('1,251'));

    setNumberFormatConfig('compact');
    expect(formatAmount(1500, 'USD').toUpperCase(), contains('K'));

    setDateFormatConfig('dd/MM/yyyy');
    expect(formatAppDate(DateTime(2026, 12, 5)), '05/12/2026');

    setDateFormatConfig('yyyy-MM-dd');
    expect(formatAppDate(DateTime(2026, 12, 5)), '2026-12-05');
  });

  test('skipNextRecurring undo reverts skipped entry, nextDate, and paidPayments', () async {
    final acc = Account(
      id: 'acc_rec',
      name: 'Bank',
      type: 'bank',
      balance: 1000,
      currency: 'EGP',
      colorValue: 0xFF1565C0,
    );
    await app.addAccount(acc);
    final rec = RecurringPayment(
      id: 'rec_skip_1',
      name: 'Gym',
      accountId: acc.id,
      categoryId: 'def_health',
      amount: 300,
      freqVal: 1,
      freqUnit: 'months',
      startDate: DateTime(2026, 12, 1),
      nextDate: DateTime(2026, 12, 1),
    );
    await app.addRecurring(rec);

    final skipRes = await app.skipNextRecurring(rec);
    expect(skipRes.undo, isNotNull);
    final afterSkip = app.recurring.firstWhere((r) => r.id == rec.id);
    expect(afterSkip.paidPayments, 1);
    expect(afterSkip.nextDate, DateTime(2027, 1, 1));
    expect((await app.getHistoryFor(rec.id)).length, 1);

    await skipRes.undo!();
    final afterUndo = app.recurring.firstWhere((r) => r.id == rec.id);
    expect(afterUndo.paidPayments, 0);
    expect(afterUndo.nextDate, DateTime(2026, 12, 1));
    expect(await app.getHistoryFor(rec.id), isEmpty);
  });

  test('BackupValidator detects orphan lended_payments and reports invoice_files', () {
    final preview = BackupValidator.validate({
      'version': AppDatabase.currentSchemaVersion,
      'lended_money': [
        {'id': 'l1'},
      ],
      'lended_payments': [
        {'id': 'p1', 'lended_id': 'missing_lended'},
      ],
      'invoice_files': {'inv1/p0.jpg': 'AAAA'},
    });
    expect(preview.isValid, isTrue);
    expect(preview.orphanCount, 1);
    expect(preview.tableCounts['invoice_files'], 1);
    expect(preview.warnings.any((w) => w.contains('partial repayment')), isTrue);
  });

  test('importGenericCsv imports rows and suggestCategoryForDescription learns from history', () async {
    final acc = Account(
      id: 'acc_csv',
      name: 'Main Bank',
      type: 'bank',
      balance: 2000,
      currency: 'EGP',
      colorValue: 0xFF1565C0,
    );
    final cat = AppCategory(
      id: 'cat_groceries',
      name: 'Groceries',
      type: 'expense',
      colorValue: 0xFF2E7D32,
    );
    await app.addAccount(acc);
    await app.addCategory(cat);

    final result = await app.importGenericCsv(
      rows: const [
        ['2026-12-01', 'expense', '150.00', 'EGP', 'Carrefour Market', 'Groceries', 'Main Bank', 'Weekly'],
      ],
      dateCol: 0,
      typeCol: 1,
      amountCol: 2,
      currencyCol: 3,
      descCol: 4,
      categoryCol: 5,
      accountCol: 6,
      noteCol: 7,
    );
    expect(result.imported, 1);
    expect(result.skipped, 0);
    expect(result.duplicates, 0);
    expect(app.accountById(acc.id)!.balance, closeTo(1850, 0.01));
    expect(app.suggestCategoryForDescription('Carrefour', 'expense'), 'cat_groceries');
    // Bidirectional & token overlap matching ("Carrefour Express" matches past "Carrefour Market")
    expect(app.suggestCategoryForDescription('Carrefour Express', 'expense'), 'cat_groceries');
    expect(app.suggestCategoryForDescription('weekly', 'expense'), 'cat_groceries');
  });

  test('factoryResetAllData wipes records cleanly while preserving onboarded state', () async {
    await app.addAccount(Account(
      id: 'acc_reset',
      name: 'Temp',
      type: 'cash',
      balance: 500,
      currency: 'EGP',
      colorValue: 0xFF1565C0,
    ));
    expect(app.accounts, isNotEmpty);

    await app.factoryResetAllData();
    expect(app.accounts, isEmpty);
    expect(app.transactions, isEmpty);
    expect(app.settings.onboarded, isTrue);
    expect(app.lastPreRestoreSnapshotPath, isNotNull);
  });

  testWidgets('InvoicesScreen removes search bar, uses FintechSegmentedControl and labeled ExpandableFab', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: InvoicesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(FintechSegmentedControl<String>), findsOneWidget);
    final fab = tester.widget<ExpandableFab>(find.byType(ExpandableFab));
    expect(fab.showLabel, isTrue);
    expect(fab.label, isNotEmpty);
    expect(fab.color, invoiceAccentColor(Brightness.light));
  });
}
