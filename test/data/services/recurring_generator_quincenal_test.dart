import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/repositories/recurring_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/data/services/recurring_generator.dart';

void main() {
  late Isar isar;
  late TransactionRepository txnRepo;
  late RecurringRepository recRepo;
  late RecurringGenerator gen;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [TransactionSchema, CategorySchema, RecurringRuleSchema],
      directory: Directory.systemTemp.path,
      name: 'gen_quincenal_${DateTime.now().millisecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() async {
      await isar.transactions.clear();
      await isar.categorys.clear();
      await isar.recurringRules.clear();
    });
    txnRepo = TransactionRepository(isar);
    recRepo = RecurringRepository(isar);
    gen = RecurringGenerator(recRepo, txnRepo);
  });

  tearDownAll(() async => isar.close());

  Future<void> seedQuincenal() async {
    final catId = await isar.writeTxn(
      () => isar.categorys.put(
        Category(name: 'Salario', type: TransactionType.income),
      ),
    );
    await isar.writeTxn(
      () => isar.recurringRules.put(
        RecurringRule(
          categoryId: catId,
          amountBps: 100000,
          frequency: RecurringFrequency.quincenal,
          type: TransactionType.income,
          activationDay: 1,
          startDate: DateTime(2026, 1, 1),
        ),
      ),
    );
  }

  test('generates day 1 and 16 (two per month) and is idempotent', () async {
    await seedQuincenal();
    final generated = await gen.generateDue(now: DateTime(2026, 3, 20, 12));
    expect(generated, 2);
    final days =
        (await isar.transactions.where().findAll())
            .map((t) => t.date.day)
            .toList()
          ..sort();
    expect(days, [1, 16]);

    // Re-running the same month generates nothing new.
    final again = await gen.generateDue(now: DateTime(2026, 3, 25, 12));
    expect(again, 0);
  });

  test('before day 16 generates only day 1', () async {
    await seedQuincenal();
    final generated = await gen.generateDue(now: DateTime(2026, 3, 10, 12));
    expect(generated, 1);
    final txns = await isar.transactions.where().findAll();
    expect(txns.single.date.day, 1);
  });
}
