import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/features/transaction/providers/transaction_provider.dart';

class _FakeCategoryRepo implements CategoryRepository {
  _FakeCategoryRepo(this.cats);
  final List<Category> cats;
  int _nextId = 100;

  @override
  Future<List<Category>> getAll() async => cats;

  @override
  Future<List<Category>> getActive(TransactionType type) async =>
      cats.where((c) => c.type == type).toList();

  @override
  Future<Category?> getByImportKey(String key) async {
    for (final c in cats) {
      if (c.importKey == key) return c;
    }
    return null;
  }

  @override
  Future<int> insert(Category c) async {
    c.id = _nextId++;
    cats.add(c);
    return c.id;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeTxnRepo implements TransactionRepository {
  _FakeTxnRepo(this.txns);
  final List<Transaction> txns;
  int _nextId = 1000;

  @override
  Future<List<Transaction>> getAll() async => txns;

  @override
  Future<int> insert(Transaction t) async {
    t.id = _nextId++;
    txns.add(t);
    return t.id;
  }

  @override
  Future<void> update(Transaction t) async {}

  @override
  Future<void> delete(int id) async {
    txns.removeWhere((t) => t.id == id);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  test(
    'saveSalaryDeductions creates and then reconciles three deductions',
    () async {
      final cats = <Category>[
        Category(name: 'Salario', type: TransactionType.income)..id = 1,
        Category(name: 'ISR', type: TransactionType.expense)..id = 2,
        Category(name: 'Seguro Social', type: TransactionType.expense)..id = 3,
        Category(name: 'Seguro Educativo', type: TransactionType.expense)
          ..id = 4,
      ];
      final txns = <Transaction>[];
      final container = ProviderContainer(
        overrides: [
          categoryRepoProvider.overrideWith(
            (ref) async => _FakeCategoryRepo(cats),
          ),
          transactionRepoProvider.overrideWith(
            (ref) async => _FakeTxnRepo(txns),
          ),
        ],
      );
      addTearDown(container.dispose);
      final service = container.read(transactionServiceProvider);
      final salary = Transaction(
        date: DateTime(2026, 12, 19),
        amountBps: 100000000,
        type: TransactionType.income,
        categoryId: 1,
      )..id = 1;

      await service.saveSalaryDeductions(
        salary: salary,
        isr: Decimal.fromInt(100),
        social: Decimal.fromInt(50),
        education: Decimal.fromInt(25),
      );
      final deductions = txns
          .where((t) => t.type == TransactionType.expense)
          .toList();
      expect(deductions, hasLength(3));
      expect(
        deductions.map((t) => t.amountBps),
        containsAll([1000000, 500000, 250000]),
      );

      await service.saveSalaryDeductions(
        salary: salary,
        isr: Decimal.fromInt(120),
        social: Decimal.zero,
        education: Decimal.fromInt(25),
      );
      final after = txns
          .where((t) => t.type == TransactionType.expense)
          .toList();
      expect(after, hasLength(2));
      expect(after.map((t) => t.amountBps), containsAll([1200000, 250000]));
    },
  );
}
