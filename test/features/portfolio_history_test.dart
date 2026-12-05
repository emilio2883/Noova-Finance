import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/price_snapshot.dart';
import 'package:noova_finance/features/investments/portfolio_history.dart';

void main() {
  test('builds value history and return across snapshot days', () {
    final h =
        Holding(ticker: 'A', name: 'A', quantityBps: 10000, avgCostBps: 10000);
    final s1 = PriceSnapshot(ticker: 'A', priceBps: 10000)
      ..asOf = DateTime(2026, 1, 1);
    final s2 = PriceSnapshot(ticker: 'A', priceBps: 20000)
      ..asOf = DateTime(2026, 1, 2);
    final pts = buildPortfolioHistory([h], [s1, s2]);
    expect(pts.length, 2);
    expect(pts.first.valueBps, 10000);
    expect(pts.last.valueBps, 20000);
    expect(historyReturnPct(pts), closeTo(100, 0.001));
  });
}
