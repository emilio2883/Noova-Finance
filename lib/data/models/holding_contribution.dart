import 'package:isar_community/isar.dart';

part 'holding_contribution.g.dart';

/// Log of cash contributions into a holding (mainly nav/funds).
@collection
class HoldingContribution {
  Id id = Isar.autoIncrement;

  @Index()
  int holdingId;

  DateTime date = DateTime.now();

  /// Cash amount contributed (bps).
  int amountBps;

  /// Units bought = amount / unit value (bps).
  int unitsBps;

  /// Unit value used at that contribution (bps).
  int navBps;

  HoldingContribution({
    this.holdingId = 0,
    this.amountBps = 0,
    this.unitsBps = 0,
    this.navBps = 0,
  });
}
