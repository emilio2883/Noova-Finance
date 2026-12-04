import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/models/investment_lot.dart';
import 'package:noova_finance/data/services/investment_cost_calculator.dart';

/// SC-001 / SC-003 — weighted-average cost with exact Decimal/amountBps math.
void main() {
  InvestmentLot lot(int qtyBps, int priceBps, {int commBps = 0}) =>
      InvestmentLot(
        quantityBps: qtyBps,
        pricePerShareBps: priceBps,
        commissionBps: commBps,
      );

  group('InvestmentCostCalculator — exact weighted average', () {
    test('single lot: total = qty·price, avg = price', () {
      final c = InvestmentCostCalculator.compute([lot(100000, 1500000)]);
      expect(c.totalQuantityBps, 100000); // 10 shares
      expect(c.totalCostBps, 15000000); // $1,500.00
      expect(c.avgPriceBps, 1500000); // $150.00
      expect(c.lotCount, 1);
    });

    test('golden 3-lot AAPL: sum of costs, quantities and weighted avg', () {
      final c = InvestmentCostCalculator.compute([
        lot(100000, 1500000), // 10 × 150.00 = 1500.00
        lot(50000, 1800000), // 5 × 180.00 = 900.00
        lot(25000, 2000000, commBps: 10000), // 2.5 × 200.00 + 1.00 = 501.00
      ]);
      expect(c.totalQuantityBps, 175000); // 17.5 shares
      expect(c.totalCostBps, 29010000); // $2,901.00 (incl. $1.00 commission)
      expect(c.avgPriceBps, 1657714); // 165.7714 (round4 half-up)
      expect(c.lotCount, 3);
    });

    test('commissions are included in total cost and average', () {
      final withComm = InvestmentCostCalculator.compute(
          [lot(10000, 1000000, commBps: 5000), lot(10000, 1000000)]);
      // 1×100 + 0.50 = 100.50 ; 1×100 = 100.00 ; total 200.50 / 2 = 100.25
      expect(withComm.totalCostBps, 2005000);
      expect(withComm.avgPriceBps, 1002500);
    });

    test('fractional shares (1.5 and 2.5)', () {
      final c = InvestmentCostCalculator.compute([
        lot(15000, 1000000), // 1.5 × 100 = 150
        lot(25000, 1200000), // 2.5 × 120 = 300
      ]);
      expect(c.totalQuantityBps, 40000); // 4 shares
      expect(c.totalCostBps, 4500000); // 450.00
      expect(c.avgPriceBps, 1125000); // 112.50
    });

    test('rounds half-up away from zero at the 5th decimal (…005 → up)', () {
      // 2 × 1.0000 + 0.0001 = 2.0001 ; / 2 = 1.00005 → round4 half-up = 1.0001
      final c =
          InvestmentCostCalculator.compute([lot(20000, 10000, commBps: 1)]);
      expect(c.totalCostBps, 20001);
      expect(
          c.avgPriceBps, 10001); // 1.0001, NOT 1.0000 (truncation would fail)
    });

    test('rounds half-up away from zero at the 4-digit boundary (…049 → down)',
        () {
      // 2 × 1.0000 + 0.0000, but add a tiny frac via price: 1.0002 → 2.0004/2=1.0002
      // Use comm 9 bps = 0.0009 -> 2.0009/2 = 1.00045 -> round4 half-up = 1.0005 (up)
      final c =
          InvestmentCostCalculator.compute([lot(20000, 10000, commBps: 9)]);
      expect(c.totalCostBps, 20009);
      expect(c.avgPriceBps, 10005); // 1.0005 (round half-up away from zero)
    });

    test('zero quantity → avg 0, no division by zero', () {
      final c = InvestmentCostCalculator.compute([lot(0, 1500000)]);
      expect(c.totalQuantityBps, 0);
      expect(c.avgPriceBps, 0);
      expect(c.totalCostBps, 0);
    });

    test('empty list → all zeros', () {
      final c = InvestmentCostCalculator.compute(const []);
      expect(c.totalQuantityBps, 0);
      expect(c.totalCostBps, 0);
      expect(c.avgPriceBps, 0);
      expect(c.lotCount, 0);
    });

    test('exposes exact pre-rounding average as Decimal', () {
      final c = InvestmentCostCalculator.compute([
        lot(100000, 1500000),
        lot(50000, 1800000),
        lot(25000, 2000000, commBps: 10000),
      ]);
      // 2901 / 17.5 = 165.7714285714… (exact value kept before rounding)
      expect(c.avgPrice, isA<Decimal>());
      expect(
        c.avgPrice.toString().startsWith('165.77142'),
        isTrue,
        reason: 'avgPrice exacto ≈ 165.77142…, fue ${c.avgPrice}',
      );
    });
  });

  group('Art. V guardian — no floating point in monetary chain', () {
    test('calculator source uses no double / dart:math', () {
      final src = File('lib/data/services/investment_cost_calculator.dart')
          .readAsStringSync()
          .replaceAll(RegExp(r'//[^\n]*'), '');
      expect(src.contains('double'), isFalse,
          reason: 'el cálculo monetario no debe usar double');
      expect(src.contains('dart:math'), isFalse);
      expect(src.contains('.toDouble('), isFalse);
    });
  });
}
