import 'package:isar_community/isar.dart';

part 'loan_payment.g.dart';

/// How a [LoanPayment] was created.
enum OrigenPago { manual, importado, recurrente }

/// A real payment posted by the bank for a [Loan].
///
/// In [ModoPrestamo.real] the bank's interest ([interesRealBps]) drives the
/// reconciliation; a value of `0` means "unknown" so the calculator derives it
/// by formula. All amounts are exact `int` ten-thousandths (bps); never double.
@collection
class LoanPayment {
  Id id = Isar.autoIncrement;

  /// Logical FK to `Loan.id`.
  @Index()
  int loanId;

  /// Payment date (bank posting date).
  DateTime fecha;

  /// Payment charged by the bank (includes charges), in ten-thousandths.
  int cuotaBps;

  /// Bank's real interest for the period. `0` = unknown ⇒ calculator derives it.
  int interesRealBps;

  /// FECI charged in the payment, in ten-thousandths.
  int feciBps;

  /// Insurance charged, in ten-thousandths.
  int seguroBps;

  /// Commission charged, in ten-thousandths.
  int comisionBps;

  /// Provenance of the payment.
  @Enumerated(EnumType.name)
  OrigenPago origen;

  /// Logical FK to the recurring rule that generated it (idempotency).
  int? recurringRuleId;

  /// Reserved hash for import/recurring idempotency (import is feature 013.1).
  @Index()
  String? importHash;

  /// Extraordinary principal payment, in ten-thousandths. When `> 0` the
  /// payment reduces principal directly and is shown in the plan's
  /// "Abono a capital" column. A capital-only payment has `cuotaBps == 0`.
  ///
  /// The `z` prefix keeps Isar's generated property id after the existing
  /// fields; the getter keeps the public API readable.
  int zAbonoCapitalBps;

  @Ignore()
  int get abonoCapitalBps => zAbonoCapitalBps;

  set abonoCapitalBps(int value) => zAbonoCapitalBps = value;

  LoanPayment({
    this.loanId = 0,
    required this.fecha,
    this.cuotaBps = 0,
    this.interesRealBps = 0,
    this.feciBps = 0,
    this.seguroBps = 0,
    this.comisionBps = 0,
    this.zAbonoCapitalBps = 0,
    this.origen = OrigenPago.manual,
    this.recurringRuleId,
    this.importHash,
  });
}
