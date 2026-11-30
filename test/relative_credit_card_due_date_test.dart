import 'package:expensy/services/relative_credit_card_due_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime due(int year, int month, int day, int days) =>
      relativeCreditCardDueDate(
        year: year,
        month: month,
        statementDay: day,
        daysAfterStatement: days,
      );

  test('handles different month lengths', () {
    expect(due(2026, 11, 13, 25), DateTime(2026, 12, 8));
    expect(due(2026, 11, 28, 27), DateTime(2026, 12, 25));
    expect(due(2027, 1, 28, 27), DateTime(2027, 2, 24));
  });

  test('clamps the closing day in February', () {
    expect(due(2027, 2, 31, 25), DateTime(2027, 3, 25));
    expect(due(2028, 2, 31, 25), DateTime(2028, 3, 25));
    expect(due(2027, 2, 28, 27), DateTime(2027, 3, 27));
    expect(due(2028, 2, 28, 27), DateTime(2028, 3, 26));
  });

  test('handles year boundaries and invalid inputs', () {
    expect(due(2026, 12, 13, 25), DateTime(2027, 1, 7));
    expect(() => due(2026, 13, 13, 25), throwsRangeError);
    expect(() => due(2026, 12, 0, 25), throwsRangeError);
    expect(() => due(2026, 12, 13, 0), throwsRangeError);
  });
}
