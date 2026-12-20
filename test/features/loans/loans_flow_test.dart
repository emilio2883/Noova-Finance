import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/utils/decimal_utils.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/strategy.dart';
import 'package:noova_finance/data/services/loan_calculator.dart';
import 'package:noova_finance/data/services/loan_excel_exporter.dart';
import 'package:noova_finance/features/loans/loan_detail_screen.dart';
import 'package:noova_finance/features/loans/loans_providers.dart';
import 'package:noova_finance/features/loans/loans_screen.dart';
import 'package:noova_finance/features/loans/widgets/loan_condiciones_tab.dart';
import 'package:noova_finance/features/loans/widgets/loan_estrategias_tab.dart';
import 'package:noova_finance/features/loans/widgets/loan_plan_tab.dart';

import '../../support/l10n.dart';

int bps(String s) => DecimalUtils.toBps(Decimal.parse(s));

/// Providers required by the bottom MainNavBar.
Widget _pumpable(Widget child) => ProviderScope(child: wrapL10n(child));

Loan _calcLoan() => Loan(
  nombre: 'Préstamo Test',
  principalBps: bps('1000.00'),
  diaPago: 1,
  baseAnual: 360,
  convencion: Convencion.conv30360,
  modo: ModoPrestamo.calc,
)..fechaEmision = DateTime(2023, 1, 1);

List<ConditionSegment> _calcConds() => [
  ConditionSegment(
    loanId: 1,
    fechaInicio: DateTime(2023, 1, 1),
    tasaBps: 0,
    cuotaBps: bps('250.00'),
  ),
];

