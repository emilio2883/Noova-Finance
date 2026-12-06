import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/strategy.dart';
import 'package:noova_finance/data/services/loan_calculator.dart';
import 'package:noova_finance/data/services/strategy_engine.dart';

void main() {
  Decimal d(String s) => Decimal.parse(s);
  int bps(String s) => d(s).shift(4).toBigInt().toInt();

  // Préstamo sintético calc 30/360: P=200000, 7.5%, cuota 1631.19, seguro 20.
  // Porción proyectada = todo el plan (sin pagos reales), liquida a los 240.
  Loan calcLoan() => Loan(
        principalBps: bps('200000.00'),
        diaPago: 1,
        baseAnual: 360,
        convencion: Convencion.conv30360,
        modo: ModoPrestamo.calc,
      )..fechaEmision = DateTime(2023, 1, 1);
  final conds = [
    ConditionSegment(
      loanId: 1,
      fechaInicio: DateTime(2023, 1, 1),
      tasaBps: 750,
      cuotaBps: bps('1631.19'),
      seguroBps: bps('20.00'),
      comisionBps: 0,
    ),
  ];

  group('Prueba 4 — estrategias sobre la porción proyectada', () {
    test('+300/mes ⇒ mesesAhorrados>0 e interesFuturoAhorrado>0', () {
      final strategy = Strategy(
        nombre: '+300/mes',
        tipo: TipoEstrategia.abonoMensual,
        paramsJson: '{"montoBps":3000000}', // $300.00
      );
      final cmp = StrategyEngine.compareStrategies(
        calcLoan(),
        conds,
        strategies: [strategy],
      );
      expect(cmp.resultados.length, 1);
      final r = cmp.resultados.first;
      expect(r.mesesAhorrados, greaterThan(0));
      expect(r.interesFuturoAhorrado > Decimal.zero, isTrue,
          reason: 'ahorro=${r.interesFuturoAhorrado}');
      expect(r.descripcion.isNotEmpty, isTrue);
      expect(r.esMejor, isTrue);
    });

    test('compareStrategies ordena por ahorro desc y marca la mejor', () {
      final s300 = Strategy(
        nombre: '+300',
        tipo: TipoEstrategia.abonoMensual,
        paramsJson: '{"montoBps":3000000}',
      );
      final s500 = Strategy(
        nombre: '+500',
        tipo: TipoEstrategia.abonoMensual,
        paramsJson: '{"montoBps":5000000}',
      );
      final cmp = StrategyEngine.compareStrategies(
        calcLoan(),
        conds,
        strategies: [s300, s500],
      );
      expect(cmp.resultados.length, 2);
      // ordenado desc
      expect(
        cmp.resultados[0].interesFuturoAhorrado >=
            cmp.resultados[1].interesFuturoAhorrado,
        isTrue,
      );
      expect(cmp.resultados.first.esMejor, isTrue);
      final r300 = cmp.resultados.firstWhere((r) => r.nombre == '+300');
      final r500 = cmp.resultados.firstWhere((r) => r.nombre == '+500');
      expect(r500.interesFuturoAhorrado > r300.interesFuturoAhorrado, isTrue);
    });

    test('metaFecha ⇒ requiredMonthlyExtra>0 y liquida ≤ meta', () {
      // 2038-01-01 = 180 meses desde 2023-01 (antes del cierre base de 240)
      final meta = DateTime(2038, 1, 1);
      final extra =
          StrategyEngine.requiredMonthlyExtra(calcLoan(), conds, meta);
      expect(extra > Decimal.zero, isTrue, reason: 'extra=$extra');
      final plan = LoanCalculator.build(calcLoan(), conds, extraMensual: extra);
      expect(plan.fechaLiquidacion, isNotNull);
      expect(plan.fechaLiquidacion!.isAfter(meta), isFalse);
    });

    test('estrategia metaFecha aplicada vía build liquida ≤ meta', () {
      final meta = DateTime(2038, 1, 1);
      final strategy = Strategy(
        nombre: 'Meta 2038',
        tipo: TipoEstrategia.metaFecha,
        paramsJson: '{"fecha":"2038-01-01"}',
      );
      final plan = LoanCalculator.build(calcLoan(), conds, strategy: strategy);
      expect(plan.fechaLiquidacion, isNotNull);
      expect(plan.fechaLiquidacion!.isAfter(meta), isFalse);
    });
  });
}
