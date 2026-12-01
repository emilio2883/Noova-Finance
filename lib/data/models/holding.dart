import 'package:isar/isar.dart';

part 'holding.g.dart';

/// An investment position (stock/ETF/crypto). STOCK (wealth), not flow.
@collection
class Holding {
  Id id = Isar.autoIncrement;

  String ticker;
  String name;
  String assetClass;

  /// Quantity in ten-thousandths (e.g. 1.5 shares -> 15000).
  int quantityBps;

  /// Average cost per unit in ten-thousandths.
  int avgCostBps;

  String currency;
  String? broker;
  DateTime createdAt = DateTime.now();

  Holding({
    this.ticker = '',
    this.name = '',
    this.assetClass = 'Acciones',
    this.quantityBps = 0,
    this.avgCostBps = 0,
    this.currency = 'USD',
    this.broker,
  });
}
