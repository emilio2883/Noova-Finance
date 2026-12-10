import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/utils/decimal_utils.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/strategy.dart';
import 'package:noova_finance/data/services/equity_analyzer.dart';
import 'package:noova_finance/data/services/loan_calculator.dart';
import 'package:noova_finance/data/services/sale_analyzer.dart';
import 'package:noova_finance/data/services/strategy_engine.dart';

Decimal d(String s) => Decimal.parse(s);
int bps(String s) => DecimalUtils.toBps(d(s));

Loan saldoLoan() => Loan(
      nombre: 'Saldo actual',
      tipo: LoanType.hipotecarioVivienda,
      modoInicio: LoanStartMode.saldoActual,
      saldoActualBps: bps('340447.79'),
      fechaCorte: DateTime(2025, 3, 1),
      fechaProximoPago: DateTime(2025, 4, 1),
      diaPago: 1,
      baseAnual: 360,
      convencion: Convencion.conv30360,
      modo: ModoPrestamo.calc,
    );

List<ConditionSegment> saldoConds() => [
      ConditionSegment(
        loanId: 1,
        fechaInicio: DateTime(2025, 3, 1),
        tasaBps: 625,
        cuotaBps: bps('2009.94'),
        seguroBps: bps('24.17'),
        comisionBps: bps('8.56'),
      ),
    ];

void main() {
  group('Prueba 2 — saldo actual', () {
    test('438 pagos e interés futuro 523,962.66', () {
      final plan = LoanCalculator.build(saldoLoan(), saldoConds());
      expect(plan.liquidado, isTrue);
      expect(plan.rows.length, 438);
      expect((plan.interesTotal - d('523962.66')).abs() <= d('1.00'), isTrue,
          reason: 'interes=${plan.interesTotal}');
    });

    test('abono +300/mes: 291 pagos, ahorro 147 meses y 203,340.79', () {
      final plan = LoanCalculator.build(
        saldoLoan(),
        saldoConds(),
        extraMensual: d('300.00'),
      );
      expect(plan.rows.length, 291);
      expect((plan.interesTotal - d('320621.87')).abs() <= d('1.00'), isTrue,
          reason: 'interes=${plan.interesTotal}');
      final base = LoanCalculator.build(saldoLoan(), saldoConds());
      final ahorroMeses = base.rows.length - plan.rows.length;
      final ahorroInteres = base.interesTotal - plan.interesTotal;
      expect(ahorroMeses, 147);
      expect((ahorroInteres - d('203340.79')).abs() <= d('1.00'), isTrue,
          reason: 'ahorro=$ahorroInteres');
    });
  });

  group('Prueba 5 — equity', () {
    test('LTV inicial 89.65%; actual 83.04/equity/plusvalía', () {
      final r = EquityAnalyzer.analyze(EquityInputs(
        valorCompraBps: bps('385000.00'),
        avaluoBancoBps: bps('385000.00'),
        montoOriginalBps: bps('345150.00'),
        saldoActualBps: bps('340447.79'),
        valorMercadoActualBps: bps('410000.00'),
      ));
      expect(r.ltvInicialPct, d('89.65'));
      expect(r.ltvActualPct, d('83.04'));
      expect(r.equity, d('69552.21'));
      expect(r.plusvalia, d('25000.00'));
    });

    test('valor 360k y 340k (bajo el agua)', () {
      final a = EquityAnalyzer.analyze(EquityInputs(
        valorCompraBps: bps('385000.00'),
        avaluoBancoBps: bps('385000.00'),
        montoOriginalBps: bps('345150.00'),
        saldoActualBps: bps('340447.79'),
        valorMercadoActualBps: bps('360000.00'),
      ));
      expect(a.ltvActualPct, d('94.57'));
      expect(a.equity, d('19552.21'));
      final b = EquityAnalyzer.analyze(EquityInputs(
        valorCompraBps: bps('385000.00'),
        avaluoBancoBps: bps('385000.00'),
        montoOriginalBps: bps('345150.00'),
        saldoActualBps: bps('340447.79'),
        valorMercadoActualBps: bps('340000.00'),
      ));
      expect(b.ltvActualPct, d('100.13'));
      expect(b.equity, d('-447.79'));
      expect(b.alertas.join(' ').toLowerCase().contains('bajo el agua'), isTrue);
    });
  });

  group('Prueba 6 — venta', () {
    test('precio 385k: ITBI/anticipo/comisión/neto/efectivo', () {
      final r = SaleAnalyzer.analyze(SaleInput(
        precioVentaBps: bps('385000.00'),
        valorCatastralBps: bps('385000.00'),
        costoFiscalBps: bps('385000.00'),
        comisionPctBps: 500,
        itbmsPctBps: 700,
        gastosVentaBps: 0,
        saldoHipotecarioBps: bps('340447.79'),
      ));
      expect(r.itbi, d('7700.00'));
      expect(r.anticipoIsr, d('11550.00'));
      expect(r.ganancia, d('0.00'));
      expect(r.isrFinal, d('0.00'));
      expect(r.comisionTotal, d('20597.50'));
      expect(r.netoVendedor, d('16254.71'));
      expect(r.efectivoCierre, d('4704.71'));
    });

    test('precio 410k gana 3,065; ISR 306.50; neto 39,110.71', () {
      final r = SaleAnalyzer.analyze(SaleInput(
        precioVentaBps: bps('410000.00'),
        valorCatastralBps: bps('385000.00'),
        costoFiscalBps: bps('385000.00'),
        comisionPctBps: 500,
        itbmsPctBps: 700,
        saldoHipotecarioBps: bps('340447.79'),
      ));
      expect(r.itbi, d('8200.00'));
      expect(r.comisionTotal, d('21935.00'));
      expect(r.ganancia, d('3065.00'));
      expect(r.isr10, d('306.50'));
      expect(r.anticipoIsr, d('12300.00'));
      expect(r.excedente, d('11993.50'));
      expect(r.netoVendedor, d('39110.71'));
    });
  });

  group('Prueba 8 — estrategias', () {
    test('+300/mes y metaFecha generan ahorro', () {
      final s = Strategy(
        loanId: 1,
        nombre: '+300',
        tipo: TipoEstrategia.abonoMensual,
        paramsJson: jsonEncode({'montoBps': bps('300.00')}),
      );
      final cmp = StrategyEngine.compareStrategies(saldoLoan(), saldoConds(),
          strategies: [s]);
      final r = cmp.resultados.first;
      expect(r.mesesAhorrados, greaterThan(0));
      expect(r.interesFuturoAhorrado > Decimal.zero, isTrue);

      final meta = DateTime(2035, 1, 1);
      final extra =
          StrategyEngine.requiredMonthlyExtra(saldoLoan(), saldoConds(), meta);
      expect(extra > Decimal.zero, isTrue);
      final metaPlan = LoanCalculator.build(saldoLoan(), saldoConds(),
          extraMensual: extra);
      expect(metaPlan.fechaLiquidacion!.isAfter(meta), isFalse);
    });
  });

  group('Prueba 7 — tipo de préstamo', () {
    test('el enum se conserva en el modelo', () {
      final l = Loan(nombre: 'Auto', tipo: LoanType.autoNuevo);
      expect(l.tipo, LoanType.autoNuevo);
      expect(l.modoInicio, LoanStartMode.originacion);
      final otro = Loan(nombre: 'Otro', tipo: LoanType.otro);
      expect(otro.tipo, LoanType.otro);
    });
  });
}
