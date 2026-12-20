import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/features/loans/loans_providers.dart';
import 'package:noova_finance/features/loans/loans_screen.dart';
import 'package:noova_finance/features/loans/widgets/loan_capital_payment_sheet.dart';

import '../../support/l10n.dart';

void main() {
  testWidgets('loan card menu exposes Pago a capital', (t) async {
    final loan = Loan(
      nombre: 'Préstamo Test',
      principalBps: 100000,
      diaPago: 1,
      baseAnual: 360,
      convencion: Convencion.conv30360,
      modo: ModoPrestamo.calc,
    )..fechaEmision = DateTime(2024, 1, 1);
    final conds = [
      ConditionSegment(
        loanId: 1,
        fechaInicio: DateTime(2024, 1, 1),
        tasaBps: 0,
        cuotaBps: 10000,
      ),
    ];
    final entry = LoanListEntry.from(loan, conds, const []);
    Loan? selected;
    await t.pumpWidget(
      ProviderScope(
        child: wrapL10n(
          LoansListView(
            entries: [entry],
            consolidated: Decimal.zero,
            onNew: () {},
            onOpen: (_) {},
            onCapitalPayment: (loan) => selected = loan,
          ),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );

    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    expect(find.text('Pago a capital'), findsOneWidget);
    await t.tap(find.text('Pago a capital'));
    await t.pumpAndSettle();
    expect(selected?.nombre, 'Préstamo Test');
  });

  testWidgets('capital sheet returns a principal-only payment', (t) async {
    final loan = Loan(nombre: 'Préstamo Sheet', principalBps: 100000);
    LoanPayment? result;
    await t.pumpWidget(
      ProviderScope(
        child: wrapL10n(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  result = await showModalBottomSheet<LoanPayment>(
                    context: ctx,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => LoanCapitalPaymentSheet(loan: loan),
                  );
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.tap(find.text('Abrir'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('loanCapitalAmount')), '1500');
    await t.pump();
    await t.tap(find.byKey(const ValueKey('loanCapitalSave')));
    await t.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.abonoCapitalBps, 15000000);
    expect(result!.cuotaBps, 0);
  });
}
