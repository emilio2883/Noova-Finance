import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:noova_finance/data/models/merchant_rule.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/repositories/merchant_rule_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/data/services/merchant_categorizer.dart';

void main() {
  late Isar isar;
  late MerchantRuleRepository rules;
  late MerchantCategorizer categorizer;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [MerchantRuleSchema, TransactionSchema],
      directory: Directory.systemTemp.path,
      name: 'test_capture_cat_${DateTime.now().microsecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() => isar.clear());
    rules = MerchantRuleRepository(isar);
    categorizer = MerchantCategorizer(rules, TransactionRepository(isar));
  });

  test('rule match suggests category', () async {
    await rules.insert(MerchantRule(
        pattern: 'starbucks', categoryId: 7, priority: 10));
    final r = await categorizer.categorize('Starbucks');
    expect(r.categoryId, 7);
    expect(r.ruleId, isNotNull);
  });

  test('unknown merchant -> null (Por categorizar)', () async {
    final r = await categorizer.categorize('Comercio Desconocido XYZ');
    expect(r.categoryId, isNull);
  });
}
