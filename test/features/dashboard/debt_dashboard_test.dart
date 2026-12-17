import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/core/utils/decimal_utils.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/strategy.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/features/dashboard/widgets/wealth_cards.dart';
import 'package:noova_finance/features/loans/loans_providers.dart';

import '../../support/l10n.dart';

Decimal d(String s) => Decimal.parse(s);
int bps(String s) => DecimalUtils.toBps(Decimal.parse(s));

void main() {
  group('Deuda en el dashboard (widgets)', () {
    testWidgets('el patrimonio neto resta la deuda y hay tarjeta "Deuda"',
        (tester) async {
      await tester.pumpWidget(wrapL10n(Scaffold(
        body: Column(
          children: [
            NetWorthCard(
              cash: d('1000.00'),
              invValue: d('500.00'),
              debt: d('700.00'),
            ),
            DebtCard(debt: d('700.00')),
          ],
        ),
      )));

      expect(find.text('Patrimonio neto'), findsOneWidget);
      // net = cash + inv − debt = 1000 + 500 − 700 = 800.
      expect(find.text('\$800.00'), findsOneWidget);
      expect(find.text('Deuda'), findsOneWidget);
      expect(find.text('\$700.00'), findsOneWidget);
    });

    testWidgets('sin deuda no aparece la tarjeta "Deuda"', (tester) async {
      await tester.pumpWidget(wrapL10n(Scaffold(
        body: Column(
          children: [
            NetWorthCard(
              cash: d('100.00'),
              invValue: Decimal.zero,
              debt: Decimal.zero,
            ),
            DebtCard(debt: Decimal.zero),
          ],
        ),
      )));

      expect(find.text('Deuda'), findsNothing);
      expect(find.text('\$100.00'), findsOneWidget);
    });
  });

  group('loansDebtProvider', () {
    late Isar isar;
    setUpAll(() async {
      await Isar.initializeIsarCore(download: true);
      isar = await Isar.open(
        [
          LoanSchema,
          ConditionSegmentSchema,
          LoanPaymentSchema,
          StrategySchema,
        ],
        directory: Directory.systemTemp.path,
        name: 'debt_test_${DateTime.now().millisecondsSinceEpoch}',
      );
    });
    tearDownAll(() async => isar.close());
    setUp(() async {
      await isar.writeTxn(() => isar.clear());
    });

    test('suma el saldo insoluto de préstamos activos y excluye liquidados',
        () async {
      final idA = await isar.writeTxn(() => isar.loans.put(Loan(
            nombre: 'Activo',
            principalBps: bps('1000.00'),
            diaPago: 1,
            baseAnual: 360,
            convencion: Convencion.conv30360,
            modo: ModoPrestamo.calc,
          )
            ..fechaEmision = DateTime(2023, 1, 1)
            ..modoInicio = LoanStartMode.saldoActual
            ..saldoActualBps = bps('1000.00')));
      await isar.writeTxn(() => isar.conditionSegments.put(ConditionSegment(
            loanId: idA,
            fechaInicio: DateTime(2023, 1, 1),
            tasaBps: 0,
            cuotaBps: bps('250.00'),
          )));
      await isar.writeTxn(() => isar.loans.put(Loan(
            nombre: 'Liquidado',
            principalBps: bps('500.00'),
            estado: EstadoPrestamo.liquidado,
            modo: ModoPrestamo.calc,
          )));

      final container = ProviderContainer(overrides: [
        isarProvider.overrideWith((ref) async => isar),
      ]);
      addTearDown(container.dispose);

      final debt = await container.read(loansDebtProvider.future);
      expect(debt, d('1000.00'));
    });
  });
}
