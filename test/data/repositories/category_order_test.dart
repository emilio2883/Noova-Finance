import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';

void main() {
  late Isar isar;
  late CategoryRepository repo;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    isar = await Isar.open(
      [CategorySchema],
      directory: Directory.systemTemp.path,
      name: 'test_cat_order_${DateTime.now().microsecondsSinceEpoch}',
    );
    repo = CategoryRepository(isar);
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
  });

  test(
    'getLeaves: favoritas primero, luego alfabético (sin acentos)',
    () async {
      Future<void> put(Category c) =>
          isar.writeTxn(() => isar.categorys.put(c));
      await put(
        Category(
          name: 'Transporte',
          type: TransactionType.expense,
          isGroup: true,
        ),
      );
      await put(
        Category(
          name: 'Zapato',
          type: TransactionType.expense,
          isFavorite: true,
        ),
      );
      await put(Category(name: 'Ácaro', type: TransactionType.expense));
      await put(Category(name: 'Banana', type: TransactionType.expense));
      await put(
        Category(name: 'casa', type: TransactionType.expense),
      ); // minúscula

      final leaves = await repo.getLeaves(TransactionType.expense);
      expect(leaves.map((c) => c.name).toList(), [
        'Zapato',
        'Ácaro',
        'Banana',
        'casa',
      ]);
    },
  );

  test('favoritas siempre por encima aunque el nombre sea mayor', () async {
    Future<void> put(Category c) => isar.writeTxn(() => isar.categorys.put(c));
    await put(Category(name: 'Aaa', type: TransactionType.expense));
    await put(
      Category(name: 'Zzz', type: TransactionType.expense, isFavorite: true),
    );
    final leaves = await repo.getLeaves(TransactionType.expense);
    expect(leaves.first.name, 'Zzz');
    expect(leaves.last.name, 'Aaa');
  });
}
