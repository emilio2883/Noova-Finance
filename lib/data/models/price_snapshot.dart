import 'package:isar_community/isar.dart';

part 'price_snapshot.g.dart';

/// Latest/cached market price for a ticker.
@collection
class PriceSnapshot {
  Id id = Isar.autoIncrement;

  @Index()
  String ticker;

  int priceBps;

  /// Daily change percent in ten-thousandths (e.g. 1.25% -> 125).
  int changePctBps;

  String currency;
  DateTime asOf = DateTime.now();

  PriceSnapshot({
    this.ticker = '',
    this.priceBps = 0,
    this.changePctBps = 0,
    this.currency = 'USD',
  });
}
