import '../models/holding.dart';
import '../models/price_snapshot.dart';

/// One holding's valuation (all money in bps), resolved by valuationMode.
class HoldingValuation {
  final Holding holding;
  final String mode; // 'market' | 'nav' | 'manual'
  final int priceBps; // market: last price; nav: unit value; manual: total
  final int marketValueBps;
  final int costBasisBps;
  final int pnlBps;
  final double weight; // 0..1 of portfolio market value
  final bool costKnown;

  const HoldingValuation({
    required this.holding,
    required this.mode,
    required this.priceBps,
    required this.marketValueBps,
    required this.costBasisBps,
    required this.pnlBps,
    required this.weight,
    required this.costKnown,
  });

  double get pnlPct =>
      costKnown && costBasisBps > 0 ? (pnlBps / costBasisBps) * 100 : 0;
}

/// Aggregated portfolio metrics (pure, Decimal-safe via integer bps).
class PortfolioSummary {
  final List<HoldingValuation> valuations;
  final int marketValueBps;
  final int costBasisBps;
  final int pnlBps;
  final double pnlPct;
  final Map<String, int> allocationByClass;
  final double dayChangePct;
  final int dayChangeBps;

  const PortfolioSummary({
    required this.valuations,
    required this.marketValueBps,
    required this.costBasisBps,
    required this.pnlBps,
    required this.pnlPct,
    required this.allocationByClass,
    required this.dayChangePct,
    required this.dayChangeBps,
  });

  static const empty = PortfolioSummary(
    valuations: [],
    marketValueBps: 0,
    costBasisBps: 0,
    pnlBps: 0,
    pnlPct: 0,
    allocationByClass: {},
    dayChangePct: 0,
    dayChangeBps: 0,
  );
}

class PortfolioCalculator {
  /// Computes valuations and totals. [prices] (keyed by UPPERCASE ticker) is
  /// only used for 'market' holdings; 'nav'/'manual' never touch the network.
  static PortfolioSummary compute(
    List<Holding> holdings,
    Map<String, PriceSnapshot> prices,
  ) {
    final vals = <HoldingValuation>[];
    var total = 0;
    var cost = 0;
    var dayBps = 0;
    final alloc = <String, int>{};
    for (final h in holdings) {
      final mode = h.valuationMode;
      final snap = prices[h.ticker.toUpperCase()];
      int value;
      int priceRef;
      if (mode == 'manual') {
        value = h.manualValueBps;
        priceRef = h.manualValueBps;
      } else if (mode == 'nav') {
        value = h.quantityBps * h.navBps ~/ 10000;
        priceRef = h.navBps;
      } else {
        priceRef = snap?.priceBps ?? 0;
        value = h.quantityBps * priceRef ~/ 10000;
        dayBps += value * (snap?.changePctBps ?? 0) ~/ 10000;
      }
      final cb = h.investedBps > 0
          ? h.investedBps
          : h.quantityBps * h.avgCostBps ~/ 10000;
      total += value;
      cost += cb;
      alloc[h.assetClass] = (alloc[h.assetClass] ?? 0) + value;
      vals.add(HoldingValuation(
        holding: h,
        mode: mode,
        priceBps: priceRef,
        marketValueBps: value,
        costBasisBps: cb,
        pnlBps: value - cb,
        weight: 0,
        costKnown: cb > 0,
      ));
    }
    final weighted = vals
        .map((v) => HoldingValuation(
              holding: v.holding,
              mode: v.mode,
              priceBps: v.priceBps,
              marketValueBps: v.marketValueBps,
              costBasisBps: v.costBasisBps,
              pnlBps: v.pnlBps,
              weight: total <= 0 ? 0 : v.marketValueBps / total,
              costKnown: v.costKnown,
            ))
        .toList();
    final pnl = total - cost;
    final dayPct = total <= 0 ? 0.0 : (dayBps / total) * 100;
    return PortfolioSummary(
      valuations: weighted,
      marketValueBps: total,
      costBasisBps: cost,
      pnlBps: pnl,
      pnlPct: cost <= 0 ? 0.0 : (pnl / cost) * 100,
      allocationByClass: alloc,
      dayChangePct: dayPct,
      dayChangeBps: dayBps,
    );
  }
}
