import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/price_snapshot.dart';
import 'package:noova_finance/data/services/portfolio_calculator.dart';

void main() {
  test('computes market value, cost, pnl and weights', () {
    final holdings = [
      Holding(ticker: 'AAPL', name: 'Apple', assetClass: 'Acciones', quantityBps: 100000, avgCostBps: 1000000),
      Holding(ticker: 'BTC', name: 'Bitcoin', assetClass: 'Cripto', quantityBps: 5000, avgCostBps: 2000000),
    ];
    final prices = {
      'AAPL': PriceSnapshot(ticker: 'AAPL', priceBps: 1500000, changePctBps: 100),
      'BTC': PriceSnapshot(ticker: 'BTC', priceBps: 1000000, changePctBps: -200),
    };
    final p = PortfolioCalculator.compute(holdings, prices);
    // AAPL: 10 * 150 = 1500 ; BTC: 0.5 * 100 = 50 -> total 1550
    expect(p.marketValueBps, 15500000);
    expect(p.valuations.length, 2);
    expect(p.allocationByClass['Acciones'], 15000000);
    expect(p.allocationByClass['Cripto'], 500000);
    expect(p.valuations.first.weight, closeTo(15000000 / 15500000, 0.0001));
  });

  test('handles zero prices and quantities', () {
    final holdings = [
      Holding(ticker: 'X', quantityBps: 0, avgCostBps: 100),
    ];
    final p = PortfolioCalculator.compute(holdings, {});
    expect(p.marketValueBps, 0);
    expect(p.valuations.length, 1);
  });
}
