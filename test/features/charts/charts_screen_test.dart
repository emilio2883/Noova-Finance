import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/features/charts/charts_screen.dart';

import '../../support/l10n.dart';

class _FakeCategoryRepo implements CategoryRepository {
  final List<Category> cats;
  _FakeCategoryRepo(this.cats);
  @override
  Future<List<Category>> getAll() async => cats;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeTxnRepo implements TransactionRepository {
  final List<Transaction> txns;
  _FakeTxnRepo(this.txns);
  @override
  Future<List<Transaction>> getAll() async => txns;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

Future<void> _frames(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Widget _app({required List<Transaction> txns, required List<Category> cats}) {
  return ProviderScope(
    overrides: [
      categoryRepoProvider.overrideWith((ref) async => _FakeCategoryRepo(cats)),
      transactionRepoProvider.overrideWith((ref) async => _FakeTxnRepo(txns)),
    ],
    child: wrapL10n(const ChartsScreen(), theme: NoovaTheme.lightTheme),
  );
}

void _tallViewport(WidgetTester t) {
  t.view.physicalSize = const Size(1200, 5000);
  t.view.devicePixelRatio = 1.0;
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
  });
}

void main() {
  Category principalExpense(int id, String name) =>
      (Category(name: name, type: TransactionType.expense, isGroup: true)
        ..id = id);

  group('ChartsScreen — estados vacíos (015)', () {
    testWidgets('sin gastos muestra EmptyState del donut', (t) async {
      _tallViewport(t);
      await t.pumpWidget(_app(txns: const [], cats: const []));
      await _frames(t);

      // Donut sin gastos (chartNoExpenses, ES) y barras sin movimientos.
      expect(find.text('Sin gastos'), findsOneWidget);
      expect(find.text('Sin movimientos'), findsOneWidget);
    });
  });

  group('ChartsScreen — cifras tabulares (015)', () {
    testWidgets('la leyenda del donut usa FontFeature.tabularFigures',
        (t) async {
      _tallViewport(t);
      final txn = Transaction(
        date: DateTime.now(),
        amountBps: 500000, // 50.00
        type: TransactionType.expense,
        categoryId: 1,
      );
      await t
          .pumpWidget(_app(txns: [txn], cats: [principalExpense(1, 'Casa')]));
      await _frames(t);

      // El monto aparece formateado en la leyenda...
      expect(find.textContaining('\$50.00'), findsWidgets);
      // ...y algún Text monetario usa figuras tabulares.
      final tabular = find.byWidgetPredicate((w) =>
          w is Text &&
          w.style?.fontFeatures?.any((f) => f.feature == 'tnum') == true);
      expect(tabular, findsWidgets);
    });
  });
}
