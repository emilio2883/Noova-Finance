import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/utils/decimal_utils.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/features/loans/loans_providers.dart';

int bps(String s) => DecimalUtils.toBps(Decimal.parse(s));
Decimal dec(String s) => DecimalUtils.fromBps(bps(s));

void main() {
  final conds = [
    ConditionSegment(
      loanId: 1,
      fechaInicio: DateTime(2022, 12, 1),
      tasaBps: 750,
      cuotaBps: bps('1631.19'),
      seguroBps: bps('20.00'),
    ),
  ];

  Loan saldoActualLoan() =>
      Loan(
          nombre: 'L',
          principalBps: bps('200000.00'),
          diaPago: 1,
          baseAnual: 360,
          convencion: Convencion.conv30360,
          modo: ModoPrestamo.calc,
          modoInicio: LoanStartMode.saldoActual,
          saldoActualBps: bps('200000.00'),
        )
        ..id = 1
        ..fechaEmision = DateTime(2022, 12, 1)
        ..fechaCorte = DateTime(2022, 12, 1);

  test('saldo actual: un abono pasado reduce el saldo y sube el % pagado', () {
    final loan = saldoActualLoan();
    final base = LoanListEntry.from(loan, conds, const []);
    expect(base.saldoActual, dec('200000.00'));
    expect(base.pctPagadoInt, 0);

    final past = DateTime.now().subtract(const Duration(days: 30));
    final abono = LoanPayment(
      loanId: 1,
      fecha: past,
      zAbonoCapitalBps: bps('20000.00'),
    );
    final withAbono = LoanListEntry.from(loan, conds, [abono]);
    expect(withAbono.saldoActual, dec('180000.00'));
    expect(withAbono.pctPagadoInt, 10);
  });

  test('saldo actual: un abono futuro no altera el saldo actual', () {
    final loan = saldoActualLoan();
    final future = DateTime.now().add(const Duration(days: 30));
    final abono = LoanPayment(
      loanId: 1,
      fecha: future,
      zAbonoCapitalBps: bps('20000.00'),
    );
    final entry = LoanListEntry.from(loan, conds, [abono]);
    expect(entry.saldoActual, dec('200000.00'));
    expect(entry.pctPagadoInt, 0);
  });

  test('originación: el abono reduce el saldo actual (plan.saldoHoy)', () {
    final loan =
        Loan(
            nombre: 'O',
            principalBps: bps('200000.00'),
            diaPago: 1,
            baseAnual: 360,
            convencion: Convencion.conv30360,
            modo: ModoPrestamo.calc,
          )
          ..id = 1
          ..fechaEmision = DateTime(2022, 12, 1);
    final base = LoanListEntry.from(loan, conds, const []);
    final past = DateTime.now().subtract(const Duration(days: 30));
    final abono = LoanPayment(
      loanId: 1,
      fecha: past,
      zAbonoCapitalBps: bps('20000.00'),
    );
    final withAbono = LoanListEntry.from(loan, conds, [abono]);
    expect(withAbono.saldoActual < base.saldoActual, isTrue);
    expect(withAbono.pctPagadoInt > base.pctPagadoInt, isTrue);
  });

  test(
    'originación: un abono de HOY (entre cuotas) ya reduce el saldo actual',
    () {
      final loan =
          Loan(
              nombre: 'O',
              principalBps: bps('200000.00'),
              diaPago: 1,
              baseAnual: 360,
              convencion: Convencion.conv30360,
              modo: ModoPrestamo.calc,
            )
            ..id = 1
            ..fechaEmision = DateTime(2022, 12, 1);
      final base = LoanListEntry.from(loan, conds, const []);
      // Dated "today" (mid-month, before the next cuota): the schedule folds it
      // into the next (future) cuota, but the CURRENT balance must drop now.
      final abono = LoanPayment(
        loanId: 1,
        fecha: DateTime.now(),
        zAbonoCapitalBps: bps('20000.00'),
      );
      final withAbono = LoanListEntry.from(loan, conds, [abono]);
      final drop = base.saldoActual - withAbono.saldoActual;
      expect(
        drop >= dec('19999.00'),
        isTrue,
        reason: 'saldo actual debe bajar ~el abono; cayó $drop',
      );
      expect(withAbono.pctPagadoInt > base.pctPagadoInt, isTrue);
    },
  );
}
