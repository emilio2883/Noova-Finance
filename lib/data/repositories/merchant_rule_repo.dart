import 'package:isar_community/isar.dart';

import '../models/merchant_rule.dart';

class MerchantRuleRepository {
  final Isar _isar;
  MerchantRuleRepository(this._isar);

  Future<int> insert(MerchantRule r) => _isar.writeTxn(() => _isar.merchantRules.put(r));
  Future<void> update(MerchantRule r) => _isar.writeTxn(() => _isar.merchantRules.put(r));
  Future<void> delete(int id) => _isar.writeTxn(() => _isar.merchantRules.delete(id));
  Future<List<MerchantRule>> getAll() async {
    final list = await _isar.merchantRules.where().findAll();
    list.sort((a, b) => b.priority.compareTo(a.priority));
    return list;
  }
  Future<int> count() => _isar.merchantRules.count();
}
