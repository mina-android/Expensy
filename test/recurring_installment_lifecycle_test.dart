import 'package:expensy/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RecurringPayment date math & installment lifecycle', () {
    test('Anchor day preservation prevents Feb 28 permanent drift', () {
      final r = RecurringPayment(
        id: 'r1',
        name: 'Rent',
        accountId: 'a1',
        categoryId: 'c1',
        amount: 5000,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 1, 31, 14, 30),
        nextDate: DateTime(2026, 1, 31, 14, 30),
      );
      final feb = r.advanceDateFrom(r.nextDate);
      expect(feb, equals(DateTime(2026, 2, 28)));
      final mar = r.advanceDateFrom(feb);
      expect(mar, equals(DateTime(2026, 3, 31)));
      final apr = r.advanceDateFrom(mar);
      expect(apr, equals(DateTime(2026, 4, 30)));
      final may = r.advanceDateFrom(apr);
      expect(may, equals(DateTime(2026, 5, 31)));
    });

    test('totalPayments respects day-of-month (Jan 25 -> Mar 10 is 2, not 3)', () {
      final r = RecurringPayment(
        id: 'r2',
        name: 'Phone Plan',
        accountId: 'a1',
        categoryId: 'c1',
        amount: 1000,
        recurringType: 'installment',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 1, 25),
        nextDate: DateTime(2026, 1, 25),
        endDate: DateTime(2026, 3, 10),
      );
      expect(r.totalPayments, equals(2));
      expect(r.remainingPayments, equals(2));
      expect(r.isInstallmentEnded, isFalse);

      final done = r.copyWith(
        paidPayments: 2,
        nextDate: DateTime(2026, 3, 25),
      );
      expect(done.isEnded, isTrue);
      expect(done.remainingPayments, equals(0));
      expect(done.isInstallmentEnded, isTrue);
    });

    test('Time-of-day on startDate does not skip final daily installment', () {
      final r = RecurringPayment(
        id: 'r3',
        name: 'Daily',
        accountId: 'a1',
        categoryId: 'c1',
        amount: 100,
        recurringType: 'installment',
        freqVal: 1,
        freqUnit: 'days',
        startDate: DateTime(2026, 5, 1, 16, 45),
        nextDate: DateTime(2026, 5, 3, 16, 45),
        endDate: DateTime(2026, 5, 3, 0, 0),
        paidPayments: 2,
      );
      expect(r.totalPayments, equals(3));
      expect(r.isEnded, isFalse);
      expect(r.isInstallmentEnded, isFalse);
    });

    test('CompletedInstallmentCelebration JSON round-trip', () {
      final orig = CompletedInstallmentCelebration(
        recurringId: 'r_done',
        name: 'Laptop',
        totalPaid: 24000,
        totalPayments: 12,
        currency: 'EGP',
        categoryColorValue: 0xFF2E7D32,
        completedAt: DateTime(2026, 12, 19, 10, 30),
      );
      final restored =
          CompletedInstallmentCelebration.fromJson(orig.toJson());
      expect(restored.recurringId, equals(orig.recurringId));
      expect(restored.name, equals(orig.name));
      expect(restored.totalPaid, equals(orig.totalPaid));
      expect(restored.totalPayments, equals(orig.totalPayments));
      expect(restored.currency, equals(orig.currency));
    });
  });
}
