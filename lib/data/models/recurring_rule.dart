import 'package:decimal/decimal.dart';
import 'package:isar_community/isar.dart';

import '../../core/utils/decimal_utils.dart';
import 'transaction.dart';

part 'recurring_rule.g.dart';

enum RecurringFrequency { quincenal, monthly }

/// Rule for auto-generating transactions (spec FR-010).
@collection
class RecurringRule {
  Id id = Isar.autoIncrement;

  /// FK -> Category.id
  int categoryId;

  /// Amount in ten-thousandths of a unit.
  int amountBps;

  @Enumerated(EnumType.name)
  RecurringFrequency frequency;

  @Enumerated(EnumType.name)
  TransactionType type;

  /// Day of month when the transaction activates (1-31).
  /// For quincenal: 1 (first quincena) or 16 (second quincena).
  int activationDay;

  bool isActive;

  DateTime startDate;

  /// null = indefinite
  DateTime? endDate;

  /// Last date a transaction was auto-generated for this rule.
  DateTime? lastGenerated;

  /// Optional human label (provider/servicio, e.g. "Netflix").
  String? label;

  /// Marks this rule as a subscription (Feature 5).
  bool isSubscription;

  /// Days before the charge to remind (0 = same day).
  int reminderDaysBefore;

  /// If non-null, this rule is bound to a loan; when the period is confirmed,
  /// `RecurringGenerator` also creates a `LoanPayment` (origin=recurrente).
  /// Additive/optional (null for all pre-existing rules).
  int? loanId;

  /// Decimal view of [amountBps]. Not stored.
  @ignore
  Decimal get amount => DecimalUtils.fromBps(amountBps);

  RecurringRule({
    required this.categoryId,
    required this.amountBps,
    required this.frequency,
    this.type = TransactionType.expense,
    required this.activationDay,
    this.isActive = true,
    required this.startDate,
    this.endDate,
    DateTime? lastGenerated,
    this.label,
    this.isSubscription = false,
    this.reminderDaysBefore = 0,
    this.loanId,
  });
}
