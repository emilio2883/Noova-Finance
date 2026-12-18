import 'package:isar_community/isar.dart';

import '../models/category.dart';
import '../models/holding.dart';
import '../models/investment_lot.dart';
import '../models/transaction.dart';
import 'investment_cost_calculator.dart';

/// Keeps the derived `Holding` aggregate consistent with its lots.
///
/// The lot is the source of truth; `Holding.quantityBps` / `avgCostBps` /
/// `investedBps` are a materialized cache recomputed after every mutation.
/// Each mutation runs in a single `writeTxn` so lot + aggregate stay atomic.
///
/// `investedBps` stores the EXACT total cost (Σ cost_lote in bps), never
/// `qty * avg` — so portfolio P&L does not drift from the rounded average.
class HoldingLotsService {
  final Isar _isar;
  HoldingLotsService(this._isar);

  /// Insert a manual lot and recompute the holding aggregate.
  Future<InvestmentLot> addLot(InvestmentLot lot) async {
    lot.remainingQtyBps = lot.quantityBps; // v1: nothing consumed (FIFO later)
    if (lot.origin != 'migrated') lot.origin = 'manual';
    await _isar.writeTxn(() async {
      lot.id = await _isar.investmentLots.put(lot);
      await _recomputeIn(lot.holdingId);
      if (lot.origin != 'migrated') await _syncCashMovement(lot);
    });
    return lot;
  }

  /// Update an existing lot and recompute its holding aggregate.
  Future<void> updateLot(InvestmentLot lot) async {
    lot.remainingQtyBps = lot.quantityBps;
    await _isar.writeTxn(() async {
      await _isar.investmentLots.put(lot);
      await _recomputeIn(lot.holdingId);
      if (lot.origin != 'migrated') await _syncCashMovement(lot);
    });
  }

  /// Delete a lot and recompute its holding aggregate (0/0 if none remain).
  Future<void> deleteLot(int lotId) async {
    await _isar.writeTxn(() async {
      final lot = await _isar.investmentLots.get(lotId);
      if (lot == null) return;
      final holdingId = lot.holdingId;
      await _isar.investmentLots.delete(lotId);
      await _deleteCashMovement(lotId);
      await _recomputeIn(holdingId);
    });
  }

  /// Recompute and persist the holding aggregate from its current lots.
  Future<void> recomputeHolding(int holdingId) async {
    await _isar.writeTxn(() => _recomputeIn(holdingId));
  }

  /// Mirror a lot purchase as a cash transfer to the investment asset.
  ///
  /// It is a transfer (not a P&L expense): cash decreases and the holding's
  /// cost basis increases by the same amount, so net worth does not change
  /// artificially and the purchase never inflates "Gastos" or reduces
  /// "Utilidad". Editing/deleting the lot keeps the linked movement in sync
  /// via `importHash = LOT|<lotId>` (idempotent, no duplicates).
  Future<void> _syncCashMovement(InvestmentLot lot) async {
    final amountBps =
        lot.quantityBps * lot.pricePerShareBps ~/ 10000 + lot.commissionBps;
    if (amountBps <= 0) return;
    final category = await _investmentCategory();
    final hash = 'LOT|${lot.id}';
    final existing = await _isar.transactions
        .filter()
        .importHashEqualTo(hash)
        .findFirst();
    final t =
        existing ??
        Transaction(
          date: lot.purchaseDate,
          amountBps: amountBps,
          type: TransactionType.expense,
          categoryId: category.id,
          description: 'Compra ${lot.ticker}',
          isTransfer: true,
          holdingId: lot.holdingId,
          importHash: hash,
        );
    t
      ..date = lot.purchaseDate
      ..amountBps = amountBps
      ..type = TransactionType.expense
      ..categoryId = category.id
      ..description = 'Compra ${lot.ticker}'
      ..isTransfer = true
      ..holdingId = lot.holdingId
      ..importHash = hash;
    await _isar.transactions.put(t);
  }

  Future<void> _deleteCashMovement(int lotId) async {
    final t = await _isar.transactions
        .filter()
        .importHashEqualTo('LOT|$lotId')
        .findFirst();
    if (t != null) await _isar.transactions.delete(t.id);
  }

  Future<Category> _investmentCategory() async {
    final existing = await _isar.categorys
        .filter()
        .importKeyEqualTo('__investment_cost__')
        .findFirst();
    if (existing != null) return existing;
    final cat = Category(name: 'Inversiones', type: TransactionType.expense)
      ..isGroup = false
      ..isVariable = false
      ..isActive = true
      ..order = 960
      ..importKey = '__investment_cost__';
    cat.id = await _isar.categorys.put(cat);
    return cat;
  }

  /// Compute lots -> aggregate and write it onto the holding. MUST be called
  /// inside an open write transaction.
  Future<LotCost> _recomputeIn(int holdingId) async {
    final lots = await _isar.investmentLots
        .filter()
        .holdingIdEqualTo(holdingId)
        .findAll();
    final cost = InvestmentCostCalculator.compute(lots);
    final holding = await _isar.holdings.get(holdingId);
    if (holding != null) {
      holding
        ..quantityBps = cost.totalQuantityBps
        ..avgCostBps = cost.avgPriceBps
        ..investedBps = cost.lotCount > 0 ? cost.totalCostBps : 0;
      await _isar.holdings.put(holding);
    }
    return cost;
  }
}
