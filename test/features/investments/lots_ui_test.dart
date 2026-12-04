import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/models/investment_lot.dart';
import 'package:noova_finance/data/services/investment_cost_calculator.dart';
import 'package:noova_finance/features/investments/investment_lot_editor_sheet.dart';
import 'package:noova_finance/features/investments/investment_lots_section.dart';

import '../../support/l10n.dart';

/// SC-007 — minimal widget coverage of the lots UI: empty state, summary
/// (total cost / shares / average) and add/edit/delete wiring.
void main() {
  InvestmentLot lot(int qty, int price, {int comm = 0, int id = 0}) {
    final l = InvestmentLot(
      quantityBps: qty,
      pricePerShareBps: price,
      commissionBps: comm,
      ticker: 'AAPL',
    );
    l.id = id;
    return l;
  }

  testWidgets('empty state shows CTA and fires onAdd', (tester) async {
    var added = false;
    await tester.pumpWidget(wrapL10n(Scaffold(
      body: LotsView(
        lots: const [],
        cost: InvestmentCostCalculator.compute(const []),
        holdingTicker: 'AAPL',
        onAdd: () => added = true,
        onEdit: (_) {},
        onDelete: (_) {},
      ),
    )));

    expect(find.text('Aún no hay lotes. Agrega la primera compra.'),
        findsOneWidget);
    await tester.tap(find.byKey(const Key('lotAddButton')));
    expect(added, isTrue);
  });

  testWidgets('summary shows total cost, shares and average price',
      (tester) async {
    final lots = [
      lot(100000, 1500000),
      lot(50000, 1800000),
      lot(25000, 2000000, comm: 10000),
    ];
    await tester.pumpWidget(wrapL10n(Scaffold(
      body: LotsView(
        lots: lots,
        cost: InvestmentCostCalculator.compute(lots),
        holdingTicker: 'AAPL',
        onAdd: () {},
        onEdit: (_) {},
        onDelete: (_) {},
      ),
    )));

    expect(find.text('\$2,901.00'), findsWidgets); // total cost
    expect(find.text('17.5'), findsOneWidget); // shares
    expect(find.text('\$165.77'), findsWidgets); // average price (2dp display)
    expect(find.byIcon(Icons.edit), findsNWidgets(3)); // 3 editable lots
  });

  testWidgets('stateful flow: add / edit / delete recomputes the summary',
      (tester) async {
    await tester.pumpWidget(wrapL10n(const _LotsHarness()));

    // Empty → add first lot (10 × 150 = 1500).
    expect(find.text('Aún no hay lotes. Agrega la primera compra.'),
        findsOneWidget);
    await tester.tap(find.byKey(const Key('lotAddButton')));
    await tester.pump();
    expect(find.text('\$1,500.00'), findsWidgets);

    // Add a second lot (10 × 150 more → total 3000).
    await tester.tap(find.byKey(const Key('lotAddButton')));
    await tester.pump();
    expect(find.text('\$3,000.00'), findsWidgets);

    // Edit the first lot (+10 shares → 20 × 150 + 10 × 150 = 4500).
    await tester.tap(find.byKey(const Key('lotEdit_1')));
    await tester.pump();
    expect(find.text('\$4,500.00'), findsWidgets);

    // Delete the first lot → only the 10-share lot remains = 1500.
    await tester.tap(find.byKey(const Key('lotDelete_1')));
    await tester.pump();
    expect(find.text('\$4,500.00'), findsNothing);
    expect(find.text('\$1,500.00'), findsWidgets);
  });

  test('validateLot: rejects qty<=0 and negative price/commission', () {
    expect(validateLot(quantity: Decimal.zero, price: Decimal.one),
        LotFieldError.quantity);
    expect(validateLot(quantity: Decimal.one, price: Decimal.parse('-1')),
        LotFieldError.price);
    expect(
        validateLot(
            quantity: Decimal.one,
            price: Decimal.one,
            commission: Decimal.parse('-0.5')),
        LotFieldError.commission);
    expect(
        validateLot(
            quantity: Decimal.one, price: Decimal.one, commission: null),
        LotFieldError.none);
  });
}

/// Test-only harness that owns a `List<InvestmentLot>` and applies the
/// add/edit/delete callbacks with `setState`, so we verify the presentation
/// recomputes from the lot source of truth without needing Isar.
class _LotsHarness extends StatefulWidget {
  const _LotsHarness();

  @override
  State<_LotsHarness> createState() => _LotsHarnessState();
}

class _LotsHarnessState extends State<_LotsHarness> {
  final List<InvestmentLot> _lots = [];
  int _seq = 0;

  void _add() => setState(() {
        _seq++;
        _lots.add(InvestmentLot(
          quantityBps: 100000,
          pricePerShareBps: 1500000,
          ticker: 'AAPL',
        )..id = _seq);
      });

  void _edit(InvestmentLot l) => setState(() {
        l.quantityBps += 100000;
      });

  void _delete(InvestmentLot l) => setState(() {
        _lots.removeWhere((e) => e.id == l.id);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LotsView(
        lots: _lots,
        cost: InvestmentCostCalculator.compute(_lots),
        holdingTicker: 'AAPL',
        onAdd: _add,
        onEdit: _edit,
        onDelete: _delete,
      ),
    );
  }
}
