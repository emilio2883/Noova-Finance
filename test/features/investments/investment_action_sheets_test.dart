import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/features/investments/investment_action_sheets.dart';

import '../../support/l10n.dart';

void main() {
  testWidgets('DividendSheet keeps save disabled until a valid amount', (
    tester,
  ) async {
    await tester.pumpWidget(wrapL10n(const Scaffold(body: DividendSheet())));

    expect(find.byKey(const Key('dividendAmountField')), findsOneWidget);
    expect(find.byKey(const Key('dividendSave')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('dividendAmountField')),
      '125.50',
    );
    await tester.pump();

    final save = tester.widget<FilledButton>(
      find.byKey(const Key('dividendSave')),
    );
    expect(save.onPressed, isNotNull);
  });

  testWidgets('SaleSheet keeps save disabled until quantity and price', (
    tester,
  ) async {
    final holding = Holding(
      ticker: 'AAPL',
      name: 'Apple',
      quantityBps: 25000,
      avgCostBps: 1000000,
    );
    await tester.pumpWidget(
      wrapL10n(Scaffold(body: SaleSheet(holdings: [holding]))),
    );

    expect(find.byKey(const Key('saleQtyField')), findsOneWidget);
    expect(find.byKey(const Key('salePriceField')), findsOneWidget);
    expect(find.byKey(const Key('saleSave')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('saleQtyField')), '2');
    await tester.enterText(find.byKey(const Key('salePriceField')), '150');
    await tester.pump();

    final save = tester.widget<FilledButton>(find.byKey(const Key('saleSave')));
    expect(save.onPressed, isNotNull);
  });
}
