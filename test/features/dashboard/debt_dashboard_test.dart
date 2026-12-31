import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/features/dashboard/widgets/wealth_cards.dart';

import '../../support/l10n.dart';

Decimal d(String s) => Decimal.parse(s);

void main() {
  group('Deuda en el dashboard (widgets)', () {
    testWidgets('el patrimonio neto resta la deuda y hay tarjeta "Deuda"', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapL10n(
          Scaffold(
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
          ),
        ),
      );

      expect(find.text('Patrimonio neto'), findsOneWidget);
      // net = cash + inv − debt = 1000 + 500 − 700 = 800.
      expect(find.text('\$800.00'), findsOneWidget);
      expect(find.text('Deuda'), findsOneWidget);
      expect(find.text('\$700.00'), findsOneWidget);
    });

    testWidgets('sin deuda no aparece la tarjeta "Deuda"', (tester) async {
      await tester.pumpWidget(
        wrapL10n(
          Scaffold(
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
          ),
        ),
      );

      expect(find.text('Deuda'), findsNothing);
      expect(find.text('\$100.00'), findsOneWidget);
    });
  });
}
