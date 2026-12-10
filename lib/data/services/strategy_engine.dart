import 'dart:convert';
import 'dart:math' as math;

import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';
import '../models/condition_segment.dart';
import '../models/loan.dart';
import '../models/loan_payment.dart';
import '../models/strategy.dart';
import 'loan_calculator.dart';

/// Outcome of comparing a single payoff strategy against the baseline plan.
class StrategyResult {
  final String nombre;
  final DateTime? fechaLiquidacion;

  /// `nProy(base) − nProy(estrategia)`.
  final int mesesAhorrados;

  /// `Σinterés(proy base) − Σinterés(proy estrategia)`.
  final Decimal interesFuturoAhorrado;
  final Decimal totalPagado;
  final String descripcion;
  final bool esMejor;

  const StrategyResult({
    required this.nombre,
    required this.fechaLiquidacion,
    required this.mesesAhorrados,
    required this.interesFuturoAhorrado,
    required this.totalPagado,
    required this.descripcion,
    this.esMejor = false,
  });

  StrategyResult copyWith({bool? esMejor}) => StrategyResult(
        nombre: nombre,
        fechaLiquidacion: fechaLiquidacion,
        mesesAhorrados: mesesAhorrados,
        interesFuturoAhorrado: interesFuturoAhorrado,
        totalPagado: totalPagado,
        descripcion: descripcion,
        esMejor: esMejor ?? this.esMejor,
      );
}

/// Full comparison: one [StrategyResult] per candidate plus the best one.
class StrategyComparison {
  final List<StrategyResult> resultados;
  final StrategyResult? mejor;

  const StrategyComparison({required this.resultados, this.mejor});

  bool get hayResultados => resultados.isNotEmpty;
}

/// Resultado de una simulación de refinanciamiento (nueva tasa/plazo).
class RefinancePreview {
  final Decimal saldoActual;
  final Decimal cuotaNueva;
  final Decimal interesActualRestante;
  final Decimal interesNuevo;
  final int mesesActuales;
  final int mesesNuevos;
  final DateTime fechaNueva;

  const RefinancePreview({
    required this.saldoActual,
    required this.cuotaNueva,
    required this.interesActualRestante,
    required this.interesNuevo,
    required this.mesesActuales,
    required this.mesesNuevos,
    required this.fechaNueva,
  });
}

/// Strategy layer for Préstamos (feature 013).
///
/// Kinds supported in v1: `abonoMensual`, `cuotaPct`, `abonoAnual`,
/// `pagoUnico`, `metaFecha` (`refinanciar` is reserved and not implemented).
/// All comparisons run over the **projected portion** only: the real bank
/// payments stay fixed, so the savings reflect what the user can still change.
class StrategyEngine {
  /// Compares [strategies] against the current plan's projected portion.
  ///
  /// Each strategy is applied via [LoanCalculator.build] (extra capital added to
  /// the projected periods only). Results are sorted by
  /// [StrategyResult.interesFuturoAhorrado] descending and the first with a
  /// positive saving is flagged [StrategyResult.esMejor].
  static StrategyComparison compareStrategies(
    Loan loan,
    List<ConditionSegment> conds, {
    List<LoanPayment> pagos = const [],
    List<Strategy> strategies = const [],
    bool en = false,
  }) {
    final basePlan = LoanCalculator.build(loan, conds, pagos: pagos);
    final baseProj = basePlan.rows.where((r) => !r.real).toList();
    final baseInterest = baseProj.fold(Decimal.zero, (a, r) => a + r.interes);
    final baseN = baseProj.length;

    final results = <StrategyResult>[];
    for (final s in strategies) {
      final plan = LoanCalculator.build(loan, conds, pagos: pagos, strategy: s);
      final proj = plan.rows.where((r) => !r.real).toList();
      final projInterest = proj.fold(Decimal.zero, (a, r) => a + r.interes);
      final projN = proj.length;

      final ahorro = baseInterest - projInterest;
      final meses = baseN - projN;
      final provisional = StrategyResult(
        nombre: s.nombre,
        fechaLiquidacion: plan.fechaLiquidacion,
        mesesAhorrados: meses,
        interesFuturoAhorrado: ahorro,
        totalPagado: plan.totalPagadoAcum,
        descripcion: '',
      );
      final descripcion =
          _descripcion(loan, conds, s, provisional, pagos: pagos, en: en);
      results.add(StrategyResult(
        nombre: s.nombre,
        fechaLiquidacion: plan.fechaLiquidacion,
        mesesAhorrados: meses,
        interesFuturoAhorrado: ahorro,
        totalPagado: plan.totalPagadoAcum,
        descripcion: descripcion,
      ));
    }

    results.sort(
        (a, b) => b.interesFuturoAhorrado.compareTo(a.interesFuturoAhorrado));

    StrategyResult? mejor;
    for (var i = 0; i < results.length; i++) {
      if (results[i].interesFuturoAhorrado > Decimal.zero) {
        results[i] = results[i].copyWith(esMejor: true);
        mejor = results[i];
        break;
      }
    }

    return StrategyComparison(resultados: results, mejor: mejor);
  }

