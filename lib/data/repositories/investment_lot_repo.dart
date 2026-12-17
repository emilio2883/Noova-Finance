import 'package:isar_community/isar.dart';

import '../models/investment_lot.dart';

/// CRUD + queries for [InvestmentLot]. Lots for a holding are returned in
/// deterministic purchase-date order (ready for a future FIFO/P&L change).
class InvestmentLotRepository {
  final Isar _isar;
  InvestmentLotRepository(this._isar);

  Future<int> insert(InvestmentLot lot) =>
      _isar.writeTxn(() => _isar.investmentLots.put(lot));

  Future<void> update(InvestmentLot lot) =>
      _isar.writeTxn(() => _isar.investmentLots.put(lot));

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.investmentLots.delete(id));

  Future<InvestmentLot?> getById(int id) => _isar.investmentLots.get(id);

  /// Lots of one holding, ordered by purchase date ascending.
  Future<List<InvestmentLot>> byHolding(int holdingId) => _isar.investmentLots
      .filter()
      .holdingIdEqualTo(holdingId)
      .sortByPurchaseDate()
      .findAll();

  Future<List<InvestmentLot>> getAll() =>
      _isar.investmentLots.where().findAll();
}
