import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/price_snapshot.dart';
import 'package:noova_finance/data/services/portfolio_calculator.dart';

void main() {
  test('computes market value, cost, pnl and weights', () {
    final holdings = [
      Holding(
          ticker: 'AAPL',
          name: 'Apple',
          assetClass: 'Acciones',
          quantityBps: 100000,
          avgCostBps: 1000000),
      Holding(
          ticker: 'BTC',
          name: 'Bitcoin',
          assetClass: 'Cripto',
          quantityBps: 5000,
          avgCostBps: 2000000),
    ];
    final prices = {
      'AAPL':
          PriceSnapshot(ticker: 'AAPL', priceBps: 1500000, changePctBps: 100),
      'BTC':
          PriceSnapshot(ticker: 'BTC', priceBps: 1000000, changePctBps: -200),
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

  test('nav mode uses units x unit value and invested cost', () {
    final h = Holding(
      ticker: '',
      name: 'Fondo Progreso',
      assetClass: 'Fondos',
      valuationMode: 'nav',
      quantityBps: 100000, // 10 cuotas
      navBps: 150000, // 15.00 por cuota
      investedBps: 1000000, // aporte 100.00
    );
    final p = PortfolioCalculator.compute([h], {});
    // 10 * 15 = 150.00 -> 1,500,000 bps
    expect(p.marketValueBps, 1500000);
    expect(p.costBasisBps, 1000000);
    expect(p.pnlBps, 500000);
    expect(p.valuations.first.costKnown, true);
  });

  test('manual mode uses manualValueBps', () {
    final h = Holding(
      ticker: '',
      name: 'CD Banco',
      assetClass: 'Bonos',
      valuationMode: 'manual',
      manualValueBps: 2500000,
      investedBps: 0,
    );
    final p = PortfolioCalculator.compute([h], {});
    expect(p.marketValueBps, 2500000);
    expect(p.valuations.first.costKnown, false);
  });
}
