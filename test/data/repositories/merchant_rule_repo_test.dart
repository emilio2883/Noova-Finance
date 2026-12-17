import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:noova_finance/data/models/merchant_rule.dart';
import 'package:noova_finance/data/repositories/merchant_rule_repo.dart';

void main() {
  late Isar isar;
  late MerchantRuleRepository repo;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    isar = await Isar.open(
      [MerchantRuleSchema],
      directory: Directory.systemTemp.path,
      name: 'test_merchant_rules_\${DateTime.now().microsecondsSinceEpoch}',
    );
    repo = MerchantRuleRepository(isar);
  });

  tearDown(() => isar.close(deleteFromDisk: true));

  test('CRUD + ordering by priority', () async {
    final low = MerchantRule(pattern: 'rey', categoryId: 1, priority: 3);
    final high = MerchantRule(pattern: 'starbucks', categoryId: 2, priority: 10);
    await repo.insert(low);
    await repo.insert(high);
    var all = await repo.getAll();
    expect(all.map((r) => r.pattern).toList(), ['starbucks', 'rey']);

    high.priority = 1;
    await repo.update(high);
    all = await repo.getAll();
    expect(all.map((r) => r.pattern).toList(), ['rey', 'starbucks']);

    await repo.delete(low.id);
    all = await repo.getAll();
    expect(all.length, 1);
    expect(all.first.pattern, 'starbucks');
  });
}
