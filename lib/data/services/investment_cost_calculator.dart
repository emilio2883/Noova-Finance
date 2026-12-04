import 'package:decimal/decimal.dart';

import '../models/investment_lot.dart';

/// Derived weighted-average cost for a set of lots. NOT persisted as a row:
/// it is recomputed from the lot entity (the source of truth).
///
/// All money/quantities are integers in ten-thousandths (bps). The single
/// rounding rule of this feature lives here: `avgPriceBps` is the weighted
/// average rounded half-up (away from zero) to 4 decimals
/// (`package:decimal`'s `Rational.round`, which is half away from zero).
class LotCost {
  /// Σ lot.quantityBps (ten-thousandths of a share).
  final int totalQuantityBps;

  /// Σ cost_lote in bps, exact (NOT reconstructed from the rounded average).
  final int totalCostBps;

  /// round4(totalCost / totalQuantity) in bps; 0 when quantity == 0.
  final int avgPriceBps;

  /// Exact pre-rounding average (for display/tests).
  final Decimal avgPrice;

  /// Number of lots aggregated.
  final int lotCount;

  const LotCost({
    required this.totalQuantityBps,
    required this.totalCostBps,
    required this.avgPriceBps,
    required this.avgPrice,
    required this.lotCount,
  });

  /// Empty aggregate (no lots).
  static LotCost get empty => LotCost(
        totalQuantityBps: 0,
        totalCostBps: 0,
        avgPriceBps: 0,
        avgPrice: Decimal.zero,
        lotCount: 0,
      );
}

/// Pure, Decimal-only cost calculator. NEVER uses `double` (Constitution Art. V).
class InvestmentCostCalculator {
  const InvestmentCostCalculator._();

  /// Computes total cost, total quantity and weighted-average price from lots.
  ///
  /// cost_lote = (qty)·(price) + commission   (Decimal, all amounts /10^4)
  /// totalCost = Σ cost_lote                   (exact Decimal)
  /// totalQty  = Σ qty
  /// avgPrice  = totalCost / totalQty          (0 if totalQty == 0)
  static LotCost compute(Iterable<InvestmentLot> lots) {
    var totalCost = Decimal.zero;
    var totalQty = Decimal.zero;
    var n = 0;
    for (final lot in lots) {
      final qty = _fromBps(lot.quantityBps);
      final price = _fromBps(lot.pricePerShareBps);
      final commission = _fromBps(lot.commissionBps);
      totalCost += qty * price + commission;
      totalQty += qty;
      n++;
    }

    // Costs/quantities are exact at 4 decimals; shifting then rounding to an
    // integer bps is lossless and avoids any drift.
    final totalCostBps = totalCost.shift(4).round().toBigInt().toInt();
    final totalQuantityBps = totalQty.shift(4).round().toBigInt().toInt();

    var avgPriceBps = 0;
    var avgPrice = Decimal.zero;
    if (totalQty != Decimal.zero) {
      // round4 half-up of (totalCost*10^4)/totalQty, done exactly on Rational.
      avgPriceBps = (totalCost.shift(4) / totalQty).round().toInt();
      avgPrice = (totalCost / totalQty).toDecimal(scaleOnInfinitePrecision: 12);
    }

    return LotCost(
      totalQuantityBps: totalQuantityBps,
      totalCostBps: totalCostBps,
      avgPriceBps: avgPriceBps,
      avgPrice: avgPrice,
      lotCount: n,
    );
  }

  /// Integer bps -> Decimal (divide by 10^4) without floating point.
  static Decimal _fromBps(int bps) => Decimal.fromInt(bps).shift(-4);
}
