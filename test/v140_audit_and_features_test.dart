// test/v140_audit_and_features_test.dart
// note: Regression test suite for Expensy v1.4.0+25 (Schema v34) covering
// audit bugfixes, recurring pause/override pay, DST calendar safety, AppLock
// hardening, NotificationCore single-init, selective/full legacy restore,
// global balance masking, AppDropdownFormField, and 12-locale ARB parity.

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/app_lock_service.dart';
import 'package:expensy/services/notification_core.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Schema v34, RecurringPayment & Certificate DST safety', () {
    test('AppDatabase schema version is 34', () {
      expect(AppDatabase.currentSchemaVersion, 34);
    });

    test('RecurringPayment.isPaused round-trips via toMap/fromMap/copyWith', () {
      final base = RecurringPayment(
        id: 'rec-1',
        name: 'Streaming',
        accountId: 'acc-1',
        categoryId: 'cat-1',
        amount: 15.0,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 1, 1),
        nextDate: DateTime(2026, 2, 1),
      );
      expect(base.isPaused, isFalse);

      final paused = base.copyWith(isPaused: true);
      expect(paused.isPaused, isTrue);

      final map = paused.toMap();
      expect(map['is_paused'], 1);

      final restored = RecurringPayment.fromMap(map);
      expect(restored.isPaused, isTrue);
      expect(restored.copyWith(isPaused: false).isPaused, isFalse);
      expect(RecurringPayment.fromMap({...map, 'is_paused': 0}).isPaused, isFalse);
    });

    test('RecurringPayment.monthlyEquivalent handles plural, singular, and <= 0', () {
      RecurringPayment make(int val, String unit, {double amt = 100}) =>
          RecurringPayment(
            id: 'r-$val-$unit',
            name: 'Item',
            accountId: 'a1',
            categoryId: 'c1',
            amount: amt,
            freqVal: val,
            freqUnit: unit,
            startDate: DateTime(2026, 1, 1),
            nextDate: DateTime(2026, 1, 1),
          );

      expect(make(1, 'days', amt: 10).monthlyEquivalent(), closeTo(304.4, 0.01));
      expect(make(1, 'day', amt: 10).monthlyEquivalent(), closeTo(304.4, 0.01));
      expect(make(1, 'weeks', amt: 10).monthlyEquivalent(), closeTo(43.333, 0.01));
      expect(make(2, 'week', amt: 20).monthlyEquivalent(), closeTo(43.333, 0.01));
      expect(make(1, 'months', amt: 120).monthlyEquivalent(), closeTo(120.0, 0.01));
      expect(make(3, 'month', amt: 120).monthlyEquivalent(), closeTo(40.0, 0.01));
      expect(make(1, 'years', amt: 120).monthlyEquivalent(), closeTo(10.0, 0.01));
      expect(make(2, 'year', amt: 240).monthlyEquivalent(), closeTo(10.0, 0.01));
      expect(make(0, 'months').monthlyEquivalent(), 0.0);
      expect(make(-2, 'days').monthlyEquivalent(), 0.0);
      expect(make(1, 'invalid').monthlyEquivalent(), 0.0);
    });

    test('Certificate.nextUncollectedPeriodDate advances cleanly across DST fall-back day', () {
      final cert = Certificate(
        id: 'cert-dst',
        name: 'Daily Yield CD',
        amount: 10000,
        currency: 'USD',
        startDate: DateTime(2026, 10, 31, 23, 30),
        endDate: DateTime(2027, 10, 31),
        interestRate: 10.0,
        collectionType: 'daily',
        collectionDay: 1,
        accountId: 'acc-1',
        lastCollectedDate: DateTime(2026, 10, 31, 23, 0),
      );

      final next = cert.nextUncollectedPeriodDate;
      expect(next, isNotNull);
      expect(next!.year, 2026);
      expect(next.month, 11);
      expect(next.day, 1);
      expect(next.hour, 0);
      expect(next.minute, 0);

      final afterFallBack = Certificate(
        id: 'cert-dst-2',
        name: 'Daily Yield CD',
        amount: 10000,
        currency: 'USD',
        startDate: DateTime(2026, 10, 31),
        endDate: DateTime(2027, 10, 31),
        interestRate: 10.0,
        collectionType: 'daily',
        collectionDay: 1,
        accountId: 'acc-1',
        lastCollectedDate: DateTime(2026, 11, 1, 23, 0),
      );
      final day2 = afterFallBack.nextUncollectedPeriodDate;
      expect(day2, DateTime(2026, 11, 2));
    });
  });

  group('AppLockService validation & cooldown', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('rejects non-digit PIN strings like -123, +123, 0x12', () async {
      final svc = AppLockService();
      for (final bad in ['-123', '+123', '0x12', '123', '1234567', '12a4', ' 1234']) {
        expect(await svc.setPin(bad), isFalse, reason: 'setPin should reject "$bad"');
        expect(await svc.verifyPin(bad), isFalse, reason: 'verifyPin should reject "$bad"');
      }
    });

    test('tracks failedAttempts and activates lockout cooldown after max attempts', () async {
      final svc = AppLockService();
      await svc.resetFailedAttempts();
      expect(await svc.getFailedAttempts(), 0);
      expect(await svc.getLockoutRemainingSeconds(), 0);

      for (var i = 1; i < AppLockService.maxFailedAttempts; i++) {
        final rem = await svc.recordFailedAttempt();
        expect(rem, 0);
        expect(await svc.getFailedAttempts(), i);
      }

      final lockedRem = await svc.recordFailedAttempt();
      expect(lockedRem, AppLockService.lockoutDurationSeconds);
      expect(await svc.getLockoutRemainingSeconds(), greaterThan(0));
      expect(
        await svc.getLockoutRemainingSeconds(),
        lessThanOrEqualTo(AppLockService.lockoutDurationSeconds),
      );

      await svc.resetFailedAttempts();
      expect(await svc.getFailedAttempts(), 0);
      expect(await svc.getLockoutRemainingSeconds(), 0);
    });
  });

  group('NotificationCore determinism, DST safety & callback preservation', () {
    test('stableHash is deterministic and non-negative 28-bit int', () {
      final h1 = NotificationCore.stableHash('recurring:abc-123');
      final h2 = NotificationCore.stableHash('recurring:abc-123');
      final h3 = NotificationCore.stableHash('recurring:abc-124');
      expect(h1, h2);
      expect(h1, isNot(h3));
      expect(h1, greaterThanOrEqualTo(0));
      expect(h1, lessThanOrEqualTo(0x0FFFFFFF));
    });

    test('subtractDaysCalendar preserves midnight calendar day across DST transitions', () {
      final result = NotificationCore.subtractDaysCalendar(DateTime(2026, 11, 2, 23, 55), 2);
      expect(result, DateTime(2026, 10, 31));
      expect(result.hour, 0);
      expect(result.minute, 0);
    });

    test('repeated ensureInitialized preserves warm tap callback', () async {
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      const channel = MethodChannel('dexterous.com/flutter/local_notifications');
      var initCalls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'initialize') {
          initCalls++;
          return true;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
        NotificationCore.onNotificationTap = null;
      });

      final received = <String>[];
      NotificationCore.onNotificationTap = received.add;

      final first = await NotificationCore.ensureInitialized();
      final second = await NotificationCore.ensureInitialized();
      expect(first, isTrue);
      expect(second, isTrue);
      expect(NotificationCore.onNotificationTap, isNotNull);
      NotificationCore.onNotificationTap!.call('recurring:test-1');
      expect(received, ['recurring:test-1']);
      expect(initCalls, lessThanOrEqualTo(1));
    });
  });

  group('AppProvider & AppDatabase v1.4.0 regression tests', () {
    late AppDatabase db;
    late AppProvider provider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db);
      provider = AppProvider();
      await provider.load();
    });

    tearDown(() async {
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });

    test('updateTransfer rejects same balance account & missing rates without deleting legs', () async {
      final bank = Account(
        id: 'bank-1',
        name: 'Main Bank',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      final debit = Account(
        id: 'debit-1',
        name: 'Bank Debit',
        type: 'debit',
        balance: 0,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
        linkedAccountId: bank.id,
      );
      final usdBank = Account(
        id: 'bank-usd',
        name: 'USD Bank',
        type: 'bank',
        balance: 500,
        currency: 'USD',
        colorValue: 0xFF2E7D32,
      );
      final cash = Account(
        id: 'cash-1',
        name: 'Cash',
        type: 'cash',
        balance: 200,
        currency: 'EGP',
        colorValue: 0xFF6D4C41,
      );
      await provider.addAccount(bank);
      await provider.addAccount(debit);
      await provider.addAccount(usdBank);
      await provider.addAccount(cash);

      final created = await provider.addTransfer(
        fromId: bank.id,
        toId: cash.id,
        fromAmount: 100,
      );
      expect(created, isNotNull);
      final gid = created!.transferGroupId!;
      expect(provider.transactions.where((t) => t.transferGroupId == gid).length, 2);

      // Same effective balance-holding account (bank-1 <-> debit-1 linked to bank-1).
      await provider.updateTransfer(
        transferGroupId: gid,
        fromId: bank.id,
        toId: debit.id,
        fromAmount: 250,
      );
      expect(provider.transactions.where((t) => t.transferGroupId == gid).length, 2);
      expect(provider.accountById(bank.id)!.balance, closeTo(900, 0.01));
      expect(provider.accountById(cash.id)!.balance, closeTo(300, 0.01));

      // Cross-currency without exchange rates throws and leaves existing legs untouched.
      await expectLater(
        () => provider.updateTransfer(
          transferGroupId: gid,
          fromId: bank.id,
          toId: usdBank.id,
          fromAmount: 150,
        ),
        throwsA(isA<RatesUnavailableException>()),
      );
      expect(provider.transactions.where((t) => t.transferGroupId == gid).length, 2);
      expect(provider.accountById(bank.id)!.balance, closeTo(900, 0.01));
      expect(provider.accountById(cash.id)!.balance, closeTo(300, 0.01));
    });

    test('purchaseWishlistItem(useLinkedGoal: true) avoids double-charge and refunds excess', () async {
      final acc = Account(
        id: 'acc-wish',
        name: 'Bank',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      await provider.addAccount(acc);

      final goal = SavingsGoal(
        id: 'goal-1',
        name: 'Headphones Goal',
        targetAmount: 500,
        currentAmount: 500,
        currency: 'EGP',
        colorValue: 0xFF2E7D32,
      );
      await provider.addSavingsGoal(goal);

      final item = WishlistItem(
        id: 'wish-1',
        name: 'Headphones',
        targetPrice: 400,
        priority: 'high',
        goalId: goal.id,
      );
      await provider.addWishlist(item);

      await provider.purchaseWishlistItem(
        item: item,
        accountId: acc.id,
        categoryId: 'cat-shop',
        amount: 400,
        currency: 'EGP',
        useLinkedGoal: true,
      );

      // Goal had 500 (already set aside), item cost 400 -> 100 refunded to bank, no double-charge.
      expect(provider.accountById(acc.id)!.balance, closeTo(1100, 0.01));
      final updatedGoal = provider.savingsGoals.firstWhere((g) => g.id == goal.id);
      expect(updatedGoal.isCompleted, isTrue);
      expect(updatedGoal.currentAmount, closeTo(0, 0.01));
      expect(provider.wishlist.firstWhere((w) => w.id == item.id).isPurchased, isTrue);
    });

    test('budgetPacing respects custom monthStartDay', () async {
      provider.settings.monthStartDay = 15;
      final budget = Budget(
        id: 'bud-1',
        categoryId: 'cat-food',
        amount: 3000,
        period: 'monthly',
        createdAt: DateTime(2026, 1, 1),
      );
      await provider.addBudget(budget);

      // Reference date: 2026-06-16 (day 2 of cycle Jun 15 -> Jul 15, which has 30 days).
      final pacing = provider.budgetPacing(budget, DateTime(2026, 6, 16));
      expect(pacing.totalDaysInPeriod, 30);
      expect(pacing.elapsedDays, 2);
      expect(pacing.daysRemaining, 29);
    });

    test('toggleRecurringPaused and markRecurringPaid(overrideAmount:)', () async {
      final acc = Account(
        id: 'acc-rec',
        name: 'Wallet',
        type: 'cash',
        balance: 500,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      await provider.addAccount(acc);

      final rec = RecurringPayment(
        id: 'rec-pay',
        name: 'Electricity',
        accountId: acc.id,
        categoryId: 'cat-util',
        amount: 100,
        paymentType: 'expense',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 5, 1),
        nextDate: DateTime(2026, 5, 1),
      );
      await provider.addRecurring(rec);

      await provider.toggleRecurringPaused(rec.id);
      expect(provider.recurring.firstWhere((r) => r.id == rec.id).isPaused, isTrue);
      await provider.toggleRecurringPaused(rec.id);
      expect(provider.recurring.firstWhere((r) => r.id == rec.id).isPaused, isFalse);

      await provider.markRecurringPaid(
        provider.recurring.firstWhere((r) => r.id == rec.id),
        occurrenceDate: DateTime(2026, 5, 1),
        overrideAmount: 135.0,
      );
      expect(provider.accountById(acc.id)!.balance, closeTo(365.0, 0.01));
      final history = await provider.getHistoryFor(rec.id);
      expect(history, hasLength(1));
      expect(history.first.amount, closeTo(135.0, 0.01));
    });

    test('certificatesDueOnDay and creditCardsDueOnDay detect due items', () async {
      final bank = Account(
        id: 'acc-cert-bank',
        name: 'Bank',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      final cc = Account(
        id: 'cc-1',
        name: 'Visa',
        type: 'credit',
        balance: -450,
        currency: 'EGP',
        colorValue: 0xFFC62828,
        dueDay: 15,
        statementDay: 25,
        creditLimit: 5000,
      );
      await provider.addAccount(bank);
      await provider.addAccount(cc);

      final cert = Certificate(
        id: 'cert-due',
        name: 'Fixed CD',
        amount: 5000,
        currency: 'EGP',
        startDate: DateTime(2026, 4, 15),
        endDate: DateTime(2027, 4, 15),
        interestRate: 12.0,
        collectionType: 'monthly',
        collectionDay: 15,
        accountId: bank.id,
      );
      await provider.addCertificate(cert);

      final dueDay = DateTime(2026, 5, 15);
      expect(provider.certificatesDueOnDay(dueDay).map((c) => c.id), contains(cert.id));
      expect(provider.creditCardsDueOnDay(dueDay).map((e) => e.account.id), contains(cc.id));
      expect(provider.creditCardsDueOnDay(DateTime(2026, 5, 16)), isEmpty);
    });

    test('shouldShowBackupNudge respects threshold, recency, and snooze', () async {
      final acc = Account(
        id: 'acc-nudge',
        name: 'Cash',
        type: 'cash',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      await provider.addAccount(acc);
      expect(provider.shouldShowBackupNudge, isFalse);

      // Populate 20 transactions.
      provider.transactions = List.generate(
        20,
        (i) => AppTransaction(
          id: 'tx-$i',
          type: 'expense',
          amount: 10,
          description: 'Item $i',
          accountId: acc.id,
          categoryId: 'cat-1',
          date: DateTime(2026, 6, 1),
          currency: 'EGP',
        ),
      );
      provider.settings.lastManualBackupMs = 0;
      provider.settings.backupNudgeDismissedUntilMs = 0;
      expect(provider.shouldShowBackupNudge, isTrue);

      provider.settings.lastManualBackupMs = DateTime.now().millisecondsSinceEpoch;
      expect(provider.shouldShowBackupNudge, isFalse);

      provider.settings.lastManualBackupMs =
          DateTime.now().subtract(const Duration(days: 35)).millisecondsSinceEpoch;
      expect(provider.shouldShowBackupNudge, isTrue);

      provider.settings.backupNudgeDismissedUntilMs =
          DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch;
      expect(provider.shouldShowBackupNudge, isFalse);
    });

    test('importSelective from < v28 preserves live accounts; importAll clears missing tables', () async {
      final liveCredit = Account(
        id: 'live-cc',
        name: 'Live Card',
        type: 'credit',
        balance: -250,
        currency: 'EGP',
        colorValue: 0xFFC62828,
      );
      await db.insertAccount(liveCredit);
      await db.insertInvoice(Invoice(
        id: 'live-inv',
        title: 'Store Receipt',
        vendor: 'Store',
        amount: 99,
        currency: 'EGP',
        purchaseDate: DateTime(2026, 6, 1),
        createdAt: DateTime(2026, 6, 1),
      ));

      // Legacy v25 backup containing a positive credit balance and no invoices table.
      final legacyBackup = <String, dynamic>{
        'version': 25,
        'accounts': [
          {
            'id': 'live-cc',
            'name': 'Old Card',
            'type': 'credit',
            'balance': 500.0,
            'currency': 'EGP',
            'color_value': 0xFFC62828,
          },
        ],
        'budgets': [
          {
            'id': 'legacy-bud',
            'category_id': 'cat-food',
            'amount': 300.0,
            'period': 'monthly',
            'created_at': DateTime(2026, 1, 1).toIso8601String(),
          },
        ],
      };

      // Selective import of ONLY budgets must NOT flip/corrupt untouched live accounts.
      await db.importSelective(legacyBackup, {'budgets'});
      final accountsAfterSelective = await db.getAccounts();
      expect(accountsAfterSelective.single.balance, closeTo(-250, 0.01));
      expect((await db.getBudgets()).map((b) => b.id), contains('legacy-bud'));

      // Full import of legacy backup missing invoices must clear live invoices.
      await db.importAll(legacyBackup);
      expect(await db.getInvoices(), isEmpty);
    });
  });

  group('Masking, AppDropdownFormField & 12-locale ARB parity', () {
    test('formatAmountMasked returns kMaskedBalance when hidden', () {
      expect(formatAmountMasked(1234.56, 'USD', true), kMaskedBalance);
      expect(formatAmountMasked(1234.56, 'USD', true, overrideMask: '***'), '***');
      expect(formatAmountMasked(1234.56, 'USD', false), isNot(kMaskedBalance));
      expect(formatAmountMasked(1234.56, 'USD', false, showSign: true), startsWith('+'));
    });

    testWidgets('AppDropdownFormField survives switching items/value without AssertionError', (tester) async {
      Widget buildHarness(String? value, List<String> options) => MaterialApp(
            home: Scaffold(
              body: AppDropdownFormField<String>(
                value: value,
                items: options
                    .map((o) => DropdownMenuItem<String>(value: o, child: Text(o)))
                    .toList(),
                onChanged: (_) {},
              ),
            ),
          );

      await tester.pumpWidget(buildHarness('a', ['a', 'b']));
      await tester.pumpWidget(buildHarness('a', ['x', 'y']));
      await tester.pumpWidget(buildHarness('y', ['x', 'y']));
      await tester.pumpWidget(buildHarness(null, []));
      expect(tester.takeException(), isNull);
    });

    test('all 12 ARB locales maintain exact key parity, non-empty values, and placeholders', () {
      final l10nDir = Directory('lib/l10n');
      final arbFiles = l10nDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.arb') && f.uri.pathSegments.last.startsWith('app_'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

      expect(arbFiles.length, 12);

      final enMap = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
      final enKeys = enMap.keys.where((k) => !k.startsWith('@')).toSet();
      final placeholderRegex = RegExp(r'\{([A-Za-z_][A-Za-z0-9_]*)\}');

      expect(enKeys.length, 1740);
      expect(kCurrencies.length, 152);
      expect(kCategoryIconOptions.length, 87);

      // Every currency in kCurrencies must have a matching currency_<CODE> ARB key.
      for (final cur in kCurrencies) {
        expect(
          enKeys.contains('currency_${cur.code}'),
          isTrue,
          reason: 'Missing ARB key currency_${cur.code}',
        );
      }

      // Every category icon label in kCategoryIconOptions must have a matching catIcon_* ARB key.
      for (final opt in kCategoryIconOptions) {
        final parts = opt.label.split(' ');
        final keySuffix = parts.first.toLowerCase() +
            parts
                .skip(1)
                .map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1).toLowerCase())
                .join();
        expect(
          enKeys.contains('catIcon_$keySuffix'),
          isTrue,
          reason: 'Missing ARB key catIcon_$keySuffix for icon "${opt.label}"',
        );
      }

      for (final file in arbFiles) {
        final name = file.uri.pathSegments.last;
        final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        expect(map['@@locale'], isA<String>(), reason: '$name missing @@locale');
        expect((map['@@locale'] as String).isNotEmpty, isTrue, reason: '$name empty @@locale');

        final keys = map.keys.where((k) => !k.startsWith('@')).toSet();
        expect(
          keys,
          equals(enKeys),
          reason: '$name key mismatch (missing: ${enKeys.difference(keys)}, extra: ${keys.difference(enKeys)})',
        );

        for (final key in enKeys) {
          final val = map[key];
          expect(val, isA<String>(), reason: '$name[$key] is not a String');
          expect((val as String).trim().isNotEmpty, isTrue, reason: '$name[$key] is empty');

          if (name != 'app_en.arb') {
            final enPlaceholders = placeholderRegex
                .allMatches(enMap[key] as String)
                .map((m) => m.group(1)!)
                .toSet();
            final locPlaceholders = placeholderRegex
                .allMatches(val)
                .map((m) => m.group(1)!)
                .toSet();
            expect(
              locPlaceholders,
              equals(enPlaceholders),
              reason: '$name[$key] placeholder mismatch: expected $enPlaceholders, got $locPlaceholders',
            );
          }
        }
      }
    });
  });
}
