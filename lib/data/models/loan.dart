import 'package:isar/isar.dart';

part 'loan.g.dart';

/// How the day-count between payments is measured for the interest formula.
enum Convencion { conv30360, actual360, actual365 }

/// Source of the per-period interest: the bank's real figure (`real`) or the
/// formula (`calc`).
enum ModoPrestamo { real, calc }

/// Loan lifecycle state.
enum EstadoPrestamo { activo, liquidado }

/// A personal loan tracked by the app (Préstamos, feature 013).
///
/// Money and rates are ALWAYS stored as exact integers in ten-thousandths
/// (bps, 1/10 000). NEVER use `double`/float for monetary math (Art. V).
///
/// `principalBps` is informational in [ModoPrestamo.real]; [saldoInicialBps]
/// (when set) is the starting balance used by the calculator, otherwise
/// [principalBps] is used.
@collection
class Loan {
  Id id = Isar.autoIncrement;

  /// Human name of the loan (e.g. "Préstamo Consumo GG").
  String nombre;

  /// Bank / entity (optional).
  String? banco;

  /// Loan amount, in ten-thousandths of the currency.
  int principalBps;

  /// Issue/disbursement date (initial anchor).
  DateTime fechaEmision = DateTime.now();

  /// Optional contractual end date. When set, the calculator does not project
  /// installments past it (the loan's working life is bounded by this range).
  DateTime? fechaCulminacion;

  /// Optional bank-statement balance (to reconcile model vs bank).
  int? saldoBancoBps;
  DateTime? saldoBancoFecha;

  /// Monthly payment day (1-31), clamped to the last day of the month.
  int diaPago;

  /// Annual day base (360 or 365).
  int baseAnual;

  /// Day-count convention used for the interest formula.
  @Enumerated(EnumType.name)
  Convencion convencion;

  /// Interest source: bank's real interest (`real`) or formula (`calc`).
  @Enumerated(EnumType.name)
  ModoPrestamo modo;

  /// Starting balance for the calculator when it differs from [principalBps].
  /// `null` ⇒ use [principalBps].
  int? saldoInicialBps;

  /// Adjustment applied to the first real payment (>= 0).
  int ajusteInicialBps;

  /// FECI rate per period, in ten-thousandths (rate applied to the balance).
  int feciBps;

  /// `USD` | `PAB` (1:1, no FX in v1).
  String moneda;

  /// Lifecycle state.
  @Enumerated(EnumType.name)
  EstadoPrestamo estado;

  /// Free-form notes.
  String? notas;

  /// Creation audit timestamp.
  DateTime createdAt = DateTime.now();

  Loan({
    this.nombre = '',
    this.banco,
    this.principalBps = 0,
    this.fechaCulminacion,
    this.saldoBancoBps,
    this.saldoBancoFecha,
    this.diaPago = 1,
    this.baseAnual = 360,
    this.convencion = Convencion.conv30360,
    this.modo = ModoPrestamo.calc,
    this.saldoInicialBps,
    this.ajusteInicialBps = 0,
    this.feciBps = 0,
    this.moneda = 'USD',
    this.estado = EstadoPrestamo.activo,
    this.notas,
  });
}
