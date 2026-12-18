import 'package:isar_community/isar.dart';

import '../models/holding.dart';

class HoldingRepository {
  final Isar _isar;
  HoldingRepository(this._isar);

  Future<List<Holding>> getAll() => _isar.holdings.where().findAll();
  Future<Holding?> getById(int id) => _isar.holdings.get(id);
  Future<int> insert(Holding h) => _isar.writeTxn(() => _isar.holdings.put(h));
  Future<void> update(Holding h) => _isar.writeTxn(() => _isar.holdings.put(h));
  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.holdings.delete(id));
}
