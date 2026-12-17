import 'package:flutter/widgets.dart';
import 'package:isar_community/isar.dart';

import '../../core/utils/i18n_lite.dart';

part 'loan.g.dart';

/// How the day-count between payments is measured for the interest formula.
enum Convencion { conv30360, actual360, actual365 }

/// Source of the per-period interest: the bank's real figure (`real`) or the
/// formula (`calc`).
enum ModoPrestamo { real, calc }

/// Loan lifecycle state.
enum EstadoPrestamo { activo, liquidado }

// ── Préstamos v2 ──────────────────────────────────────────────────────────
enum LoanType {
  hipotecarioVivienda,
  hipotecarioInversion,
  autoNuevo,
  autoUsado,
  personal,
  lineaCredito,
  educativo,
  comercial,
  leasing,
  otro,
}

enum LoanPurpose {
  compraVivienda,
  construccion,
  remodelacion,
  trasladoHipoteca,
  consolidacionDeuda,
  compraVehiculo,
  capitalTrabajo,
  otro,
}

enum LoanStartMode { originacion, saldoActual }

enum LoanStatus { activo, liquidado }

enum LoanConvention { conv30360, actual360, actual365 }

enum LoanCalculationMode { real, calculo }

enum LoanPaymentOrigin { manual, importado, recurrente }

enum CollateralType { inmueble, vehiculo, otro }

enum ValuationSource { avaluoBanco, mercado, portal, tasacion, propio }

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

  // ── Préstamos v2 (additive; legacy fields above remain valid) ───────────
  @Enumerated(EnumType.name)
  LoanType tipo = LoanType.otro;

  @Enumerated(EnumType.name)
  LoanPurpose? proposito;

  @Enumerated(EnumType.name)
  LoanStartMode modoInicio = LoanStartMode.originacion;

  @Enumerated(EnumType.name)
  LoanStatus loanStatus = LoanStatus.activo;

  /// Existing-loan mode: balance at cut-off and current conditions.
  int? saldoActualBps;
  DateTime? fechaCorte;
  int tasaActualBps = 0;
  int cuotaActualBps = 0;
  int seguroActualBps = 0;
  int comisionActualBps = 0;
  int feciActualBps = 0;
  DateTime? fechaProximoPago;
  int? plazoRestanteMeses;
  DateTime? fechaVencimiento;

  /// Common optional origin data.
  int? montoOriginalBps;
  DateTime? fechaPrimerPago;
  int? tasaOriginalBps;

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
    this.tipo = LoanType.otro,
    this.proposito,
    this.modoInicio = LoanStartMode.originacion,
    this.loanStatus = LoanStatus.activo,
    this.saldoActualBps,
    this.fechaCorte,
    this.tasaActualBps = 0,
    this.cuotaActualBps = 0,
    this.seguroActualBps = 0,
    this.comisionActualBps = 0,
    this.feciActualBps = 0,
    this.fechaProximoPago,
    this.plazoRestanteMeses,
    this.fechaVencimiento,
    this.montoOriginalBps,
    this.fechaPrimerPago,
    this.tasaOriginalBps,
    this.notas,
  });
}


String loanTypeLabel(BuildContext context, LoanType t) => switch (t) {
      LoanType.hipotecarioVivienda => tr(context, 'Hipotecario vivienda', 'Home mortgage'),
      LoanType.hipotecarioInversion => tr(context, 'Hipotecario inversión', 'Investment mortgage'),
      LoanType.autoNuevo => tr(context, 'Auto nuevo', 'New car'),
      LoanType.autoUsado => tr(context, 'Auto usado', 'Used car'),
      LoanType.personal => tr(context, 'Personal', 'Personal'),
      LoanType.lineaCredito => tr(context, 'Línea de crédito', 'Line of credit'),
      LoanType.educativo => tr(context, 'Educativo', 'Education'),
      LoanType.comercial => tr(context, 'Comercial', 'Commercial'),
      LoanType.leasing => tr(context, 'Leasing', 'Leasing'),
      LoanType.otro => tr(context, 'Otro', 'Other'),
    };


bool loanTypeRequiresCollateral(LoanType t) =>
    t == LoanType.hipotecarioVivienda ||
    t == LoanType.hipotecarioInversion ||
    t == LoanType.autoNuevo ||
    t == LoanType.autoUsado;
