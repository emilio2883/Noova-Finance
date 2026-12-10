import 'dart:math' as math;

import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';
import '../models/retirement_scenario.dart';

class RetirementInputs {
  final int edadActual;
  final int edadRetiro;
  final int ingresoMensualBps;
  final int ahorroActualBps;
  final int aporteMensualBps;
  final int rendimientoBps;
  final int comisionBps;
  final int inflacionBps;
  final int ingresoDeseadoBps;
  final int tasaRetiroBps;

  const RetirementInputs({
    required this.edadActual,
    required this.edadRetiro,
    required this.ingresoMensualBps,
    required this.ahorroActualBps,
    required this.aporteMensualBps,
    required this.rendimientoBps,
    required this.comisionBps,
    required this.inflacionBps,
    required this.ingresoDeseadoBps,
    required this.tasaRetiroBps,
  });
}

class ScenarioResult {
  final RetirementScenarioName nombre;
  final int rendimientoBps;
  final Decimal capitalProyectado;
  final Decimal brecha;
  final Decimal aporteRequerido;
  final Decimal ingresoEstimado;
  final Decimal replacement;
  final int readiness;

  const ScenarioResult({
    required this.nombre,
    required this.rendimientoBps,
    required this.capitalProyectado,
    required this.brecha,
    required this.aporteRequerido,
    required this.ingresoEstimado,
    required this.replacement,
    required this.readiness,
  });
}

class RetirementResult {
  final bool valid;
  final String? error;
  final Decimal capitalProyectado;
  final Decimal capitalNecesario;
  final Decimal brecha;
  final Decimal aporteRequerido;
  final Decimal ingresoEstimado;
  final Decimal replacement; // percent, e.g. 34.84
  final Decimal retornoReal; // percent, e.g. 2.86
  final Decimal ahorroFiscal;
  final int readiness; // 0..100
  final List<ScenarioResult> escenarios;
  final Decimal? requiredIfWait5;
  final Decimal? capitalIfWait5;

  const RetirementResult({
    required this.valid,
    this.error,
    required this.capitalProyectado,
    required this.capitalNecesario,
    required this.brecha,
    required this.aporteRequerido,
    required this.ingresoEstimado,
    required this.replacement,
    required this.retornoReal,
    required this.ahorroFiscal,
    required this.readiness,
    required this.escenarios,
    this.requiredIfWait5,
    this.capitalIfWait5,
  });

  factory RetirementResult.invalid(String message) => RetirementResult(
        valid: false,
        error: message,
        capitalProyectado: Decimal.zero,
        capitalNecesario: Decimal.zero,
        brecha: Decimal.zero,
        aporteRequerido: Decimal.zero,
        ingresoEstimado: Decimal.zero,
        replacement: Decimal.zero,
        retornoReal: Decimal.zero,
        ahorroFiscal: Decimal.zero,
        readiness: 0,
        escenarios: const [],
      );
}

/// Private-retirement projection engine. Money stays in Decimal; the only
/// `double` use is `math.pow` over RATES, then converted back to Decimal.
class RetirementCalculator {
  const RetirementCalculator._();

  static final Decimal _one = Decimal.one;
  static final Decimal _hundred = Decimal.fromInt(100);

  static Decimal _pct(int bps) => Decimal.fromInt(bps).shift(-2); // 650 -> 6.50
  static Decimal _money(int bps) => DecimalUtils.fromBps(bps);
  static Decimal _q(Decimal v) => v.round(scale: 2);
  static Decimal _div(Decimal a, Decimal b, {int scale = 10}) =>
      (a / b).toDecimal(scaleOnInfinitePrecision: scale);

