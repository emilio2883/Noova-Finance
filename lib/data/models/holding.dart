import 'package:isar_community/isar.dart';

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

  /// 'market' | 'nav' | 'manual'
  String valuationMode = 'market';

  /// nav mode: current fund unit value (VNA) and when it was updated.
  int navBps = 0;
  DateTime? navUpdatedAt;

  /// manual mode: current total value of the position.
  int manualValueBps = 0;
  DateTime? manualUpdatedAt;

  /// Capital aportado (for P&L in nav/manual). 0 = unknown.
  int investedBps = 0;

  Holding({
    this.ticker = '',
    this.name = '',
    this.assetClass = 'Acciones',
    this.quantityBps = 0,
    this.avgCostBps = 0,
    this.currency = 'USD',
    this.broker,
    this.valuationMode = 'market',
    this.navBps = 0,
    this.navUpdatedAt,
    this.manualValueBps = 0,
    this.manualUpdatedAt,
    this.investedBps = 0,
  });
}
