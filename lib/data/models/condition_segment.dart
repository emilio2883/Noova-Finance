import 'package:isar_community/isar.dart';

part 'condition_segment.g.dart';

/// A time-bounded slice of a loan's conditions ([Loan] has 1..N segments).
///
/// The segment that governs a given period is the one with the greatest
/// `fechaInicio <= paymentDate`. `fechaFin` is informational (derived for
/// display) and does NOT drive the calculation.
///
/// Money and rates are exact `int` ten-thousandths (bps). Never `double`.
@collection
class ConditionSegment {
  Id id = Isar.autoIncrement;

  /// Logical FK to `Loan.id`.
  @Index()
  int loanId;

  /// Start of the segment's validity.
  DateTime fechaInicio;

  /// End of validity (informational; `null` = current segment).
  DateTime? fechaFin;

  /// Annual rate of the segment, in ten-thousandths (5.5% = 550).
  int tasaBps;

  /// Total per-period payment including charges, in ten-thousandths.
  int cuotaBps;

  /// Per-period insurance, in ten-thousandths.
  int seguroBps;

  /// Per-period commission, in ten-thousandths.
  int comisionBps;

  /// Annual FECI rate in ten-thousandths (1% = 100). Charge applied on the
  /// outstanding balance (Ley 4 de 1994). 0 = not applicable.
  int feciBps;

  ConditionSegment({
    this.loanId = 0,
    required this.fechaInicio,
    this.fechaFin,
    this.tasaBps = 0,
    this.cuotaBps = 0,
    this.seguroBps = 0,
    this.comisionBps = 0,
    this.feciBps = 0,
  });
}
