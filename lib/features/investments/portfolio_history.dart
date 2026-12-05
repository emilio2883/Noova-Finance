import '../../data/models/holding.dart';
import '../../data/models/price_snapshot.dart';

class HistoryPoint {
  final DateTime date;
  final int valueBps;
  const HistoryPoint(this.date, this.valueBps);
}

/// Builds a portfolio market-value series from saved price snapshots.
/// For each snapshot day it uses the latest known price per ticker.
List<HistoryPoint> buildPortfolioHistory(
  List<Holding> holdings,
  List<PriceSnapshot> snapshots,
) {
  if (snapshots.isEmpty || holdings.isEmpty) return const [];
  final sorted = [...snapshots]..sort((a, b) => a.asOf.compareTo(b.asOf));
  final byDay = <String, List<PriceSnapshot>>{};
  for (final s in sorted) {
    final k = '${s.asOf.year}-${s.asOf.month}-${s.asOf.day}';
    byDay.putIfAbsent(k, () => []).add(s);
  }
  final days = byDay.keys.toList()
    ..sort((a, b) => byDay[a]!.first.asOf.compareTo(byDay[b]!.first.asOf));
  final lastPrice = <String, int>{};
  final out = <HistoryPoint>[];
  for (final k in days) {
    for (final s in byDay[k]!) {
      lastPrice[s.ticker.toUpperCase()] = s.priceBps;
    }
    var total = 0;
    for (final h in holdings) {
      total +=
          h.quantityBps * (lastPrice[h.ticker.toUpperCase()] ?? 0) ~/ 10000;
    }
    out.add(HistoryPoint(byDay[k]!.first.asOf, total));
  }
  return out;
}

/// Percent return between first and last point (0 if not computable).
double historyReturnPct(List<HistoryPoint> pts) {
  if (pts.length < 2) return 0;
  final a = pts.first.valueBps;
  final b = pts.last.valueBps;
  if (a <= 0) return 0;
  return (b - a) / a * 100;
}
