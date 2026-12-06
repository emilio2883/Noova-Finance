import '../models/condition_segment.dart';
import '../models/loan.dart';
import '../models/loan_payment.dart';
import '../models/recurring_rule.dart';
import '../models/transaction.dart';
import '../repositories/condition_segment_repo.dart';
import '../repositories/loan_payment_repo.dart';
import '../repositories/loan_repo.dart';
import '../repositories/recurring_repo.dart';
import '../repositories/transaction_repo.dart';

/// Auto-generates movements for due recurring rules (spec FR-010).
/// Runs on app startup; generates any overdue occurrences.
///
/// When a rule is bound to a loan (`loanId != null`, Préstamos feature 013),
/// the confirmed quota generates **only** a [LoanPayment] (origin `recurrente`)
/// — never a `Transaction` — to avoid double-counting the expense. When the
/// rule has no loan link it keeps the legacy behaviour (a `Transaction`).
class RecurringGenerator {
  final RecurringRepository _recurringRepo;
  final TransactionRepository _transactionRepo;
  final LoanRepository? _loanRepo;
  final ConditionSegmentRepository? _conditionSegmentRepo;
  final LoanPaymentRepository? _loanPaymentRepo;

  RecurringGenerator(
    this._recurringRepo,
    this._transactionRepo, {
    LoanRepository? loanRepo,
    ConditionSegmentRepository? conditionSegmentRepo,
    LoanPaymentRepository? loanPaymentRepo,
  })  : _loanRepo = loanRepo,
        _conditionSegmentRepo = conditionSegmentRepo,
        _loanPaymentRepo = loanPaymentRepo;

  /// Generate all due movements as of [now]. Returns count generated.
  Future<int> generateDue({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final dueRules = await _recurringRepo.findDue(today);
    var generated = 0;

    for (final rule in dueRules) {
      final date = _occurrenceDate(rule, today);
      if (date == null) continue;

      // Bounds of the current occurrence period (month / quincena).
      final bounds = _periodBounds(rule, date);

      // Loan-linked rule: generate a single, idempotent LoanPayment only.
      if (rule.loanId != null && _loanPaymentRepo != null) {
        // If a loan repository is wired, only reconcile loans that still exist
        // and are active (never generate payments for a settled loan).
        if (_loanRepo != null) {
          final loan = await _loanRepo.getById(rule.loanId!);
          if (loan == null || loan.estado == EstadoPrestamo.liquidado) {
            rule.lastGenerated = date;
            await _recurringRepo.update(rule);
            continue;
          }
        }
        final existing = await _loanPaymentRepo.getByRecurring(rule.id);
        final alreadyThere = existing.any(
          (p) => !p.fecha.isBefore(bounds.$1) && !p.fecha.isAfter(bounds.$2),
        );
        if (!alreadyThere) {
          final seg = await _segmentAt(rule.loanId!, date);
          await _loanPaymentRepo.insert(LoanPayment(
            loanId: rule.loanId!,
            fecha: date,
            cuotaBps: rule.amountBps,
            // 0 = unknown ⇒ the calculator derives the interest by formula.
            interesRealBps: 0,
            feciBps: 0,
            seguroBps: seg?.seguroBps ?? 0,
            comisionBps: seg?.comisionBps ?? 0,
            origen: OrigenPago.recurrente,
            recurringRuleId: rule.id,
          ));
          generated++;
        }
        // Advance the rule either way so a restored backup never re-triggers.
        rule.lastGenerated = date;
        await _recurringRepo.update(rule);
        continue;
      }

      // Avoid duplicates across the whole period (not just the exact day),
      // so a restored backup never re-generates an existing occurrence.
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

  /// Governing condition segment for [date] on [loanId], or null if the loan
  /// has no segments / no repo is wired.
  Future<ConditionSegment?> _segmentAt(int loanId, DateTime date) async {
    final repo = _conditionSegmentRepo;
    if (repo == null) return null;
    final conds = await repo.byLoan(loanId);
    if (conds.isEmpty) return null;
    ConditionSegment? best;
    for (final c in conds) {
      if (!c.fechaInicio.isAfter(date)) {
        if (best == null || c.fechaInicio.isAfter(best.fechaInicio)) {
          best = c;
        }
      }
    }
    if (best != null) return best;
    // Date precedes all segments: use the earliest (robustness).
    var earliest = conds.first;
    for (final c in conds) {
      if (c.fechaInicio.isBefore(earliest.fechaInicio)) earliest = c;
    }
    return earliest;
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
