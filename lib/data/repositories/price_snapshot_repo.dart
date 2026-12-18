import 'package:isar_community/isar.dart';

import '../models/price_snapshot.dart';

class PriceSnapshotRepository {
  final Isar _isar;
  PriceSnapshotRepository(this._isar);

  Future<List<PriceSnapshot>> getAll() =>
      _isar.priceSnapshots.where().findAll();

  Future<void> insert(PriceSnapshot s) =>
      _isar.writeTxn(() => _isar.priceSnapshots.put(s));

  /// Latest snapshot per ticker.
  Future<Map<String, PriceSnapshot>> latestAll() async {
    final all = await _isar.priceSnapshots.where().findAll();
    final map = <String, PriceSnapshot>{};
    for (final s in all) {
      final cur = map[s.ticker];
      if (cur == null || s.asOf.isAfter(cur.asOf)) map[s.ticker] = s;
    }
    return map;
  }

  Future<PriceSnapshot?> latestFor(String ticker) async {
    final list = await _isar.priceSnapshots
        .filter()
        .tickerEqualTo(ticker.toUpperCase())
        .findAll();
    if (list.isEmpty) return null;
    list.sort((a, b) => b.asOf.compareTo(a.asOf));
    return list.first;
  }
}
