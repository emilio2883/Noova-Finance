import 'package:isar_community/isar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/budget.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';

void main() {
  late Isar isar;
  late CategoryRepository repo;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    final dir = Directory.systemTemp;
    isar = await Isar.open(
      [
        TransactionSchema,
        CategorySchema,
        RecurringRuleSchema,
        BudgetSchema,
        AppSettingsSchema,
      ],
      directory: dir.path,
      name: 'test_category_\${DateTime.now().millisecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() async {
      await isar.categorys.clear();
      await isar.transactions.clear();
    });
    repo = CategoryRepository(isar);
  });

  test(
      'seedDefaults builds the Categorias tab tree (8 groups + 26 leaves = 34)',
      () async {
    await repo.seedDefaults();
    final all = await repo.getAll();
    expect(all.length, 34);
    final groups = all.where((c) => c.isGroup).length;
    expect(groups, 8);
  });

  test('seedDefaults is idempotent', () async {
    await repo.seedDefaults();
    await repo.seedDefaults();
    final all = await repo.getAll();
    expect(all.length, 34);
  });

  test('seedGeneric builds a clean generic tree (no personal names)', () async {
    await repo.seedGeneric();
    final all = await repo.getAll();
    expect(all.length, 20); // 7 groups + 13 leaves
    expect(all.where((c) => c.isGroup).length, 7);
    expect(all.any((c) => c.name == 'Valeria' || c.name == 'Lala'), isFalse);
    expect((await repo.getActive(TransactionType.income)).length, 2);
  });

  test('seedGeneric english uses English names and is idempotent', () async {
    await repo.seedGeneric(english: true);
    await repo.seedGeneric(english: true);
    final all = await repo.getAll();
    expect(all.length, 20);
    expect(all.map((c) => c.name), contains('Food'));
    expect(all.map((c) => c.name), contains('Groceries'));
    expect(all.map((c) => c.name), isNot(contains('Alimentos')));
  });

  test('getChildren returns subcategories of a principal', () async {
    await repo.seedDefaults();
    final casa =
        (await repo.getAll()).firstWhere((c) => c.name == 'Casa' && c.isGroup);
    final children = await repo.getChildren(casa.id);
    expect(children.length, 4);
    expect(children.map((c) => c.name), contains('Agua IDAAN'));
  });

  test('getActive filters by type and isActive', () async {
    await repo.seedDefaults();
    final income = await repo.getActive(TransactionType.income);
    expect(income.length, 2);
    expect(income.every((c) => c.type == TransactionType.income), isTrue);
  });

  test('getByImportKey finds by Excel row name', () async {
    await repo.seedDefaults();
    final cat = await repo.getByImportKey('Casa - Augusta/GG');
    expect(cat, isNotNull);
    expect(cat!.name, 'Hipoteca Augusta');
  });

  test('hide deactivates but keeps the record', () async {
    await repo.seedDefaults();
    final cat = await repo.getByImportKey('Lala');
    await repo.hide(cat!);
    final hidden = await repo.getById(cat.id);
    expect(hidden!.isActive, isFalse);
  });

  test('changeType migra tipo de la categoría e hijos y sus transacciones',
      () async {
    await repo.seedDefaults();
    final impuestos = (await repo.getAll())
        .firstWhere((c) => c.name == 'Impuestos' && c.isGroup);
    final isr = (await repo.getChildren(impuestos.id))
        .firstWhere((c) => c.name == 'Impuesto Sobre la Renta');
    await isar.writeTxn(() => isar.transactions.put(Transaction(
          date: DateTime(2026, 1, 1),
          amountBps: 10000,
          type: TransactionType.expense,
          categoryId: isr.id,
        )));

    await repo.changeType(impuestos, TransactionType.income);

    final isrAfter = await repo.getById(isr.id);
    expect(isrAfter!.type, TransactionType.income);
    final txns = await isar.transactions.where().findAll();
    expect(txns.single.type, TransactionType.income);
  });

  test('deleteCascade borra categoría, hijos y movimientos en todos los años',
      () async {
    await repo.seedDefaults();
    final casa =
        (await repo.getAll()).firstWhere((c) => c.name == 'Casa' && c.isGroup);
    final child = (await repo.getChildren(casa.id)).first;
    await isar.writeTxn(() async {
      await isar.transactions.put(Transaction(
        date: DateTime(2025, 3, 1),
        amountBps: 100,
        type: TransactionType.expense,
        categoryId: child.id,
      ));
      await isar.transactions.put(Transaction(
        date: DateTime(2026, 8, 16),
        amountBps: 200,
        type: TransactionType.expense,
        categoryId: child.id,
      ));
    });

    final deleted = await repo.deleteCascade(casa.id);

    expect(deleted, 2);
    expect(await repo.getById(casa.id), isNull);
    expect(await repo.getById(child.id), isNull);
    expect((await isar.transactions.where().findAll()).length, 0);
  });
}
