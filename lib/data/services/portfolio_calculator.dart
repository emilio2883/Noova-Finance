import '../models/holding.dart';
import '../models/price_snapshot.dart';

/// One holding's valuation at the latest price (all money in bps).
class HoldingValuation {
  final Holding holding;
  final int priceBps;
  final int marketValueBps;
  final int costBasisBps;
  final int pnlBps;
  final double weight; // 0..1 of portfolio market value

  const HoldingValuation({
    required this.holding,
    required this.priceBps,
    required this.marketValueBps,
    required this.costBasisBps,
    required this.pnlBps,
    required this.weight,
  });

  double get pnlPct =>
      costBasisBps <= 0 ? 0 : (pnlBps / costBasisBps) * 100;
}

/// Aggregated portfolio metrics (pure, Decimal-safe via integer bps).
class PortfolioSummary {
  final List<HoldingValuation> valuations;
  final int marketValueBps;
  final int costBasisBps;
  final int pnlBps;
  final double pnlPct;
  final Map<String, int> allocationByClass; // assetClass -> marketValue bps
  final double dayChangePct;
  final int dayChangeBps; // estimated $ change from price moves today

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
  /// Computes valuations and totals. [prices] keyed by UPPERCASE ticker.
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
      final snap = prices[h.ticker.toUpperCase()];
      final price = snap?.priceBps ?? 0;
      final mv = h.quantityBps * price ~/ 10000;
      final cb = h.quantityBps * h.avgCostBps ~/ 10000;
      total += mv;
      cost += cb;
      dayBps += mv * (snap?.changePctBps ?? 0) ~/ 10000;
      alloc[h.assetClass] = (alloc[h.assetClass] ?? 0) + mv;
      vals.add(HoldingValuation(
        holding: h,
        priceBps: price,
        marketValueBps: mv,
        costBasisBps: cb,
        pnlBps: mv - cb,
        weight: 0,
      ));
    }
    final weighted = vals
        .map((v) => HoldingValuation(
              holding: v.holding,
              priceBps: v.priceBps,
              marketValueBps: v.marketValueBps,
              costBasisBps: v.costBasisBps,
              pnlBps: v.pnlBps,
              weight: total <= 0 ? 0 : v.marketValueBps / total,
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
