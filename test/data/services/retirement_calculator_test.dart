import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/retirement_scenario.dart';
import 'package:noova_finance/data/services/retirement_calculator.dart';

RetirementInputs base({int edad = 35, int feeBps = 100, int rend = 650}) =>
    RetirementInputs(
      edadActual: edad,
      edadRetiro: 65,
      ingresoMensualBps: 2500 * 10000,
      ahorroActualBps: 15000 * 10000,
      aporteMensualBps: 400 * 10000,
      rendimientoBps: rend,
      comisionBps: feeBps,
      inflacionBps: 250,
      ingresoDeseadoBps: 1750 * 10000,
      tasaRetiroBps: 400,
    );

void expectMoney(Decimal actual, String expected) {
  final exp = Decimal.parse(expected);
  final diff = (actual - exp).abs();
  expect(diff <= Decimal.parse('0.02'), true,
      reason: 'actual=$actual expected=$expected');
}

void main() {
  test('base case exact (±0.02 USD)', () {
    final r = RetirementCalculator.calculate(base());
    expect(r.valid, true);
    expectMoney(r.capitalProyectado, '261280.14');
    expectMoney(r.capitalNecesario, '525000.00');
    expectMoney(r.brecha, '263719.86');
    expectMoney(r.aporteRequerido, '866.16');
    expectMoney(r.ingresoEstimado, '870.93');
    expectMoney(r.replacement, '34.84');
    expect(r.readiness, 50);
    expectMoney(r.retornoReal, '2.86');
    expectMoney(r.ahorroFiscal, '450.00');
  });

  test('cost of waiting 5 years (age 40): 204,526.14 / 1,136.11', () {
    final r = RetirementCalculator.calculate(base(edad: 40));
    expectMoney(r.capitalProyectado, '204526.14');
    expectMoney(r.aporteRequerido, '1136.11');
    expect(r.readiness, 39);
  });

  test('guards: invalid retirement rate, ages and desired income', () {
    final zeroRate = RetirementCalculator.calculate(RetirementInputs(
      edadActual: 35,
      edadRetiro: 65,
      ingresoMensualBps: 2500 * 10000,
      ahorroActualBps: 15000 * 10000,
      aporteMensualBps: 400 * 10000,
      rendimientoBps: 650,
      comisionBps: 100,
      inflacionBps: 250,
      ingresoDeseadoBps: 1750 * 10000,
      tasaRetiroBps: 0,
    ));
    expect(zeroRate.valid, false);
    expect(zeroRate.error, isNotNull);

    final badAges = RetirementCalculator.calculate(RetirementInputs(
      edadActual: 65,
      edadRetiro: 60,
      ingresoMensualBps: 1,
      ahorroActualBps: 1,
      aporteMensualBps: 1,
      rendimientoBps: 650,
      comisionBps: 100,
      inflacionBps: 250,
      ingresoDeseadoBps: 100,
      tasaRetiroBps: 400,
    ));
    expect(badAges.valid, false);

    final noDesired = RetirementCalculator.calculate(RetirementInputs(
      edadActual: 35,
      edadRetiro: 65,
      ingresoMensualBps: 2500 * 10000,
      ahorroActualBps: 0,
      aporteMensualBps: 0,
      rendimientoBps: 650,
      comisionBps: 100,
      inflacionBps: 250,
      ingresoDeseadoBps: 0,
      tasaRetiroBps: 400,
    ));
    expect(noDesired.valid, false);
  });

  test('rm == 0 guard does not divide by zero', () {
    // nominal 2%, fee 2%, inflation 0 => net 0, real 0, rm 0.
    final r = RetirementCalculator.calculate(RetirementInputs(
      edadActual: 35,
      edadRetiro: 40,
      ingresoMensualBps: 2500 * 10000,
      ahorroActualBps: 10000 * 10000,
      aporteMensualBps: 100 * 10000,
      rendimientoBps: 0,
      comisionBps: 0,
      inflacionBps: 0,
      ingresoDeseadoBps: 1000 * 10000,
      tasaRetiroBps: 400,
    ));
    expect(r.valid, true);
    // FV = P0 + PMT*n = 10,000 + 100*60 = 16,000
    expectMoney(r.capitalProyectado, '16000.00');
  });

  test('tax savings brackets', () {
    final a = RetirementCalculator.calculate(RetirementInputs(
      edadActual: 35, edadRetiro: 65, ingresoMensualBps: 2500 * 10000,
      ahorroActualBps: 0, aporteMensualBps: 400 * 10000, rendimientoBps: 650,
      comisionBps: 100, inflacionBps: 250, ingresoDeseadoBps: 1750 * 10000,
      tasaRetiroBps: 400,
    ));
    expectMoney(a.ahorroFiscal, '450.00');

    final b = RetirementCalculator.calculate(RetirementInputs(
      edadActual: 35, edadRetiro: 65, ingresoMensualBps: 5000 * 10000,
      ahorroActualBps: 0, aporteMensualBps: 1000 * 10000, rendimientoBps: 650,
      comisionBps: 100, inflacionBps: 250, ingresoDeseadoBps: 1750 * 10000,
      tasaRetiroBps: 400,
    ));
    expectMoney(b.ahorroFiscal, '1500.00');
  });

  test('scenarios: conservative < base < optimistic', () {
    final r = RetirementCalculator.calculate(base());
    final cons = r.escenarios
        .firstWhere((s) => s.nombre == RetirementScenarioName.conservador);
    final b = r.escenarios
        .firstWhere((s) => s.nombre == RetirementScenarioName.base);
    final opt = r.escenarios
        .firstWhere((s) => s.nombre == RetirementScenarioName.optimista);
    expect(cons.capitalProyectado < b.capitalProyectado, true);
    expect(b.capitalProyectado < opt.capitalProyectado, true);
  });

  test('fee increases reduce projected capital', () {
    final low = RetirementCalculator.calculate(base(feeBps: 100));
    final high = RetirementCalculator.calculate(base(feeBps: 200));
    expect(high.capitalProyectado < low.capitalProyectado, true);
  });
}
