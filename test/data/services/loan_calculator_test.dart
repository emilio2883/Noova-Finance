import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/services/loan_calculator.dart';

void main() {
  Decimal d(String s) => Decimal.parse(s);
  int bps(String s) => d(s).shift(4).toBigInt().toInt();

  LoanPayment pay(int y, int m, int day, String interes, String cuota) {
    return LoanPayment(
      fecha: DateTime(y, m, day),
      cuotaBps: bps(cuota),
      interesRealBps: bps(interes),
      feciBps: 0,
      seguroBps: bps('24.17'),
      comisionBps: bps('8.56'),
    );
  }

  // -------- Fixture: GG Plan de Pago v2 (26 intereses reales) --------
  final fixtureLoan = Loan(
    nombre: 'Préstamo Consumo GG',
    principalBps: bps('345150.00'),
    diaPago: 1,
    baseAnual: 360,
    convencion: Convencion.conv30360,
    modo: ModoPrestamo.real,
    ajusteInicialBps: bps('18.95'),
    feciBps: 0,
  )..fechaEmision = DateTime(2022, 11, 30);
  final fixtureConds = [
    ConditionSegment(
      loanId: 1,
      fechaInicio: DateTime(2022, 11, 30),
      fechaFin: DateTime(2023, 9, 30),
      tasaBps: 550,
      cuotaBps: bps('1903.55'),
      seguroBps: bps('24.17'),
      comisionBps: bps('8.56'),
    ),
    ConditionSegment(
      loanId: 1,
      fechaInicio: DateTime(2023, 10, 1),
      tasaBps: 625,
      cuotaBps: bps('2009.94'),
      seguroBps: bps('24.17'),
      comisionBps: bps('8.56'),
    ),
  ];
  final fixturePagos = [
    pay(2023, 1, 1, '1721.14', '1903.55'),
    pay(2023, 2, 1, '1581.30', '1903.55'),
    pay(2023, 3, 1, '1474.76', '1903.55'),
    pay(2023, 4, 1, '1630.91', '1903.55'),
    pay(2023, 5, 1, '1577.10', '1903.55'),
    pay(2023, 6, 1, '1628.43', '1903.55'),
    pay(2023, 7, 1, '1610.50', '1903.55'),
    pay(2023, 8, 1, '1847.60', '1903.55'),
    pay(2023, 9, 1, '1847.60', '1903.55'),
    pay(2023, 10, 1, '1847.29', '2009.94'),
    pay(2023, 11, 1, '1787.10', '2009.94'),
    pay(2023, 12, 1, '1786.20', '2009.94'),
    pay(2024, 1, 1, '1904.00', '2009.94'),
    pay(2024, 2, 1, '1784.70', '2009.94'),
    pay(2024, 3, 1, '1724.34', '2009.94'),
    pay(2024, 4, 1, '1841.71', '2009.94'),
    pay(2024, 5, 1, '1781.70', '2009.94'),
    pay(2024, 6, 1, '1840.16', '2009.94'),
    pay(2024, 7, 1, '1779.90', '2009.94'),
    pay(2024, 8, 1, '1838.30', '2009.94'),
    pay(2024, 9, 1, '1896.64', '2009.94'),
    pay(2024, 10, 1, '1718.54', '2009.94'),
    pay(2024, 11, 1, '1835.51', '2009.94'),
    pay(2024, 12, 1, '1834.89', '2009.94'),
    pay(2025, 1, 1, '1834.27', '2009.94'),
    pay(2025, 2, 1, '1774.20', '2009.94'),
  ];

  group('Prueba 1 — modo real cuadra con el banco al centavo (fixture)', () {
    test('pago 1/2/3 capital y saldo coinciden al centavo', () {
      final plan = LoanCalculator.build(
        fixtureLoan,
        fixtureConds,
        pagos: fixturePagos,
      );
      expect(plan.rows.length, greaterThanOrEqualTo(26));
      expect(plan.rows[0].capital, d('130.73'));
      expect(plan.rows[0].saldo, d('345019.27'));
      expect(plan.rows[1].capital, d('289.52'));
      expect(plan.rows[1].saldo, d('344729.75'));
      expect(plan.rows[2].capital, d('396.06'));
      expect(plan.rows[2].saldo, d('344333.69'));
    });

    test(
      'saldo tras 26 pagos reales = 340447.79 (tol <= 0.01, objetivo 0.0000)',
      () {
        final plan = LoanCalculator.build(
          fixtureLoan,
          fixtureConds,
          pagos: fixturePagos,
        );
        final diff = (plan.rows[25].saldo - d('340447.79')).abs();
        expect(diff <= d('0.01'), isTrue, reason: 'diff=$diff');
        expect(diff, d('0.00')); // objetivo 0.0000
      },
    );

    test(
      'primeras 26 filas son reales; Σinterés=45728.79 y Σcapital=4702.21',
      () {
        final plan = LoanCalculator.build(
          fixtureLoan,
          fixtureConds,
          pagos: fixturePagos,
        );
        final realRows = plan.rows.where((r) => r.real).take(26).toList();
        expect(realRows.length, 26);
        final sumInt = realRows.fold(Decimal.zero, (a, r) => a + r.interes);
        final sumCap = realRows.fold(Decimal.zero, (a, r) => a + r.capital);
        expect((sumInt - d('45728.79')).abs() <= d('0.01'), isTrue);
        expect((sumCap - d('4702.21')).abs() <= d('0.01'), isTrue);
      },
    );

    test(
      'ajusteInicial solo en el pago 1 real (totalPagado fila = cuota-ajuste)',
      () {
        final plan = LoanCalculator.build(
          fixtureLoan,
          fixtureConds,
          pagos: fixturePagos,
        );
        // p1: 1721.14 + 0 + 24.17 + 8.56 + 130.73 = 1884.60 = 1903.55 - 18.95
        expect(plan.rows[0].totalPagado, d('1884.60'));
        // p2: 1581.30 + 24.17 + 8.56 + 289.52 = 1903.55 (sin ajuste)
        expect(plan.rows[1].totalPagado, d('1903.55'));
      },
    );

    test('resolución de tramo por fecha: pago 9 (5.5%) vs pago 10 (6.25%)', () {
      final plan = LoanCalculator.build(
        fixtureLoan,
        fixtureConds,
        pagos: fixturePagos,
      );
      expect(plan.rows[8].tasa, d('0.055')); // 2023-09-01 → tramo 1
      expect(plan.rows[9].tasa, d('0.0625')); // 2023-10-01 → tramo 2
    });
  });

  // -------- Prueba 2: calc 30/360, identidad cerrada --------
  final calcLoan = Loan(
    principalBps: bps('200000.00'),
    diaPago: 1,
    baseAnual: 360,
    convencion: Convencion.conv30360,
    modo: ModoPrestamo.calc,
  )..fechaEmision = DateTime(2023, 1, 1);
  final calcConds = [
    ConditionSegment(
      loanId: 1,
      fechaInicio: DateTime(2023, 1, 1),
      tasaBps: 750,
      cuotaBps: bps('1631.19'),
      seguroBps: bps('20.00'),
      comisionBps: 0,
    ),
  ];

  group('Prueba 2 — calc 30/360 identidad cerrada', () {
    test('cierra en 240 pagos con saldo 0.00 y capital total 200000.00', () {
      final plan = LoanCalculator.build(calcLoan, calcConds);
      expect(plan.liquidado, isTrue);
      expect(plan.negAmort, isFalse);
      expect(plan.rows.length, 240);
      expect(plan.rows.last.saldo, d('0.00'));
      expect(plan.capitalTotal, d('200000.00'));
    });

    test(
      'interés total ≈ 186683.89 (y dentro de la tolerancia ≤1.00 de la spec)',
      () {
        final plan = LoanCalculator.build(calcLoan, calcConds);
        expect(
          (plan.interesTotal - d('186683.89')).abs() <= d('0.05'),
          isTrue,
          reason: 'interesTotal=${plan.interesTotal}',
        );
        // SC-002: tolerancia de interés ≤ 1.00 (respeta el objetivo de 186,684.74)
        expect((plan.interesTotal - d('186684.74')).abs() <= d('1.00'), isTrue);
      },
    );

    test('pago 1 = 1250.00 interés + 361.19 capital + 20.00 cargos', () {
      final plan = LoanCalculator.build(calcLoan, calcConds);
      final r0 = plan.rows.first;
      expect(r0.interes, d('1250.00'));
      expect(r0.capital, d('361.19'));
      expect(r0.seguro, d('20.00'));
      expect(r0.feci, d('0.00'));
      expect(r0.comision, d('0.00'));
      expect(r0.totalPagado, d('1631.19'));
      expect(r0.dias, 30); // conv30360 ⇒ días fijos 30
    });
  });

  // -------- Prueba 3: guarda de amortización negativa --------
  group('Prueba 3 — amortización negativa', () {
    test('cuota < interés ⇒ negAmort=true, sin bucle, respeta tope 1500', () {
      final loan = Loan(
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
          cuotaBps: bps('1000.00'), // interés p1 = 1250.00 > cuota
          seguroBps: 0,
        ),
      ];
      final plan = LoanCalculator.build(loan, conds);
      expect(plan.negAmort, isTrue);
      expect(plan.alcanzadoLimite1500, isFalse);
      expect(plan.rows.length, 1); // emite la fila del descuadre y corta
    });
  });

  // -------- Convención actual360: días reales --------
  group('Convención actual360', () {
    test('dias = fecha.diff(prev) y interés = saldo*tasa*dias/base', () {
      final loan = Loan(
        principalBps: bps('120000.00'),
        diaPago: 1,
        baseAnual: 360,
        convencion: Convencion.actual360,
        modo: ModoPrestamo.calc,
      )..fechaEmision = DateTime(2023, 1, 1);
      final conds = [
        ConditionSegment(
          loanId: 1,
          fechaInicio: DateTime(2023, 1, 1),
          tasaBps: 1200,
          cuotaBps: bps('20000.00'),
          seguroBps: 0,
        ),
      ];
      final plan = LoanCalculator.build(loan, conds);
      final r0 = plan.rows.first;
      expect(r0.fecha, DateTime(2023, 2, 1));
      expect(r0.dias, 31); // 2023-01-01 → 2023-02-01
      // 120000 * 0.12 * 31 / 360 = 1240.00
      expect(r0.interes, d('1240.00'));
    });
  });

  // -------- Abono extraordinario a capital --------
  group('Abono a capital', () {
    test(
      'sin cuotas reales: el abono se aplica en su fecha, no como 1er pago',
      () {
        final loan = Loan(
          principalBps: bps('10000.00'),
          diaPago: 1,
          baseAnual: 360,
          convencion: Convencion.conv30360,
          modo: ModoPrestamo.real,
        )..fechaEmision = DateTime(2024, 1, 1);
        final conds = [
          ConditionSegment(
            loanId: 1,
            fechaInicio: DateTime(2024, 1, 1),
            tasaBps: 0,
            cuotaBps: bps('1000.00'),
            seguroBps: 0,
          ),
        ];
        final payment = LoanPayment(
          loanId: 1,
          fecha: DateTime(2024, 2, 1),
          zAbonoCapitalBps: bps('2000.00'),
        );
        final plan = LoanCalculator.build(loan, conds, pagos: [payment]);
        // The abono is folded into the projected Feb row (issue Jan 1 → first
        // cuota Feb 1): normal cuota capital (1000) + abono (2000).
        expect(plan.rows.first.real, isFalse);
        expect(plan.rows.first.abonoCapital, d('2000.00'));
        expect(plan.rows.first.capital, d('3000.00'));
        expect(plan.rows.first.saldo, d('7000.00'));
        expect(plan.abonoCapitalTotal, d('2000.00'));
      },
    );

    test('abono en marzo conserva las cuotas de enero y febrero', () {
      final loan = Loan(
        principalBps: bps('200000.00'),
        diaPago: 1,
        baseAnual: 360,
        convencion: Convencion.conv30360,
        modo: ModoPrestamo.calc,
      )..fechaEmision = DateTime(2022, 12, 1);
      final conds = [
        ConditionSegment(
          loanId: 1,
          fechaInicio: DateTime(2022, 12, 1),
          tasaBps: 750,
          cuotaBps: bps('1631.19'),
          seguroBps: bps('20.00'),
        ),
      ];
      final baseline = LoanCalculator.build(loan, conds);
      final abono = LoanPayment(
        loanId: 1,
        fecha: DateTime(2023, 3, 1),
        zAbonoCapitalBps: bps('20000.00'),
      );
      final withAbono = LoanCalculator.build(loan, conds, pagos: [abono]);

      // January (row 0) and February (row 1) are identical to no-abono plan.
      expect(baseline.rows[0].fecha, DateTime(2023, 1, 1));
      expect(baseline.rows[1].fecha, DateTime(2023, 2, 1));
      expect(withAbono.rows[0].interes, baseline.rows[0].interes);
      expect(withAbono.rows[0].capital, baseline.rows[0].capital);
      expect(withAbono.rows[0].saldo, baseline.rows[0].saldo);
      expect(withAbono.rows[1].interes, baseline.rows[1].interes);
      expect(withAbono.rows[1].capital, baseline.rows[1].capital);
      expect(withAbono.rows[1].saldo, baseline.rows[1].saldo);
      // January/February carry no abono.
      expect(withAbono.rows[0].abonoCapital, Decimal.zero);
      expect(withAbono.rows[1].abonoCapital, Decimal.zero);

      // March (row 2) applies the abono, lowers the balance and, from there,
      // the loan pays off sooner (fewer rows / less total interest).
      expect(withAbono.rows[2].fecha, DateTime(2023, 3, 1));
      expect(withAbono.rows[2].abonoCapital, d('20000.00'));
      expect(withAbono.rows[2].saldo < baseline.rows[2].saldo, isTrue);
      expect(withAbono.rows.length < baseline.rows.length, isTrue);
      expect(withAbono.interesTotal < baseline.interesTotal, isTrue);
      expect(withAbono.abonoCapitalTotal, d('20000.00'));
    });
  });

  // -------- D5: modo real sin pagos ⇒ proyecta con calc --------
  group('D5 — modo real sin pagos reales', () {
    test('proyecta con calc desde la emisión (filas real=false)', () {
      final loan = Loan(
        principalBps: bps('200000.00'),
        diaPago: 1,
        baseAnual: 360,
        convencion: Convencion.conv30360,
        modo: ModoPrestamo.real,
      )..fechaEmision = DateTime(2023, 1, 1);
      final conds = [
        ConditionSegment(
          loanId: 1,
          fechaInicio: DateTime(2023, 1, 1),
          tasaBps: 750,
          cuotaBps: bps('1631.19'),
          seguroBps: bps('20.00'),
        ),
      ];
      final plan = LoanCalculator.build(loan, conds);
      expect(plan.rows.every((r) => !r.real), isTrue);
      expect(plan.rows.length, 240);
      expect(plan.liquidado, isTrue);
    });
  });
}