  /// Smallest monthly extra that pays off the projected portion on/before
  /// [meta]. Delegates to the calculator's binary search (D7).
  static Decimal requiredMonthlyExtra(
    Loan loan,
    List<ConditionSegment> conds,
    DateTime meta, {
    List<LoanPayment> pagos = const [],
  }) =>
      LoanCalculator.requiredMonthlyExtra(loan, conds, meta, pagos: pagos);


  /// Simula refinanciar el saldo actual a una nueva tasa y plazo (meses).
  static RefinancePreview? refinancePreview(
    Loan loan,
    List<ConditionSegment> conds, {
    List<LoanPayment> pagos = const [],
    required int nuevaTasaBps,
    required int plazoMeses,
  }) {
    final base = LoanCalculator.build(loan, conds, pagos: pagos);
    final saldo = base.saldoHoy;
    if (saldo <= Decimal.zero || plazoMeses <= 0) return null;

    final now = DateTime.now();
    final p = saldo.toDouble();
    final r = (nuevaTasaBps / 10000.0) / 12.0;
    final cuota = r <= 0
        ? p / plazoMeses
        : p * r / (1 - math.pow(1 + r, -plazoMeses));

    final seg = conds.isEmpty
        ? null
        : conds.reduce((a, b) => b.fechaInicio.isAfter(a.fechaInicio) ? b : a);
    final newLoan = Loan(
      nombre: 'refi',
      principalBps: DecimalUtils.toBps(saldo),
      saldoInicialBps: DecimalUtils.toBps(saldo),
      diaPago: loan.diaPago,
      baseAnual: loan.baseAnual,
      convencion: loan.convencion,
      modo: ModoPrestamo.calc,
      fechaCulminacion: DateTime(now.year, now.month + plazoMeses, now.day),
    )..fechaEmision = now;
    final newSeg = ConditionSegment(
      fechaInicio: now,
      tasaBps: nuevaTasaBps,
      cuotaBps: DecimalUtils.toBps(Decimal.parse(cuota.toStringAsFixed(2))),
      seguroBps: seg?.seguroBps ?? 0,
      comisionBps: seg?.comisionBps ?? 0,
      feciBps: seg?.feciBps ?? 0,
    );
    final plan = LoanCalculator.build(newLoan, [newSeg]);
    final today = DateTime.now();
    final curRestante = base.rows
        .where((x) => !x.real && x.fecha.isAfter(today))
        .fold(Decimal.zero, (a, x) => a + x.interes);
    final nuevoInteres =
        plan.rows.fold(Decimal.zero, (a, x) => a + x.interes);
    final curMeses =
        base.rows.where((x) => !x.real && x.fecha.isAfter(today)).length;
    return RefinancePreview(
      saldoActual: saldo,
      cuotaNueva: DecimalUtils.fromBps(newSeg.cuotaBps),
      interesActualRestante: curRestante,
      interesNuevo: nuevoInteres,
      mesesActuales: curMeses,
      mesesNuevos: plan.rows.length,
      fechaNueva: now.add(Duration(days: 30 * plazoMeses)),
    );
  }

  /// Auto-generated, sensible strategies to show as starting points. The user
  /// can save/modify any of them. All figures are computed by the calculator.
  static List<Strategy> suggestedStrategies(
      Loan loan, List<ConditionSegment> conds, {bool en = false}) {
    final cuotaBps = conds.isEmpty
        ? 0
        : conds
            .reduce((a, b) => b.fechaInicio.isAfter(a.fechaInicio) ? b : a)
            .cuotaBps;
    final saldo = DecimalUtils.toBps(LoanCalculator.startingBalance(loan));
    final now = DateTime.now();
    final out = <Strategy>[];
    String m0(int bpsVal) => (bpsVal / 10000).toStringAsFixed(0);

    for (final pct in [5, 10, 20]) {
      final monto = (cuotaBps * pct / 100).round();
      if (monto <= 0) continue;
      out.add(Strategy(
        loanId: loan.id,
        nombre: en
            ? 'Extra +\$${m0(monto)}/mo'
            : 'Abono +\$${m0(monto)}/mes',
        tipo: TipoEstrategia.abonoMensual,
        paramsJson: jsonEncode({'montoBps': monto}),
      ));
    }
    for (final pct in [10, 25]) {
      out.add(Strategy(
        loanId: loan.id,
        nombre: en ? 'Pay $pct% of installment' : 'Abonar $pct% de la cuota',
        tipo: TipoEstrategia.cuotaPct,
        paramsJson: jsonEncode({'pctBps': pct * 100}),
      ));
    }
    final one = (saldo * 10 / 100).round();
    if (one > 0) {
      final d = DateTime(now.year, now.month + 3, now.day);
      out.add(Strategy(
        loanId: loan.id,
        nombre: en ? 'One-time payment 10% of balance' : 'Pago único 10% del saldo',
        tipo: TipoEstrategia.pagoUnico,
        paramsJson: jsonEncode({
          'montoBps': one,
          'fecha':
              '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
        }),
      ));
    }
    final meta = DateTime(now.year + 2, now.month, now.day);
    out.add(Strategy(
      loanId: loan.id,
      nombre: en ? 'Pay off in 2 years' : 'Liquidar en 2 años',
      tipo: TipoEstrategia.metaFecha,
      paramsJson: jsonEncode({
        'fecha':
            '${meta.year.toString().padLeft(4, '0')}-${meta.month.toString().padLeft(2, '0')}-${meta.day.toString().padLeft(2, '0')}',
      }),
    ));
    return out;
  }

