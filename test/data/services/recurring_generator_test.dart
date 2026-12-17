import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/core/utils/decimal_utils.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/repositories/condition_segment_repo.dart';
import 'package:noova_finance/data/repositories/loan_payment_repo.dart';
import 'package:noova_finance/data/repositories/loan_repo.dart';
import 'package:noova_finance/data/repositories/recurring_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/data/services/loan_calculator.dart';
import 'package:noova_finance/data/services/recurring_generator.dart';

int bps(String s) => DecimalUtils.toBps(Decimal.parse(s));

void main() {
  late Isar isar;
  late TransactionRepository txnRepo;
  late RecurringRepository recRepo;
  late LoanRepository loanRepo;
  late ConditionSegmentRepository segRepo;
  late LoanPaymentRepository payRepo;
  late RecurringGenerator gen;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [
        TransactionSchema,
        CategorySchema,
        RecurringRuleSchema,
        LoanSchema,
        ConditionSegmentSchema,
        LoanPaymentSchema,
      ],
      directory: Directory.systemTemp.path,
      name: 'gen_test_${DateTime.now().millisecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() async {
      await isar.transactions.clear();
      await isar.categorys.clear();
      await isar.recurringRules.clear();
      await isar.loans.clear();
      await isar.conditionSegments.clear();
      await isar.loanPayments.clear();
    });
    txnRepo = TransactionRepository(isar);
    recRepo = RecurringRepository(isar);
    loanRepo = LoanRepository(isar);
    segRepo = ConditionSegmentRepository(isar);
    payRepo = LoanPaymentRepository(isar);
    gen = RecurringGenerator(
      recRepo,
      txnRepo,
      loanRepo: loanRepo,
      conditionSegmentRepo: segRepo,
      loanPaymentRepo: payRepo,
    );
  });

  test('does not duplicate an existing equal movement in the period', () async {
    final now = DateTime(2026, 11, 20, 12);
    final catId = await isar.writeTxn(() => isar.categorys
        .put(Category(name: 'Salario', type: TransactionType.income)));
    await isar.writeTxn(() => isar.recurringRules.put(RecurringRule(
          categoryId: catId,
          amountBps: 28000000,
          frequency: RecurringFrequency.monthly,
          type: TransactionType.income,
          activationDay: 16,
          startDate: DateTime(2026, 1, 1),
          // lastGenerated null on purpose
        )));
    // Existing manual salary for Nov (2nd quincena), not linked to the rule.
    await isar.writeTxn(() => isar.transactions.put(Transaction(
          date: DateTime(2026, 11, 16),
          amountBps: 28000000,
          type: TransactionType.income,
          categoryId: catId,
        )));

    final generated = await gen.generateDue(now: now);
    expect(generated, 0);
    expect(await isar.transactions.count(), 1);
  });

  test('generates when no equal movement exists', () async {
    final now = DateTime(2026, 12, 20, 12);
    final catId = await isar.writeTxn(() => isar.categorys
        .put(Category(name: 'Salario', type: TransactionType.income)));
    await isar.writeTxn(() => isar.recurringRules.put(RecurringRule(
          categoryId: catId,
          amountBps: 28000000,
          frequency: RecurringFrequency.monthly,
          type: TransactionType.income,
          activationDay: 16,
          startDate: DateTime(2026, 1, 1),
        )));
    final generated = await gen.generateDue(now: now);
    expect(generated, 1);
    expect(await isar.transactions.count(), 1);
  });

  group('recurring → LoanPayment (préstamo ligado)', () {
    Future<int> seedLoan({
      int principal = 120000000, // $12,000.00 (bps = cents * 10000 /100)
      int cuota = 3000000, // $300.00
    }) async {
      final loanId = await isar.writeTxn(() => isar.loans.put(Loan(
            nombre: 'Hipoteca',
            principalBps: principal,
            diaPago: 15,
            baseAnual: 360,
            convencion: Convencion.conv30360,
            modo: ModoPrestamo.real,
          )..fechaEmision = DateTime(2026, 1, 15)));
      await isar.writeTxn(() => isar.conditionSegments.put(ConditionSegment(
            loanId: loanId,
            fechaInicio: DateTime(2026, 1, 1),
            tasaBps: 1200, // 12% anual
            cuotaBps: cuota,
            seguroBps: bps('5.00'),
            comisionBps: bps('2.00'),
          )));
      return loanId;
    }

    test('crea un LoanPayment recurrente y NO una Transaction', () async {
      final now = DateTime(2026, 3, 20, 12);
      final loanId = await seedLoan();
      final ruleId = await isar.writeTxn(() => isar.recurringRules.put(
            RecurringRule(
              categoryId: 0,
              amountBps: bps('300.00'),
              frequency: RecurringFrequency.monthly,
              type: TransactionType.expense,
              activationDay: 15,
              startDate: DateTime(2026, 1, 1),
              loanId: loanId,
            ),
          ));

      final generated = await gen.generateDue(now: now);

      expect(generated, 1);
      // Solo LoanPayment: no debe crear una transacción de gasto.
      expect(await isar.transactions.count(), 0);

      final pays = await isar.loanPayments.where().findAll();
      expect(pays.length, 1);
      final p = pays.single;
      expect(p.loanId, loanId);
      expect(p.origen, OrigenPago.recurrente);
      expect(p.recurringRuleId, ruleId);
      expect(p.cuotaBps, bps('300.00'));
      expect(p.interesRealBps, 0); // desconocido ⇒ el modo calc proyecta
      expect(p.seguroBps, bps('5.00'));
      expect(p.comisionBps, bps('2.00'));
      expect(p.fecha, DateTime(2026, 3, 15));
    });

    test('es idempotente: no duplica el LoanPayment del mismo período',
        () async {
      final now = DateTime(2026, 3, 20, 12);
      final loanId = await seedLoan();
      final ruleId = await isar.writeTxn(() => isar.recurringRules.put(
            RecurringRule(
              categoryId: 0,
              amountBps: bps('300.00'),
              frequency: RecurringFrequency.monthly,
              type: TransactionType.expense,
              activationDay: 15,
              startDate: DateTime(2026, 1, 1),
              loanId: loanId,
            ),
          ));
      // Pago ya existente en el período (p. ej. restaurado de un backup).
      await isar.writeTxn(() => isar.loanPayments.put(LoanPayment(
            loanId: loanId,
            fecha: DateTime(2026, 3, 15),
            cuotaBps: bps('300.00'),
            origen: OrigenPago.recurrente,
            recurringRuleId: ruleId,
          )));

      final generated = await gen.generateDue(now: now);

      expect(generated, 0);
      expect(await isar.loanPayments.count(), 1);
      expect(await isar.transactions.count(), 0);
    });

    test('avanza el plan: el pago recurrente entra como fila real', () async {
      final now = DateTime(2026, 3, 20, 12);
      final loanId = await seedLoan();
      await isar.writeTxn(() => isar.recurringRules.put(
            RecurringRule(
              categoryId: 0,
              amountBps: bps('300.00'),
              frequency: RecurringFrequency.monthly,
              type: TransactionType.expense,
              activationDay: 15,
              startDate: DateTime(2026, 1, 1),
              loanId: loanId,
            ),
          ));

      final loan = (await loanRepo.getById(loanId))!;
      final conds = await segRepo.byLoan(loanId);

      // Sin pagos: el plan es 100% proyectado (ninguna fila real).
      final before = LoanCalculator.build(loan, conds);
      expect(before.rows.where((r) => r.real).length, 0);

      await gen.generateDue(now: now);

      final pagos = await payRepo.byLoan(loanId);
      final after = LoanCalculator.build(loan, conds, pagos: pagos);
      final realRows = after.rows.where((r) => r.real).toList();
      expect(realRows.length, 1);
      expect(realRows.single.capital > Decimal.zero, isTrue);
      // El capital del pago reduce el saldo: inter 120, cargos 7 ⇒ capital 173.
      expect(realRows.single.interes, Decimal.parse('120.00'));
      expect(realRows.single.capital, Decimal.parse('173.00'));
    });
  });
}
