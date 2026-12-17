import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/strategy.dart';
import 'package:noova_finance/data/models/transaction.dart';

/// Model-level tests for the Préstamos (loans) feature: defaults, enum
/// ordering and Isar serialization round-trips. Money stays in `int` bps.
void main() {
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [
        LoanSchema,
        ConditionSegmentSchema,
        LoanPaymentSchema,
        StrategySchema,
        RecurringRuleSchema,
      ],
      directory: Directory.systemTemp.path,
      name: 'test_loan_models_${DateTime.now().microsecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() => isar.clear());
  });

  tearDownAll(() async => isar.close());

  group('enum ordering', () {
    test('Convencion', () {
      expect(Convencion.values, [
        Convencion.conv30360,
        Convencion.actual360,
        Convencion.actual365,
      ]);
    });

    test('ModoPrestamo', () {
      expect(ModoPrestamo.values, [ModoPrestamo.real, ModoPrestamo.calc]);
    });

    test('EstadoPrestamo', () {
      expect(EstadoPrestamo.values, [
        EstadoPrestamo.activo,
        EstadoPrestamo.liquidado,
      ]);
    });

    test('OrigenPago', () {
      expect(OrigenPago.values, [
        OrigenPago.manual,
        OrigenPago.importado,
        OrigenPago.recurrente,
      ]);
    });

    test('TipoEstrategia', () {
      expect(TipoEstrategia.values, [
        TipoEstrategia.abonoMensual,
        TipoEstrategia.cuotaPct,
        TipoEstrategia.abonoAnual,
        TipoEstrategia.pagoUnico,
        TipoEstrategia.metaFecha,
        TipoEstrategia.refinanciar,
      ]);
    });
  });

  group('defaults', () {
    test('Loan', () {
      final l = Loan();
      expect(l.nombre, '');
      expect(l.banco, isNull);
      expect(l.principalBps, 0);
      expect(l.diaPago, 1);
      expect(l.baseAnual, 360);
      expect(l.convencion, Convencion.conv30360);
      expect(l.modo, ModoPrestamo.calc);
      expect(l.saldoInicialBps, isNull);
      expect(l.ajusteInicialBps, 0);
      expect(l.feciBps, 0);
      expect(l.moneda, 'USD');
      expect(l.estado, EstadoPrestamo.activo);
      expect(l.notas, isNull);
      expect(l.fechaEmision, isA<DateTime>());
      expect(l.createdAt, isA<DateTime>());
    });

    test('ConditionSegment', () {
      final c = ConditionSegment(fechaInicio: DateTime(2023, 1, 1));
      expect(c.loanId, 0);
      expect(c.fechaFin, isNull);
      expect(c.tasaBps, 0);
      expect(c.cuotaBps, 0);
      expect(c.seguroBps, 0);
      expect(c.comisionBps, 0);
    });

    test('LoanPayment', () {
      final p = LoanPayment(fecha: DateTime(2023, 1, 1));
      expect(p.loanId, 0);
      expect(p.cuotaBps, 0);
      expect(p.interesRealBps, 0);
      expect(p.feciBps, 0);
      expect(p.seguroBps, 0);
      expect(p.comisionBps, 0);
      expect(p.origen, OrigenPago.manual);
      expect(p.recurringRuleId, isNull);
      expect(p.importHash, isNull);
    });

    test('Strategy', () {
      final s = Strategy();
      expect(s.loanId, 0);
      expect(s.nombre, '');
      expect(s.tipo, TipoEstrategia.abonoMensual);
      expect(s.paramsJson, '{}');
      expect(s.impactoResumen, isNull);
      expect(s.createdAt, isA<DateTime>());
    });

    test('RecurringRule.loanId defaults to null', () {
      final r = RecurringRule(
        categoryId: 1,
        amountBps: 10000,
        frequency: RecurringFrequency.monthly,
        activationDay: 1,
        startDate: DateTime(2023, 1, 1),
      );
      expect(r.loanId, isNull);
    });
  });

  group('Isar serialization round-trip', () {
    test('Loan keeps scalar, enum and nullable fields', () async {
      final loan = Loan(
        nombre: 'Consumo GG',
        banco: 'Banco X',
        principalBps: 3451500000,
        diaPago: 1,
        baseAnual: 360,
        convencion: Convencion.conv30360,
        modo: ModoPrestamo.real,
        saldoInicialBps: null,
        ajusteInicialBps: 189500,
        feciBps: 0,
        moneda: 'USD',
        estado: EstadoPrestamo.activo,
        notas: 'nota',
      )..fechaEmision = DateTime(2022, 11, 30);
      final id = await isar.writeTxn(() => isar.loans.put(loan));
      expect(id, greaterThan(0));

      final got = (await isar.loans.get(id))!;
      expect(got.nombre, 'Consumo GG');
      expect(got.banco, 'Banco X');
      expect(got.principalBps, 3451500000);
      expect(got.fechaEmision, DateTime(2022, 11, 30));
      expect(got.diaPago, 1);
      expect(got.baseAnual, 360);
      expect(got.convencion, Convencion.conv30360);
      expect(got.modo, ModoPrestamo.real);
      expect(got.saldoInicialBps, isNull);
      expect(got.ajusteInicialBps, 189500);
      expect(got.estado, EstadoPrestamo.activo);
    });

    test('enums persist by name and read back equal', () async {
      final c = ConditionSegment(
        loanId: 7,
        fechaInicio: DateTime(2023, 10, 1),
        tasaBps: 625,
        cuotaBps: 20099400,
        seguroBps: 241700,
        comisionBps: 85600,
      );
      final id = await isar.writeTxn(() => isar.conditionSegments.put(c));
      final got = (await isar.conditionSegments.get(id))!;
      expect(got.loanId, 7);
      expect(got.fechaInicio, DateTime(2023, 10, 1));
      expect(got.tasaBps, 625);
      expect(got.cuotaBps, 20099400);

      final p = LoanPayment(
        loanId: 7,
        fecha: DateTime(2023, 1, 1),
        cuotaBps: 19035500,
        interesRealBps: 17211400,
        origen: OrigenPago.recurrente,
        recurringRuleId: 3,
        importHash: 'abc123',
      );
      final pid = await isar.writeTxn(() => isar.loanPayments.put(p));
      final gotP = (await isar.loanPayments.get(pid))!;
      expect(gotP.origen, OrigenPago.recurrente);
      expect(gotP.interesRealBps, 17211400);
      expect(gotP.recurringRuleId, 3);
      expect(gotP.importHash, 'abc123');

      final s = Strategy(
        loanId: 7,
        nombre: 'Abonar 300',
        tipo: TipoEstrategia.abonoMensual,
        paramsJson: '{"montoBps":30000000}',
        impactoResumen: 'Ahorra intereses',
      );
      final sid = await isar.writeTxn(() => isar.strategys.put(s));
      final gotS = (await isar.strategys.get(sid))!;
      expect(gotS.tipo, TipoEstrategia.abonoMensual);
      expect(gotS.paramsJson, '{"montoBps":30000000}');
      expect(gotS.impactoResumen, 'Ahorra intereses');
    });

    test('RecurringRule.loanId persists (null and non-null)', () async {
      final plain = RecurringRule(
        categoryId: 1,
        amountBps: 10000,
        frequency: RecurringFrequency.monthly,
        activationDay: 1,
        startDate: DateTime(2023, 1, 1),
      );
      final linked = RecurringRule(
        categoryId: 1,
        amountBps: 19035500,
        frequency: RecurringFrequency.monthly,
        activationDay: 1,
        startDate: DateTime(2023, 1, 1),
        loanId: 42,
      );
      final pid = await isar.writeTxn(() => isar.recurringRules.put(plain));
      final lid = await isar.writeTxn(() => isar.recurringRules.put(linked));

      expect((await isar.recurringRules.get(pid))!.loanId, isNull);
      final got = (await isar.recurringRules.get(lid))!;
      expect(got.loanId, 42);
      expect(got.type, TransactionType.expense);
    });
  });
}
