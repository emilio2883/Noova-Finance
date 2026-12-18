import 'package:isar_community/isar.dart';

part 'investment_lot.g.dart';

/// A single purchase (lot) of a ticker. An asset (`Holding`) has 1..N lots.
///
/// Money and quantities are ALWAYS stored as exact integers in ten-thousandths
/// (bps, 1/10 000). NEVER use `double`/float for monetary math (Art. V).
///
/// The lot is the source of truth; `Holding.quantityBps`/`avgCostBps`/
/// `investedBps` become a derived, materialized cache recomputed from lots.
@collection
class InvestmentLot {
  Id id = Isar.autoIncrement;

  /// Logical FK to [Holding.id]. Composite index (holdingId, purchaseDate)
  /// gives deterministic date ordering, ready for a future FIFO/P&L spec.
  @Index(composite: [CompositeIndex('purchaseDate')])
  int holdingId = 0;

  /// Denormalized UPPERCASE ticker for queries/editing by ticker.
  String ticker = '';

  /// Purchase date (defines FIFO order in a future change).
  DateTime purchaseDate = DateTime.now();

  /// Shares bought, in ten-thousandths (fractions allowed, e.g. 1.5 -> 15000).
  int quantityBps = 0;

  /// Price per share, in ten-thousandths of the currency.
  int pricePerShareBps = 0;

  /// Operation commission (optional), in ten-thousandths of the currency.
  int commissionBps = 0;

  /// Currency of the lot (inherits the asset currency; no FX in v1).
  String currency = 'USD';

  /// 'manual' (user added) | 'migrated' (initial lot created by the migration).
  String origin = 'manual';

  /// Creation audit timestamp.
  DateTime createdAt = DateTime.now();

  /// Reserved for future FIFO/P&L. In v1 the service keeps it == quantityBps.
  int remainingQtyBps = 0;

  InvestmentLot({
    this.holdingId = 0,
    this.ticker = '',
    this.quantityBps = 0,
    this.pricePerShareBps = 0,
    this.commissionBps = 0,
    this.currency = 'USD',
    this.origin = 'manual',
    this.remainingQtyBps = 0,
  });
}
