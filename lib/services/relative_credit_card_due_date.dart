/// Calculates a statement payment deadline using calendar days, not elapsed
/// 24-hour intervals. The closing day is clamped to the statement month.
DateTime relativeCreditCardDueDate({
  required int year,
  required int month,
  required int statementDay,
  required int daysAfterStatement,
}) {
  if (month < 1 || month > 12) {
    throw RangeError.range(month, 1, 12, 'month');
  }
  if (statementDay < 1 || statementDay > 31) {
    throw RangeError.range(statementDay, 1, 31, 'statementDay');
  }
  if (daysAfterStatement < 1) {
    throw RangeError.value(daysAfterStatement, 'daysAfterStatement');
  }

  final lastDay = DateTime(year, month + 1, 0).day;
  final closingDay = statementDay > lastDay ? lastDay : statementDay;
  return DateTime(year, month, closingDay + daysAfterStatement);
}
