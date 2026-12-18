import 'package:isar_community/isar.dart';

import '../models/retirement_holding.dart';
import '../models/retirement_product.dart';
import '../models/retirement_profile.dart';
import '../models/retirement_scenario.dart';

class RetirementProfileRepository {
  final Isar _isar;
  RetirementProfileRepository(this._isar);

  Future<RetirementProfile?> getActive() async {
    final all = await _isar.retirementProfiles.where().findAll();
    if (all.isEmpty) return null;
    all.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return all.first;
  }

  Future<int> save(RetirementProfile p) {
    p
      ..updatedAt = DateTime.now()
      ..isActive = true;
    return _isar.writeTxn(() => _isar.retirementProfiles.put(p));
  }

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.retirementProfiles.delete(id));
}

class RetirementProductRepository {
  final Isar _isar;
  RetirementProductRepository(this._isar);

  Future<List<RetirementProduct>> getAll() async {
    final list = await _isar.retirementProducts.where().findAll();
    list.sort((a, b) => a.id.compareTo(b.id));
    return list;
  }

  Future<int> count() => _isar.retirementProducts.count();

  Future<void> insert(RetirementProduct p) =>
      _isar.writeTxn(() => _isar.retirementProducts.put(p));

  Future<void> putAll(List<RetirementProduct> products) =>
      _isar.writeTxn(() => _isar.retirementProducts.putAll(products));

  Future<RetirementProduct?> byId(int id) =>
      _isar.retirementProducts.get(id);
}

class RetirementScenarioRepository {
  final Isar _isar;
  RetirementScenarioRepository(this._isar);

  Future<List<RetirementScenario>> byProfile(int profileId) async {
    final list = await _isar.retirementScenarios
        .filter()
        .profileIdEqualTo(profileId)
        .findAll();
    list.sort((a, b) => a.nombre.index.compareTo(b.nombre.index));
    return list;
  }

  Future<void> saveAll(int profileId, List<RetirementScenario> list) async {
    await _isar.writeTxn(() async {
      await _isar.retirementScenarios
          .filter()
          .profileIdEqualTo(profileId)
          .deleteAll();
      for (final s in list) {
        s.profileId = profileId;
      }
      await _isar.retirementScenarios.putAll(list);
    });
  }

  Future<void> deleteByProfile(int profileId) => _isar.writeTxn(
      () => _isar.retirementScenarios
          .filter()
          .profileIdEqualTo(profileId)
          .deleteAll());
}

class RetirementHoldingRepository {
  final Isar _isar;
  RetirementHoldingRepository(this._isar);

  Future<List<RetirementHolding>> byProfile(int profileId) async {
    final list = await _isar.retirementHoldings
        .filter()
        .profileIdEqualTo(profileId)
        .findAll();
    return list;
  }

  Future<int> insert(RetirementHolding h) =>
      _isar.writeTxn(() => _isar.retirementHoldings.put(h));

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.retirementHoldings.delete(id));
}
