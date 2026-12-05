import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';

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
      name: 'gen_test_${DateTime.now().millisecondsSinceEpoch}',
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

  test('does not duplicate an existing equal movement in the period', () async {
    final now = DateTime(2026, 11, 20, 12);
    final catId = await isar.writeTxn(() => isar.categorys
        .put(Category(name: 'Salario', type: TransactionType.income)));
    await isar.writeTxn(() => isar.recurringRules.put(RecurringRule(
          categoryId: catId,
          amountBps: 28000000,
          frequency: RecurringFrequency.monthly,
          type: TransactionType.income,
          activationDay: 16,
          startDate: DateTime(2026, 1, 1),
          // lastGenerated null on purpose
        )));
    // Existing manual salary for Nov (2nd quincena), not linked to the rule.
    await isar.writeTxn(() => isar.transactions.put(Transaction(
          date: DateTime(2026, 11, 16),
          amountBps: 28000000,
          type: TransactionType.income,
          categoryId: catId,
        )));

    final generated = await gen.generateDue(now: now);
    expect(generated, 0);
    expect(await isar.transactions.count(), 1);
  });

  test('generates when no equal movement exists', () async {
    final now = DateTime(2026, 12, 20, 12);
    final catId = await isar.writeTxn(() => isar.categorys
        .put(Category(name: 'Salario', type: TransactionType.income)));
    await isar.writeTxn(() => isar.recurringRules.put(RecurringRule(
          categoryId: catId,
          amountBps: 28000000,
          frequency: RecurringFrequency.monthly,
          type: TransactionType.income,
          activationDay: 16,
          startDate: DateTime(2026, 1, 1),
        )));
    final generated = await gen.generateDue(now: now);
    expect(generated, 1);
    expect(await isar.transactions.count(), 1);
  });
}
