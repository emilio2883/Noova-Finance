import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/services/saldo_calculator.dart';
import 'package:decimal/decimal.dart';

void main() {
  final start = DateTime(2026, 12, 1);
  final end = DateTime(2026, 12, 31, 23, 59);

  Transaction t(int bps, TransactionType type,
          {bool transfer = false, int day = 5}) =>
      Transaction(
        date: DateTime(2026, 12, day),
        amountBps: bps,
        type: type,
        categoryId: 1,
        isTransfer: transfer,
      );

  test('transfers move saldo but are excluded from ingresos/gastos/utilidad',
      () {
    final list = [
      t(1000000, TransactionType.income), // 100.0000 ingreso real
      t(300000, TransactionType.expense), // 30.0000 gasto real
      t(500000, TransactionType.expense, transfer: true), // aporte inversión
    ];
    expect(SaldoCalculator.ingresos(list, start, end), Decimal.parse('100'));
    expect(SaldoCalculator.gastos(list, start, end), Decimal.parse('30'));
    expect(SaldoCalculator.utilidad(list, start, end), Decimal.parse('70'));
    // saldo includes the transfer (cash out)
    expect(SaldoCalculator.saldo(list, end), Decimal.parse('20'));
  });

  test('gastosPorCategoria excludes transfers', () {
    final list = [
      t(300000, TransactionType.expense),
      t(500000, TransactionType.expense, transfer: true),
    ];
    final byCat = SaldoCalculator.gastosPorCategoria(list, start, end);
    expect(byCat[1], Decimal.parse('30'));
  });
}