  // ---------------------------------------------------------------------------
  // Descriptions (Spanish)
  // ---------------------------------------------------------------------------

  static String _descripcion(
    Loan loan,
    List<ConditionSegment> conds,
    Strategy s,
    StrategyResult r, {
    List<LoanPayment> pagos = const [],
    bool en = false,
  }) {
    final p = _params(s.paramsJson);
    final tiempo = _tiempo(r.mesesAhorrados, en: en);
    final ahorro = _money(r.interesFuturoAhorrado);
    switch (s.tipo) {
      case TipoEstrategia.abonoMensual:
        final monto = _money(_fromBps(_asInt(p['montoBps'])));
        if (en) {
          return 'Paying $monto/month brings payoff $tiempo earlier and saves '
              '$ahorro in future interest.';
        }
        return 'Abonar $monto/mes adelanta la liquidación $tiempo y ahorra '
            '$ahorro de intereses futuros.';
      case TipoEstrategia.cuotaPct:
        final pctBps = _asInt(p['pctBps']);
        final pctStr = pctBps != null
            ? '${_trim(DecimalUtils.fromBps(pctBps))}%'
            : '${_asInt(p['pct']) ?? 0}%';
        if (en) {
          return 'Paying $pctStr of the installment each month brings payoff '
              '$tiempo earlier and saves $ahorro in future interest.';
        }
        return 'Abonar $pctStr de la cuota cada mes adelanta la liquidación '
            '$tiempo y ahorra $ahorro de intereses futuros.';
      case TipoEstrategia.abonoAnual:
        final monto = _money(_fromBps(_asInt(p['montoBps'])));
        final mes = _asInt(p['mes']) ?? 0;
        if (en) {
          return 'Paying $monto once a year (month $mes) brings payoff $tiempo '
              'earlier and saves $ahorro in future interest.';
        }
        return 'Abonar $monto una vez al año (mes $mes) adelanta la liquidación '
            '$tiempo y ahorra $ahorro de intereses futuros.';
      case TipoEstrategia.pagoUnico:
        final monto = _money(_fromBps(_asInt(p['montoBps'])));
        if (en) {
          return 'A one-time payment of $monto brings payoff $tiempo earlier '
              'and saves $ahorro in future interest.';
        }
        return 'Un pago único de $monto adelanta la liquidación $tiempo y '
            'ahorra $ahorro de intereses futuros.';
      case TipoEstrategia.metaFecha:
        final meta = DateTime.tryParse('${p['fecha']}');
        if (meta == null) {
          return en ? 'Target payoff date.' : 'Meta de liquidación por fecha.';
        }
        final extra = requiredMonthlyExtra(loan, conds, meta, pagos: pagos);
        if (en) {
          return 'To pay off by ${_fecha(r.fechaLiquidacion ?? meta)} you must '
              'pay ${_money(extra)}/month.';
        }
        return 'Para liquidar el ${_fecha(r.fechaLiquidacion ?? meta)} hay que '
            'abonar ${_money(extra)}/mes.';
      case TipoEstrategia.refinanciar:
        return en
            ? 'Refinancing is not available in this version.'
            : 'Refinanciar no está disponible en esta versión.';
    }
  }

  static String _tiempo(int meses, {bool en = false}) {
    if (meses <= 0) return en ? '0 months' : '0 meses';
    if (meses == 1) return en ? '1 month' : '1 mes';
    return en ? '$meses months' : '$meses meses';
  }

  static String _money(Decimal v) => '\$${v.toStringAsFixed(2)}';

  static String _fecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String _trim(Decimal v) {
    final s = v.toStringAsFixed(2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  static Decimal _fromBps(int? bps) => DecimalUtils.fromBps(bps ?? 0);

  static Map<String, dynamic> _params(String json) {
    final s = json.trim();
    if (s.isEmpty) return const {};
    try {
      final decoded = jsonDecode(s);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return decoded.map((k, v) => MapEntry('$k', v));
    } catch (_) {
      // ignore malformed params
    }
    return const {};
  }

  static int? _asInt(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v');
  }
}
