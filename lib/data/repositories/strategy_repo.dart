import 'package:isar_community/isar.dart';

import '../models/strategy.dart';

/// CRUD + queries for [Strategy] scenarios of a loan.
class StrategyRepository {
  final Isar _isar;
  StrategyRepository(this._isar);

  Future<int> insert(Strategy strategy) =>
      _isar.writeTxn(() => _isar.strategys.put(strategy));

  Future<void> update(Strategy strategy) =>
      _isar.writeTxn(() => _isar.strategys.put(strategy));

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.strategys.delete(id));

  Future<Strategy?> getById(int id) => _isar.strategys.get(id);

  /// Strategies of one loan.
  Future<List<Strategy>> byLoan(int loanId) =>
      _isar.strategys.filter().loanIdEqualTo(loanId).findAll();

  Future<List<Strategy>> getAll() => _isar.strategys.where().findAll();
}
