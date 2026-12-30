import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/services/recurring_occurrences.dart';

RecurringRule _rule({
  required RecurringFrequency freq,
  int activationDay = 1,
  DateTime? start,
  DateTime? end,
}) => RecurringRule(
  categoryId: 1,
  amountBps: 100,
  frequency: freq,
  type: TransactionType.income,
  activationDay: activationDay,
  startDate: start ?? DateTime(2026, 1, 1),
)..endDate = end;

void main() {
  test('monthly: one per month, day 31 clamps to month end', () {
    final r = _rule(freq: RecurringFrequency.monthly, activationDay: 31);
    final occ = recurringOccurrences(
      r,
      DateTime(2026, 1, 1),
      DateTime(2026, 3, 31),
    );
    expect(occ, [
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 28),
      DateTime(2026, 3, 31),
    ]);
  });

  test('quincenal: two per month (day 1 and 16)', () {
    final r = _rule(freq: RecurringFrequency.quincenal, activationDay: 16);
    final occ = recurringOccurrences(
      r,
      DateTime(2026, 3, 1),
      DateTime(2026, 3, 31),
    );
    expect(occ, [DateTime(2026, 3, 1), DateTime(2026, 3, 16)]);
  });

  test('respects start and end dates', () {
    final r = _rule(
      freq: RecurringFrequency.quincenal,
      start: DateTime(2026, 3, 10),
      end: DateTime(2026, 3, 20),
    );
    final occ = recurringOccurrences(
      r,
      DateTime(2026, 3, 1),
      DateTime(2026, 4, 30),
    );
    expect(occ, [DateTime(2026, 3, 16)]); // 1 excluded (<start), 16 within
  });
}