  static RetirementResult calculate(RetirementInputs i) {
    if (i.tasaRetiroBps <= 0) {
      return RetirementResult.invalid('La tasa de retiro debe ser mayor que 0.');
    }
    if (i.edadRetiro <= i.edadActual) {
      return RetirementResult.invalid(
          'La edad de retiro debe ser mayor que la edad actual.');
    }
    if (i.ingresoDeseadoBps <= 0) {
      return RetirementResult.invalid(
          'El ingreso deseado debe ser mayor que 0.');
    }

    final core = _core(i, i.rendimientoBps);
    final escenarios = <ScenarioResult>[];
    for (final entry in const [
      (RetirementScenarioName.conservador, 450),
      (RetirementScenarioName.base, -1),
      (RetirementScenarioName.optimista, 850),
    ]) {
      final rate = entry.$2 < 0 ? i.rendimientoBps : entry.$2;
      final c = _core(i, rate);
      escenarios.add(ScenarioResult(
        nombre: entry.$1,
        rendimientoBps: rate,
        capitalProyectado: c.capitalProyectado,
        brecha: c.brecha,
        aporteRequerido: c.aporteRequerido,
        ingresoEstimado: c.ingresoEstimado,
        replacement: c.replacement,
        readiness: c.readiness,
      ));
    }

    final waitAge = i.edadActual + 5;
    Decimal? requiredIfWait5;
    Decimal? capitalIfWait5;
    if (i.edadRetiro > waitAge) {
      final wait = _core(
        RetirementInputs(
          edadActual: waitAge,
          edadRetiro: i.edadRetiro,
          ingresoMensualBps: i.ingresoMensualBps,
          ahorroActualBps: i.ahorroActualBps,
          aporteMensualBps: i.aporteMensualBps,
          rendimientoBps: i.rendimientoBps,
          comisionBps: i.comisionBps,
          inflacionBps: i.inflacionBps,
          ingresoDeseadoBps: i.ingresoDeseadoBps,
          tasaRetiroBps: i.tasaRetiroBps,
        ),
        i.rendimientoBps,
      );
      requiredIfWait5 = wait.aporteRequerido;
      capitalIfWait5 = wait.capitalProyectado;
    }

    return RetirementResult(
      valid: true,
      capitalProyectado: core.capitalProyectado,
      capitalNecesario: core.capitalNecesario,
      brecha: core.brecha,
      aporteRequerido: core.aporteRequerido,
      ingresoEstimado: core.ingresoEstimado,
      replacement: core.replacement,
      retornoReal: core.retornoReal,
      ahorroFiscal: _taxSaving(i),
      readiness: core.readiness,
      escenarios: escenarios,
      requiredIfWait5: requiredIfWait5,
      capitalIfWait5: capitalIfWait5,
    );
  }

  static _Core _core(RetirementInputs i, int nominalBps) {
    final p0 = _money(i.ahorroActualBps);
    final pmt = _money(i.aporteMensualBps);
    final nominal = _div(_pct(nominalBps), _hundred, scale: 12);
    final fee = _div(_pct(i.comisionBps), _hundred, scale: 12);
    final inflation = _div(_pct(i.inflacionBps), _hundred, scale: 12);
    final retiro = _div(_pct(i.tasaRetiroBps), _hundred, scale: 12);
    final desired = _money(i.ingresoDeseadoBps);

    final net = (_one + nominal) * (_one - fee) - _one;
    final real = _div(_one + net, _one + inflation, scale: 12) - _one;
    final rm = Decimal.parse(
        (math.pow((_one + real).toDouble(), 1 / 12) - 1).toStringAsFixed(12));

    final n = (i.edadRetiro - i.edadActual) * 12;
    final growth = rm == Decimal.zero
        ? _one
        : Decimal.parse(
            math.pow((_one + rm).toDouble(), n).toStringAsFixed(12));

    final Decimal fv;
    if (rm == Decimal.zero) {
      fv = p0 + pmt * Decimal.fromInt(n);
    } else {
      final annuity = _div(growth - _one, rm, scale: 12);
      fv = p0 * growth + pmt * annuity;
    }

    final need = _q(_div(desired * Decimal.fromInt(12), retiro, scale: 8));
    final gap = need > fv ? need - fv : Decimal.zero;

    final Decimal required;
    if (rm == Decimal.zero) {
      required = _q(_div(need - p0, Decimal.fromInt(n), scale: 8));
    } else {
      final num = (need - p0 * growth) * rm;
      required = _q(_div(num, growth - _one, scale: 10));
    }
    final requiredClamped = required > Decimal.zero ? required : Decimal.zero;
    final income = _q(_div(fv * retiro, Decimal.fromInt(12), scale: 8));
    final incomeActual = _money(i.ingresoMensualBps);
    final replacement = incomeActual == Decimal.zero
        ? Decimal.zero
        : _q(_div(income, incomeActual, scale: 8) * _hundred);
    final readiness = need == Decimal.zero
        ? 0
        : (_div(fv, need, scale: 8) * _hundred)
            .round(scale: 0)
            .toBigInt()
            .toInt()
            .clamp(0, 100);

    return _Core(
      capitalProyectado: _q(fv),
      capitalNecesario: need,
      brecha: _q(gap),
      aporteRequerido: requiredClamped,
      ingresoEstimado: income,
      replacement: replacement,
      retornoReal: _q(real * _hundred),
      readiness: readiness,
    );
  }