void main() {
  group('Lista de préstamos', () {
    testWidgets('estado vacío muestra CTA y el FAB dispara onNew', (
      tester,
    ) async {
      var newTapped = false;
      await tester.pumpWidget(
        _pumpable(
          LoansListView(
            entries: const [],
            consolidated: Decimal.zero,
            onNew: () => newTapped = true,
            onOpen: (_) {},
          ),
        ),
      );

      expect(find.text('Aún no tienes préstamos'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('loansNewFab')));
      expect(newTapped, isTrue);
      await tester.tap(find.text('Nuevo préstamo').first);
      expect(newTapped, isTrue);
    });

    testWidgets('renderiza cards con saldo, cuota y % pagado', (tester) async {
      final loan = _calcLoan();
      final entry = LoanListEntry.from(loan, _calcConds(), const []);
      await tester.pumpWidget(
        _pumpable(
          LoansListView(
            entries: [entry],
            consolidated: entry.saldoActual,
            onNew: () {},
            onOpen: (_) {},
          ),
        ),
      );

      expect(find.text('Préstamo Test'), findsOneWidget);
      expect(find.text('Deuda por tipo'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      // calc mode badge
      expect(find.text('Calculado'), findsWidgets);
    });
  });

  group('Navegación lista → detalle → tabs', () {
    testWidgets('tocar una card abre el detalle y se ven las 4 tabs', (
      tester,
    ) async {
      final loan = _calcLoan();
      final conds = _calcConds();
      final entry = LoanListEntry.from(loan, conds, const []);
      final plan = LoanCalculator.build(loan, conds);
      final detail = LoanDetail(
        loan: loan,
        conds: conds,
        pagos: const [],
        strategies: const [],
        plan: plan,
      );

      await tester.pumpWidget(
        _pumpable(
          Builder(
            builder: (ctx) => LoansListView(
              entries: [entry],
              consolidated: entry.saldoActual,
              onNew: () {},
              onOpen: (_) => Navigator.of(ctx).push(
                MaterialPageRoute(
                  builder: (_) => LoanDetailView(detail: detail),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Préstamo Test'));
      await tester.pumpAndSettle();

      expect(find.text('Resumen'), findsOneWidget);
      expect(find.text('Plan'), findsOneWidget);
      expect(find.text('Condiciones'), findsWidgets);
      expect(find.text('Estrategias'), findsWidgets);

      // Ir a la pestaña Plan y comprobar que hay filas del plan.
      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('planSaldo_0')), findsOneWidget);
    });
  });

  group('Plan (interés editable recalcula)', () {
    Loan realLoan() => Loan(
      nombre: 'Real',
      principalBps: bps('1000.00'),
      diaPago: 1,
      baseAnual: 360,
      convencion: Convencion.conv30360,
      modo: ModoPrestamo.real,
    )..fechaEmision = DateTime(2022, 12, 1);

    List<ConditionSegment> realConds() => [
      ConditionSegment(
        loanId: 1,
        fechaInicio: DateTime(2022, 12, 1),
        tasaBps: 0,
        cuotaBps: bps('250.00'),
      ),
    ];

    List<LoanPayment> realPagos() => [
      LoanPayment(
        loanId: 1,
        fecha: DateTime(2023, 1, 1),
        cuotaBps: bps('250.00'),
        interesRealBps: bps('10.00'),
      ),
      LoanPayment(
        loanId: 1,
        fecha: DateTime(2023, 2, 1),
        cuotaBps: bps('250.00'),
        interesRealBps: bps('20.00'),
      ),
    ];

    String? cellText(WidgetTester tester, String key) {
      final finder = find.byKey(ValueKey(key));
      if (finder.evaluate().isEmpty) return null;
      return (tester.widget<Text>(finder)).data;
    }

    testWidgets('editar el interés de un pago real recalcula la fila', (
      tester,
    ) async {
      final loan = realLoan();
      final conds = realConds();
      final pagos = realPagos();
      final persisted = <LoanPayment>[];
      var exported = 0;

      await tester.pumpWidget(
        wrapL10n(
          Scaffold(
            body: LoanPlanTab(
              loan: loan,
              conds: conds,
              pagos: pagos,
              onPersistPayment: (p) async => persisted.add(p),
              onExport: (_) async => exported++,
            ),
          ),
        ),
      );

      // Fila 0: capital = 250 - 10 = 240.
      expect(cellText(tester, 'planCapital_0'), '\$240.00');
      expect(cellText(tester, 'planSaldo_0'), '\$760.00');

      await tester.tap(find.byKey(const ValueKey('planInteresCell_0')));
      await tester.pumpAndSettle();
      expect(find.text('Editar interés'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '40');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      // capital = 250 - 40 = 210 (recalculado), saldo = 790.
      expect(cellText(tester, 'planCapital_0'), '\$210.00');
      expect(cellText(tester, 'planSaldo_0'), '\$790.00');
      expect(persisted.single.interesRealBps, bps('40.00'));

      // Exportar dispara el callback con el plan.
      await tester.tap(find.byKey(const ValueKey('loansExportButton')));
      await tester.pumpAndSettle();
      expect(exported, 1);
    });

    testWidgets('en modo calc el interés NO es editable', (tester) async {
      await tester.pumpWidget(
        wrapL10n(
          Scaffold(
            body: LoanPlanTab(
              loan: _calcLoan(),
              conds: _calcConds(),
              pagos: const [],
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('planInteresCell_0')));
      await tester.pumpAndSettle();
      expect(find.text('Editar interés'), findsNothing);
    });
  });

  group('Condiciones (edición reajusta)', () {
    testWidgets('editar la tasa y guardar recalcula el plan', (tester) async {
      final loan = _calcLoan();
      final conds = _calcConds();
      List<ConditionSegment>? saved;

      await tester.pumpWidget(
        wrapL10n(
          Scaffold(
            body: LoanCondicionesTab(
              loanId: 1,
              conds: conds,
              onSave: (l) async => saved = l,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('loansCondTasa_0')),
        '12.00',
      );
      await tester.tap(find.byKey(const ValueKey('loansCondSaveButton')));
      await tester.pumpAndSettle();

      expect(saved, isNotNull);
      expect(saved!.first.tasaBps, 1200); // 12.00% => 1200 bps

      // El plan con la nueva condición difiere del original (reajuste vía T3).
      final before = LoanCalculator.build(loan, conds).interesTotal;
      final after = LoanCalculator.build(loan, saved!).interesTotal;
      expect(after, isNot(equals(before)));
    });
  });

  group('Estrategias (comparador muestra impacto)', () {
    testWidgets('una estrategia con ahorro muestra su descripción e impacto', (
      tester,
    ) async {
      final loan = Loan(
        nombre: 'Estrategia',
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
        ),
      ];
      final strategies = [
        Strategy(
          loanId: 1,
          nombre: 'Abono 300',
          tipo: TipoEstrategia.abonoMensual,
          paramsJson: jsonEncode({'montoBps': bps('300.00')}),
        ),
      ];

      await tester.pumpWidget(
        wrapL10n(
          Scaffold(
            body: LoanEstrategiasTab(
              loan: loan,
              conds: conds,
              pagos: const [],
              strategies: strategies,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Abono 300'), findsOneWidget);
      expect(find.textContaining('ahorra'), findsWidgets);
      expect(find.text('Meta de fecha'), findsWidgets);
    });
  });

  group('Export Excel (syncfusion)', () {
    test('genera un workbook .xlsx no vacío para el plan', () {
      final loan = _calcLoan();
      final plan = LoanCalculator.build(loan, _calcConds());
      final headers = <String>[
        '#',
        'Fecha',
        'Días',
        'Tasa',
        'Interés',
        'Seg+Com',
        'FECI',
        'Capital',
        'Total Pagado',
        'Saldo',
        'Abono a capital',
      ];
      final bytes = const LoanExcelExporter().buildWorkbookBytes(
        loan,
        plan,
        headers: headers,
        title: loan.nombre,
      );
      expect(bytes, isNotEmpty);
      // XLSX files are ZIP archives (PK header).
      expect(bytes.length, greaterThan(100));
      expect(bytes[0], 0x50);
      expect(bytes[1], 0x4B);
    });
  });
}
