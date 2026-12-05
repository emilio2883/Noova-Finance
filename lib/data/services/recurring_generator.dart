import '../models/recurring_rule.dart';
import '../models/transaction.dart';
import '../repositories/recurring_repo.dart';
import '../repositories/transaction_repo.dart';

/// Auto-generates transactions for due recurring rules (spec FR-010).
/// Runs on app startup; generates any overdue occurrences.
class RecurringGenerator {
  final RecurringRepository _recurringRepo;
  final TransactionRepository _transactionRepo;

  RecurringGenerator(this._recurringRepo, this._transactionRepo);

  /// Generate all due transactions as of [now]. Returns count generated.
  Future<int> generateDue({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final dueRules = await _recurringRepo.findDue(today);
    var generated = 0;

    for (final rule in dueRules) {
      final date = _occurrenceDate(rule, today);
      if (date == null) continue;

      // Avoid duplicates across the whole period (not just the exact day),
      // so a restored backup never re-generates an existing occurrence.
      final bounds = _periodBounds(rule, date);
      final existing =
          await _transactionRepo.getByDateRange(bounds.$1, bounds.$2);
      final alreadyThere = existing.any(
        (t) =>
            (t.recurringRuleId == rule.id && t.isRecurring) ||
            // Safety net: an equal movement (category+type+amount) already
            // exists in this period (e.g. manual entry or restored backup).
            (t.categoryId == rule.categoryId &&
                t.type == rule.type &&
                t.amountBps == rule.amountBps),
      );
      if (alreadyThere) {
        rule.lastGenerated = date;
        await _recurringRepo.update(rule);
        continue;
      }

      await _transactionRepo.insert(Transaction(
        date: date,
        amountBps: rule.amountBps,
        type: rule.type,
        categoryId: rule.categoryId,
        description: 'Generado automáticamente (recurrente)',
        isRecurring: true,
        recurringRuleId: rule.id,
      ));

      rule.lastGenerated = date;
      await _recurringRepo.update(rule);
      generated++;
    }
    return generated;
  }

  (DateTime, DateTime) _periodBounds(RecurringRule rule, DateTime date) {
    if (rule.frequency == RecurringFrequency.monthly) {
      return (
        DateTime(date.year, date.month, 1),
        DateTime(date.year, date.month + 1, 0, 23, 59, 59, 999),
      );
    }
    // quincenal
    if (date.day <= 15) {
      return (
        DateTime(date.year, date.month, 1),
        DateTime(date.year, date.month, 15, 23, 59, 59, 999),
      );
    }
    return (
      DateTime(date.year, date.month, 16),
      DateTime(date.year, date.month + 1, 0, 23, 59, 59, 999),
    );
  }

  /// The occurrence date for [rule] in the current period, or null if
  /// the activation day hasn't been reached yet.
  DateTime? _occurrenceDate(RecurringRule rule, DateTime now) {
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    final day = rule.activationDay > lastDay ? lastDay : rule.activationDay;
    if (now.day < day) return null;

    if (rule.frequency == RecurringFrequency.monthly) {
      return DateTime(now.year, now.month, day);
    }
    // quincenal: activationDay 1 -> day 1, activationDay 16 -> day 16
    return DateTime(now.year, now.month, day);
  }
}