  static Decimal _taxSaving(RetirementInputs i) {
    final annualContribution = _money(i.aporteMensualBps) * Decimal.fromInt(12);
    final annualIncome = _money(i.ingresoMensualBps) * Decimal.fromInt(12);
    var deduccion = annualContribution;
    final tenPct = annualIncome * Decimal.parse('0.10');
    if (deduccion > tenPct) deduccion = tenPct;
    final cap = Decimal.fromInt(15000);
    if (deduccion > cap) deduccion = cap;

    final marginal = annualIncome <= Decimal.fromInt(11000)
        ? Decimal.zero
        : annualIncome <= Decimal.fromInt(50000)
            ? Decimal.parse('0.15')
            : Decimal.parse('0.25');
    return _q(deduccion * marginal);
  }

  /// Projected capital at the end of each year (for the fan chart).
  static List<Decimal> projectionSeries(RetirementInputs i, int nominalBps) {
    final p0 = _money(i.ahorroActualBps);
    final pmt = _money(i.aporteMensualBps);
    final nominal = _div(_pct(nominalBps), _hundred, scale: 12);
    final fee = _div(_pct(i.comisionBps), _hundred, scale: 12);
    final inflation = _div(_pct(i.inflacionBps), _hundred, scale: 12);
    final net = (_one + nominal) * (_one - fee) - _one;
    final real = _div(_one + net, _one + inflation, scale: 12) - _one;
    final rm = Decimal.parse(
        (math.pow((_one + real).toDouble(), 1 / 12) - 1).toStringAsFixed(12));
    final years = (i.edadRetiro - i.edadActual).clamp(1, 100);
    final out = <Decimal>[];
    for (var y = 0; y <= years; y++) {
      final n = y * 12;
      if (rm == Decimal.zero) {
        out.add(_q(p0 + pmt * Decimal.fromInt(n)));
      } else {
        final growth = Decimal.parse(
            math.pow((_one + rm).toDouble(), n).toStringAsFixed(12));
        final annuity = _div(growth - _one, rm, scale: 12);
        out.add(_q(p0 * growth + pmt * annuity));
      }
    }
    return out;
  }
}

class _Core {
  final Decimal capitalProyectado;
  final Decimal capitalNecesario;
  final Decimal brecha;
  final Decimal aporteRequerido;
  final Decimal ingresoEstimado;
  final Decimal replacement;
  final Decimal retornoReal;
  final int readiness;
  const _Core({
    required this.capitalProyectado,
    required this.capitalNecesario,
    required this.brecha,
    required this.aporteRequerido,
    required this.ingresoEstimado,
    required this.replacement,
    required this.retornoReal,
    required this.readiness,
  });
}
