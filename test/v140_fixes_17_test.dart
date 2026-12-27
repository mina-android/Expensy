// test/v140_fixes_17_test.dart
// note: Targeted regression suite covering the Expensy v1.4.0+25 (Schema v34)
// 17-item fixes: AppLock counter semantics, RecurringHistoryEntry.transactionId
// & undoPaidRecurring (regular, transfer, final installment), Unicode smart
// category suggestions, monthStartDay 29/30 leap/non-leap continuity,
// AppCategory.excludeFromTotals scoping, InvoiceOcrParser edge cases,
// FintechSearchBar alignment & clear button, and currency decimals / count.

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/export_screen.dart';
import 'package:expensy/screens/insights_screen.dart';
import 'package:expensy/services/app_lock_service.dart';
import 'package:expensy/services/invoice_ocr_parser.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/fintech_components.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Item #1 — AppLockService failed-attempt counter vs lockout', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('increments failed attempts 1..4 and activates lockout at 5', () async {
      final svc = AppLockService();
      await svc.resetFailedAttempts();
      expect(await svc.getFailedAttempts(), 0);
      expect(await svc.getLockoutRemainingSeconds(), 0);

      for (var i = 1; i <= 4; i++) {
        final lockSecs = await svc.recordFailedAttempt();
        expect(lockSecs, 0, reason: 'attempt $i should not lock yet');
        expect(await svc.getFailedAttempts(), i);
        expect(await svc.getLockoutRemainingSeconds(), 0);
      }

      final fifthLockSecs = await svc.recordFailedAttempt();
      expect(fifthLockSecs, AppLockService.lockoutDurationSeconds);
      expect(await svc.getLockoutRemainingSeconds(), greaterThan(0));
      expect(
        await svc.getLockoutRemainingSeconds(),
        lessThanOrEqualTo(AppLockService.lockoutDurationSeconds),
      );
    });
  });

  group('Items #3, #4, #8, #12 — AppProvider & DB regressions', () {
    late AppDatabase db;
    late AppProvider app;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db);
      app = AppProvider();
      await app.load();
    });

    tearDown(() async {
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });

    test('Item #3: RecurringHistoryEntry.transactionId round-trips and copyWith clears it', () {
      final entry = RecurringHistoryEntry(
        id: 'h1',
        recurringId: 'r1',
        date: DateTime(2026, 6, 1),
        amount: 120.5,
        currency: 'EGP',
        action: 'paid',
        transactionId: 'tx-99',
      );
      final map = entry.toMap();
      expect(map['transaction_id'], 'tx-99');

      final restored = RecurringHistoryEntry.fromMap(map);
      expect(restored.transactionId, 'tx-99');
      expect(restored.copyWith(clearTransactionId: true).transactionId, isNull);
    });

    test('Item #3: undoPaidRecurring reverts regular tx, transfer legs, and final installment', () async {
      final bank = Account(
        id: 'bank-u',
        name: 'Bank',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      final savings = Account(
        id: 'sav-u',
        name: 'Savings',
        type: 'bank',
        balance: 500,
        currency: 'EGP',
        colorValue: 0xFF2E7D32,
      );
      await app.addAccount(bank);
      await app.addAccount(savings);

      // 1) Regular expense recurring payment via undoPaidRecurring
      final regular = RecurringPayment(
        id: 'rec-reg',
        name: 'Cloud Storage',
        accountId: bank.id,
        categoryId: 'def_bills',
        amount: 100,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 4, 1),
        nextDate: DateTime(2026, 4, 1),
      );
      await app.addRecurring(regular);
      final regRes = await app.markRecurringPaid(regular);
      expect(regRes.undo, isNotNull);
      expect(app.accountById(bank.id)!.balance, closeTo(900, 0.01));
      final regUpdated = app.recurring.firstWhere((r) => r.id == regular.id);
      expect(regUpdated.paidPayments, 1);
      final regHistory = await app.getHistoryFor(regular.id);
      expect(regHistory, hasLength(1));
      expect(regHistory.first.transactionId, isNotNull);

      final undoneReg = await app.undoPaidRecurring(regUpdated, regHistory.first);
      expect(undoneReg, isTrue);
      expect(app.accountById(bank.id)!.balance, closeTo(1000, 0.01));
      final regRestored = app.recurring.firstWhere((r) => r.id == regular.id);
      expect(regRestored.paidPayments, 0);
      expect(regRestored.nextDate, DateTime(2026, 4, 1));
      expect(await app.getHistoryFor(regular.id), isEmpty);

      // 2) Final installment completion (auto-removed; restored via MarkPaidResult.undo)
      final installment = RecurringPayment(
        id: 'rec-inst',
        name: 'Phone Plan',
        accountId: bank.id,
        categoryId: 'def_bills',
        amount: 200,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 5, 1),
        nextDate: DateTime(2026, 5, 1),
        endDate: DateTime(2026, 5, 1),
        recurringType: 'installment',
        paidPayments: 0,
      );
      await app.addRecurring(installment);
      final payRes = await app.markRecurringPaid(installment);
      expect(payRes.celebration, isNotNull);
      expect(payRes.undo, isNotNull);
      expect(app.accountById(bank.id)!.balance, closeTo(800, 0.01));
      expect(app.recurring.where((r) => r.id == installment.id), isEmpty);

      await payRes.undo!();
      expect(app.accountById(bank.id)!.balance, closeTo(1000, 0.01));
      final restoredInst = app.recurring.firstWhere((r) => r.id == installment.id);
      expect(restoredInst.paidPayments, 0);
      expect(restoredInst.isEnded, isFalse);
      expect(restoredInst.nextDate, DateTime(2026, 5, 1));
      expect(await app.getHistoryFor(installment.id), isEmpty);

      // 3) Transfer recurring payment (deletes both linked legs)
      final transferRec = RecurringPayment(
        id: 'rec-tr',
        name: 'Auto Save',
        accountId: bank.id,
        toAccountId: savings.id,
        categoryId: 'sys_transfer',
        amount: 150,
        paymentType: 'transfer',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 6, 1),
        nextDate: DateTime(2026, 6, 1),
      );
      await app.addRecurring(transferRec);
      await app.markRecurringPaid(transferRec);
      expect(app.accountById(bank.id)!.balance, closeTo(850, 0.01));
      expect(app.accountById(savings.id)!.balance, closeTo(650, 0.01));
      expect(
        app.transactions.where((t) => t.transferGroupId != null).length,
        2,
      );

      final trHistory = await app.getHistoryFor(transferRec.id);
      expect(trHistory, hasLength(1));
      final trUpdated = app.recurring.firstWhere((r) => r.id == transferRec.id);
      final undoneTr = await app.undoPaidRecurring(trUpdated, trHistory.first);
      expect(undoneTr, isTrue);
      expect(app.accountById(bank.id)!.balance, closeTo(1000, 0.01));
      expect(app.accountById(savings.id)!.balance, closeTo(500, 0.01));
      expect(app.transactions.where((t) => t.transferGroupId != null), isEmpty);
    });

    test('Item #4: suggestCategoryForDescription handles Unicode tokens, category fallback & type matching', () async {
      final acc = Account(
        id: 'acc-s',
        name: 'Cash',
        type: 'cash',
        balance: 500,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      final catCafe = AppCategory(
        id: 'cat-cafe',
        name: 'Café',
        type: 'expense',
        colorValue: 0xFF6D4C41,
      );
      final catArabic = AppCategory(
        id: 'cat-ar',
        name: 'بقالة',
        type: 'expense',
        colorValue: 0xFF2E7D32,
      );
      final catCyrillic = AppCategory(
        id: 'cat-ru',
        name: 'Транспорт',
        type: 'expense',
        colorValue: 0xFF1565C0,
      );
      final catIncome = AppCategory(
        id: 'cat-inc',
        name: 'Dividends',
        type: 'income',
        colorValue: 0xFF00897B,
      );
      await app.addAccount(acc);
      await app.addCategory(catCafe);
      await app.addCategory(catArabic);
      await app.addCategory(catCyrillic);
      await app.addCategory(catIncome);

      await app.addTransaction(AppTransaction(
        id: 'tx-ar',
        type: 'expense',
        amount: 40,
        description: 'سوبر ماركت',
        accountId: acc.id,
        categoryId: catArabic.id,
        date: DateTime(2026, 6, 1),
        currency: 'EGP',
      ));
      await app.addTransaction(AppTransaction(
        id: 'tx-ru',
        type: 'expense',
        amount: 25,
        description: 'Метро билет',
        accountId: acc.id,
        categoryId: catCyrillic.id,
        date: DateTime(2026, 6, 2),
        currency: 'EGP',
      ));

      // Unicode history matching
      expect(app.suggestCategoryForDescription('سوبر', 'expense'), catArabic.id);
      expect(app.suggestCategoryForDescription('Метро', 'expense'), catCyrillic.id);
      // Category-name fallback with accented Unicode
      expect(app.suggestCategoryForDescription('Morning Café', 'expense'), catCafe.id);
      // Strict type isolation: income category must not match expense query
      expect(app.suggestCategoryForDescription('Dividends', 'expense'), isNot(catIncome.id));
      expect(app.suggestCategoryForDescription('Dividends', 'income'), catIncome.id);
    });

    test('Item #8: monthStartDay 29 & 30 stay contiguous across Jan->Feb->Mar (2026 non-leap & 2028 leap)', () {
      final monthlyBudget = Budget(
        id: 'b-cycle',
        categoryId: 'def_food',
        amount: 1000,
        period: 'monthly',
        createdAt: DateTime(2025, 1, 1),
      );

      for (final day in [29, 30]) {
        app.settings.monthStartDay = day;
        for (final year in [2026, 2028]) {
          final isLeap = year == 2028;
          final expectedFebDay = (day == 29 && isLeap) ? 29 : (isLeap ? 29 : 28);

          final (janS, janE) = app.billingMonthRange(DateTime(year, 1, 31));
          final (febS, febE) = app.billingMonthRange(DateTime(year, 2, expectedFebDay));
          final (marS, marE) = app.billingMonthRange(DateTime(year, 3, day));

          expect(janS, DateTime(year, 1, day), reason: 'day=$day year=$year janS');
          expect(janE, DateTime(year, 2, expectedFebDay), reason: 'day=$day year=$year janE');
          expect(febS, janE, reason: 'contiguous Jan->Feb day=$day year=$year');
          expect(febE, DateTime(year, 3, day), reason: 'day=$day year=$year febE');
          expect(marS, febE, reason: 'contiguous Feb->Mar day=$day year=$year');
          expect(marE, DateTime(year, 4, day), reason: 'day=$day year=$year marE');

          // getPreviousPeriodStart must match the previous cycle boundary exactly.
          expect(
            app.getPreviousPeriodStart(monthlyBudget, DateTime(year, 3, day)),
            febS,
            reason: 'prev of Mar matches Feb start (day=$day year=$year)',
          );
          expect(
            app.getPreviousPeriodStart(monthlyBudget, DateTime(year, 2, expectedFebDay)),
            janS,
            reason: 'prev of Feb matches Jan start (day=$day year=$year)',
          );
        }
      }
    });

    test('Item #12: excludeFromTotals inherits to subcategories, hides from budgets & daily spend, retains in monthly/Wrapped/account totals', () async {
      final acc = Account(
        id: 'acc-excl',
        name: 'Main',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      final parentIgnored = AppCategory(
        id: 'cat-ignored',
        name: 'Ignored Parent',
        type: 'expense',
        colorValue: 0xFF757575,
        excludeFromTotals: true,
      );
      final childInherited = AppCategory(
        id: 'cat-ignored-child',
        name: 'Ignored Child',
        type: 'expense',
        colorValue: 0xFF9E9E9E,
        parentId: parentIgnored.id,
        excludeFromTotals: false,
      );
      final normalCat = AppCategory(
        id: 'cat-normal',
        name: 'Food',
        type: 'expense',
        colorValue: 0xFF2E7D32,
      );

      // Serialization round-trip
      expect(parentIgnored.toMap()['exclude_from_totals'], 1);
      expect(AppCategory.fromMap(parentIgnored.toMap()).excludeFromTotals, isTrue);
      expect(normalCat.toMap()['exclude_from_totals'], 0);
      expect(AppCategory.fromMap(normalCat.toMap()).excludeFromTotals, isFalse);

      await app.addAccount(acc);
      await app.addCategory(parentIgnored);
      await app.addCategory(childInherited);
      await app.addCategory(normalCat);

      // Verify subcategory inheritance in excludedCategoryIds
      expect(app.excludedCategoryIds, contains(parentIgnored.id));
      expect(app.excludedCategoryIds, contains(childInherited.id));
      expect(app.excludedCategoryIds, isNot(contains(normalCat.id)));

      final budgetIgnored = Budget(
        id: 'b-ign',
        categoryId: parentIgnored.id,
        amount: 500,
        period: 'monthly',
        createdAt: DateTime(2026, 6, 1),
      );
      final budgetNormal = Budget(
        id: 'b-norm',
        categoryId: normalCat.id,
        amount: 500,
        period: 'monthly',
        createdAt: DateTime(2026, 6, 1),
      );
      await app.addBudget(budgetIgnored);
      await app.addBudget(budgetNormal);

      // Day 5: ONLY ignored child expense (200)
      await app.addTransaction(AppTransaction(
        id: 'tx-ign',
        type: 'expense',
        amount: 200,
        description: 'Pass-through',
        accountId: acc.id,
        categoryId: childInherited.id,
        date: DateTime(2026, 6, 5),
        currency: 'EGP',
      ));
      // Day 6: normal expense (100)
      await app.addTransaction(AppTransaction(
        id: 'tx-norm',
        type: 'expense',
        amount: 100,
        description: 'Lunch',
        accountId: acc.id,
        categoryId: normalCat.id,
        date: DateTime(2026, 6, 6),
        currency: 'EGP',
      ));

      final start = DateTime(2026, 6, 1);
      final end = DateTime(2026, 7, 1);

      // Excluded from budgets
      expect(app.budgetSpentInPeriod(budgetIgnored, start, end), 0.0);
      expect(app.budgetSpentInPeriod(budgetNormal, start, end), closeTo(100, 0.01));

      // Excluded from calendar dayExpenses & zeroSpendDays
      final cal = app.calendarMonthData(DateTime(2026, 6, 1));
      expect(cal.dayExpenses[5], isNull);
      expect(cal.dayExpenses[6], closeTo(100, 0.01));
      // In first 6 days of June 2026, only day 6 has counted spend -> 5 zero-spend days
      expect(cal.zeroSpendDays(DateTime(2026, 6, 6)), 5);

      // RETAINED in calendar monthly totalExpense, Wrapped, accountStats, and account balance!
      expect(cal.totalExpense, closeTo(300, 0.01));
      final wrapped = app.getWrappedData(DateTime(2026, 6, 1));
      expect(wrapped.totalOutflow, closeTo(300, 0.01));
      expect(app.accountStats(acc.id).expense, closeTo(300, 0.01));
      expect(app.accountById(acc.id)!.balance, closeTo(700, 0.01));
    });
  });

  group('Item #13 — InvoiceOcrParser edge cases', () {
    test('detects PEN without matching S/N: or S/A false positives', () {
      final solReceipt = InvoiceOcrParser.parse('Bodega Lima\nTOTAL S/ 48.50\n12/05/2026');
      expect(solReceipt.currency, 'PEN');
      expect(solReceipt.amount, closeTo(48.50, 0.001));

      final serialNoise = InvoiceOcrParser.parse('Device Shop\nS/N: 123456\nModel S/A 99\nTOTAL 100.00');
      expect(serialNoise.currency, isNot('PEN'));
    });

    test('detects R\$, C\$, A\$, E£, and £E currency symbols', () {
      expect(InvoiceOcrParser.parse('Loja\nTOTAL R\$ 129,90').currency, 'BRL');
      expect(InvoiceOcrParser.parse('Store\nTOTAL C\$ 50.00').currency, 'CAD');
      expect(InvoiceOcrParser.parse('Shop\nTOTAL A\$ 75.00').currency, 'AUD');
      expect(InvoiceOcrParser.parse('Cafe\nTOTAL E£ 250.00').currency, 'EGP');
      expect(InvoiceOcrParser.parse('Cafe\nTOTAL £E 180.00').currency, 'EGP');
    });

    test('prefers Grand Total over Subtotal and skips Cash/Change', () {
      const receipt = '''
Supermart
Subtotal: 100.00
Tax: 14.00
Grand Total: 114.00
Cash: 200.00
Change: 86.00
''';
      final parsed = InvoiceOcrParser.parse(receipt);
      expect(parsed.amount, closeTo(114.0, 0.001));
    });

    test('handles Arabic-Indic and Persian digits', () {
      final ar = InvoiceOcrParser.parse('سوبر ماركت\nالإجمالي: ٢٥٠٫٧٥ ج.م\n٢٠٢٦/٠٥/١٤');
      expect(ar.amount, closeTo(250.75, 0.001));
      expect(ar.purchaseDate, DateTime(2026, 5, 14));

      final fa = InvoiceOcrParser.parse('فروشگاه\nTotal: ۱۲۳.۵۰\n2026-04-09');
      expect(fa.amount, closeTo(123.50, 0.001));
      expect(fa.purchaseDate, DateTime(2026, 4, 9));
    });

    test('handles European comma, space thousands, and 3-decimal amounts', () {
      expect(InvoiceOcrParser.parse('Boutique\nTOTAL 1.234,56 EUR').amount, closeTo(1234.56, 0.001));
      expect(InvoiceOcrParser.parse('Magasin\nTOTAL 1 250,00 EUR').amount, closeTo(1250.00, 0.001));
      final kwd = InvoiceOcrParser.parse('Kuwait Mart\nTOTAL KWD 12.345');
      expect(kwd.currency, 'KWD');
      expect(kwd.amount, closeTo(12.345, 0.0005));
    });

    test('parses 2-digit, named EN/AR, and CJK dates plus preferMonthFirst', () {
      expect(InvoiceOcrParser.parse('Shop\nDate: 15/06/26\nTotal 10.00').purchaseDate, DateTime(2026, 6, 15));
      expect(InvoiceOcrParser.parse('Shop\n14 May 2026\nTotal 10.00').purchaseDate, DateTime(2026, 5, 14));
      expect(InvoiceOcrParser.parse('متجر\n١٥ يونيو ٢٠٢٦\nTotal 10.00').purchaseDate, DateTime(2026, 6, 15));
      expect(InvoiceOcrParser.parse('お店\n2026年07月08日\nTotal 100').purchaseDate, DateTime(2026, 7, 8));

      final dayFirst = InvoiceOcrParser.parse('Shop\n03/08/2026\nTotal 10.00', preferMonthFirst: false);
      final monthFirst = InvoiceOcrParser.parse('Shop\n03/08/2026\nTotal 10.00', preferMonthFirst: true);
      expect(dayFirst.purchaseDate, DateTime(2026, 8, 3));
      expect(monthFirst.purchaseDate, DateTime(2026, 3, 8));
    });
  });

  group('Items #14, #15, #16 — FintechSearchBar & Currency metadata', () {
    testWidgets('FintechSearchBar uses TextAlignVertical.center and toggles clear button', (tester) async {
      final ctrl = TextEditingController();
      var clearCount = 0;
      addTearDown(ctrl.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FintechSearchBar(
              controller: ctrl,
              hintText: 'Search...',
              onClear: () => clearCount++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(find.byType(TextField));
      expect(tf.textAlignVertical, TextAlignVertical.center);
      expect(find.byKey(const ValueKey('clear')), findsNothing);

      await tester.enterText(find.byType(TextField), 'coffee');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('clear')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('clear')));
      await tester.pumpAndSettle();
      expect(ctrl.text, isEmpty);
      expect(clearCount, 1);
      expect(find.byKey(const ValueKey('clear')), findsNothing);
    });

    test('currencyDecimals returns 0, 2, or 3 correctly and kCurrencies has 152 entries', () {
      expect(kCurrencies.length, 152);
      expect(currencyDecimals('JPY'), 0);
      expect(currencyDecimals('KRW'), 0);
      expect(currencyDecimals('CLP'), 0);
      expect(currencyDecimals('USD'), 2);
      expect(currencyDecimals('EGP'), 2);
      expect(currencyDecimals('EUR'), 2);
      expect(currencyDecimals('KWD'), 3);
      expect(currencyDecimals('BHD'), 3);
      expect(currencyDecimals('OMR'), 3);
      expect(currencyDecimals('TND'), 3);
    });
  });

  group('Wave 3 — Budget pacing, Forecast exclusion, Form primitives & Export button unification', () {
    late AppDatabase db;
    late AppProvider app;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db);
      app = AppProvider();
      await app.load();
    });

    tearDown(() async {
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });

    test('overallMonthlyBudgetPacing skips budgets on excluded categories', () async {
      final acc = Account(
        id: 'acc-pace',
        name: 'Main',
        type: 'bank',
        balance: 5000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      final ignoredCat = AppCategory(
        id: 'cat-pace-ign',
        name: 'Pass-through',
        type: 'expense',
        colorValue: 0xFF757575,
        excludeFromTotals: true,
      );
      final normalCat = AppCategory(
        id: 'cat-pace-norm',
        name: 'Groceries',
        type: 'expense',
        colorValue: 0xFF2E7D32,
      );
      await app.addAccount(acc);
      await app.addCategory(ignoredCat);
      await app.addCategory(normalCat);

      await app.addBudget(Budget(
        id: 'b-pace-ign',
        categoryId: ignoredCat.id,
        amount: 2000,
        period: 'monthly',
        createdAt: DateTime(2026, 6, 1),
      ));
      await app.addBudget(Budget(
        id: 'b-pace-norm',
        categoryId: normalCat.id,
        amount: 600,
        period: 'monthly',
        createdAt: DateTime(2026, 6, 1),
      ));

      await app.addTransaction(AppTransaction(
        id: 'tx-pace-ign',
        type: 'expense',
        amount: 500,
        description: 'Reimbursable',
        accountId: acc.id,
        categoryId: ignoredCat.id,
        date: DateTime(2026, 6, 5),
        currency: 'EGP',
      ));
      await app.addTransaction(AppTransaction(
        id: 'tx-pace-norm',
        type: 'expense',
        amount: 150,
        description: 'Market',
        accountId: acc.id,
        categoryId: normalCat.id,
        date: DateTime(2026, 6, 6),
        currency: 'EGP',
      ));

      final pacing = app.overallMonthlyBudgetPacing(DateTime(2026, 6, 15));
      expect(pacing, isNotNull);
      // Excluded category budget (2000) must NOT inflate totalAllowance.
      expect(pacing!.allowance, closeTo(600, 0.01));
      expect(pacing.spent, closeTo(150, 0.01));
      expect(pacing.remainingAmount, closeTo(450, 0.01));
    });
  });

  group('Wave 3 — Insights Forecast, Form primitives & Export button widgets', () {
    testWidgets('InsightsScreen excludes excludeFromTotals from Spending Forecast while keeping monthly totals', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final now = DateTime.now();
      final daysElapsed = now.day.clamp(1, 31);
      final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
      final app = AppProvider();
      final cur = app.settings.currency;

      final acc = Account(
        id: 'acc-ins',
        name: 'Bank',
        type: 'bank',
        balance: 5000,
        currency: cur,
        colorValue: 0xFF1565C0,
      );
      final ignoredCat = AppCategory(
        id: 'cat-ins-ign',
        name: 'Ignored',
        type: 'expense',
        colorValue: 0xFF757575,
        excludeFromTotals: true,
      );
      final normalCat = AppCategory(
        id: 'cat-ins-norm',
        name: 'Dining',
        type: 'expense',
        colorValue: 0xFF2E7D32,
      );
      app.accounts = [acc];
      app.categories = [ignoredCat, normalCat];
      app.transactions = [
        AppTransaction(
          id: 'tx-ins-norm',
          type: 'expense',
          amount: 100,
          description: 'Dinner',
          accountId: acc.id,
          categoryId: normalCat.id,
          date: DateTime(now.year, now.month, 1),
          currency: cur,
        ),
        AppTransaction(
          id: 'tx-ins-ign',
          type: 'expense',
          amount: 200,
          description: 'Pass-through',
          accountId: acc.id,
          categoryId: ignoredCat.id,
          date: DateTime(now.year, now.month, 1),
          currency: cur,
        ),
        AppTransaction(
          id: 'tx-ins-inc',
          type: 'income',
          amount: 1000,
          description: 'Salary',
          accountId: acc.id,
          categoryId: 'def_salary',
          date: DateTime(now.year, now.month, 1),
          currency: cur,
        ),
      ];

      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            theme: buildTheme(seed: 'violet', dark: false),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const InsightsScreen(),
          ),
        ),
      );

      // Let microtask trigger compute(_computeInsights, payload) and yield to real event loop.
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      }
      await tester.pumpAndSettle();

      // Full monthly totals remain unfiltered: 100 + 200 = 300 expense, 1000 income.
      expect(find.textContaining(formatAmountMasked(300.0, cur, false)), findsWidgets);
      expect(find.textContaining(formatAmountMasked(1000.0, cur, false)), findsWidgets);

      if (daysElapsed >= 3) {
        final expectedForecast =
            formatAmountMasked((100.0 / daysElapsed) * daysInMonth, cur, false);
        final unfilteredForecast =
            formatAmountMasked((300.0 / daysElapsed) * daysInMonth, cur, false);

        expect(
          find.textContaining(expectedForecast, findRichText: true),
          findsWidgets,
        );
        expect(
          find.textContaining(unfilteredForecast, findRichText: true),
          findsNothing,
        );
      }
    });

    testWidgets('FintechCurrencyField, FintechTimeField, and clearable FintechDateField smoke test', (tester) async {
      var dateCleared = 0;
      var timeCleared = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(seed: 'violet', dark: false),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Column(
              children: [
                FintechCurrencyField(
                  currencyCode: 'USD',
                  labelText: 'Currency',
                  onChanged: (_) {},
                ),
                FintechDateField(
                  label: 'Due Date',
                  value: DateTime(2026, 6, 15),
                  onDateSelected: (_) {},
                  onClear: () => dateCleared++,
                ),
                FintechTimeField(
                  labelText: 'Reminder Time',
                  value: const TimeOfDay(hour: 9, minute: 30),
                  onChanged: (_) {},
                  onClear: () => timeCleared++,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Currency'), findsOneWidget);
      expect(find.textContaining('USD'), findsOneWidget);
      expect(find.text('Due Date'), findsOneWidget);
      expect(find.text('Reminder Time'), findsOneWidget);

      final clearButtons = find.byIcon(Icons.close_rounded);
      expect(clearButtons, findsNWidgets(2));

      await tester.tap(clearButtons.at(0));
      await tester.pumpAndSettle();
      expect(dateCleared, 1);

      await tester.tap(clearButtons.at(1));
      await tester.pumpAndSettle();
      expect(timeCleared, 1);
    });

    testWidgets('ExportScreen primary and PDF action buttons have height 48 and inherit theme r=14', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final app = AppProvider();
      final theme = buildTheme(seed: 'violet', dark: false);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const ExportScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to PDF so Print and Share OutlinedButtons are rendered.
      await tester.tap(find.text('PDF Report'));
      await tester.pumpAndSettle();

      final themeFilledShape =
          theme.filledButtonTheme.style!.shape!.resolve({}) as RoundedRectangleBorder;
      expect(themeFilledShape.borderRadius, BorderRadius.circular(14));

      final themeOutlinedShape =
          theme.outlinedButtonTheme.style!.shape!.resolve({}) as RoundedRectangleBorder;
      expect(themeOutlinedShape.borderRadius, BorderRadius.circular(14));

      final filledFinder = find.byWidgetPredicate((w) => w is FilledButton);
      expect(filledFinder, findsOneWidget);
      final filledBtn = tester.widget<FilledButton>(filledFinder);
      expect(filledBtn.style?.minimumSize?.resolve({})?.height, 48);
      // Inherits theme r=14 (no pill/custom shape override).
      expect(filledBtn.style?.shape?.resolve({}), isNull);
      expect(tester.getSize(filledFinder).height, greaterThanOrEqualTo(48));

      final outlinedFinder = find.byWidgetPredicate((w) => w is OutlinedButton);
      expect(outlinedFinder, findsNWidgets(2));
      for (final elem in outlinedFinder.evaluate()) {
        final btn = elem.widget as OutlinedButton;
        expect(btn.style?.minimumSize?.resolve({})?.height, 48);
        expect(btn.style?.shape?.resolve({}), isNull);
      }
    });
  });
}
