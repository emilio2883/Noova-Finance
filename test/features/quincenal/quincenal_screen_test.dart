import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/features/quincenal/quincenal_screen.dart';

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

Widget _app({
  required List<Transaction> txns,
  required List<Category> cats,
}) {
  return ProviderScope(
    overrides: [
      categoryRepoProvider.overrideWith((ref) async => _FakeCategoryRepo(cats)),
      transactionRepoProvider.overrideWith((ref) async => _FakeTxnRepo(txns)),
    ],
    child: wrapL10n(const QuincenalScreen(), theme: NoovaTheme.lightTheme),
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
  Category cat(int id, String name) =>
      (Category(name: name, type: TransactionType.expense)..id = id);

  group('QuincenalScreen — estado vacío (014)', () {
    testWidgets('sin movimientos muestra EmptyState y CTA "Agregar"',
        (t) async {
      _tallViewport(t);
      await t.pumpWidget(_app(txns: const [], cats: [cat(1, 'Comida')]));
      await _frames(t);

      // Título del EmptyState (clave l10n quincenalNoMovements, ES).
      expect(find.text('Sin movimientos con estos filtros'), findsOneWidget);
      // CTA para agregar el primer movimiento (commonAdd, ES).
      expect(find.text('Agregar'), findsWidgets);
    });

    testWidgets('con movimientos NO aparece el EmptyState', (t) async {
      _tallViewport(t);
      final txn = Transaction(
        date: DateTime.now(),
        amountBps: 500000, // 50.00
        type: TransactionType.expense,
        categoryId: 1,
      );
      await t.pumpWidget(_app(txns: [txn], cats: [cat(1, 'Comida')]));
      await _frames(t);

      expect(find.text('Sin movimientos con estos filtros'), findsNothing);
      expect(find.text('-\$50.00'), findsWidgets);
    });
  });

  group('QuincenalScreen — cifras tabulares (014)', () {
    testWidgets('los montos usan FontFeature.tabularFigures', (t) async {
      _tallViewport(t);
      final txn = Transaction(
        date: DateTime.now(),
        amountBps: 500000,
        type: TransactionType.expense,
        categoryId: 1,
      );
      await t.pumpWidget(_app(txns: [txn], cats: [cat(1, 'Comida')]));
      await _frames(t);

      final tabular = find.byWidgetPredicate((w) =>
          w is Text &&
          w.style?.fontFeatures?.any((f) => f.feature == 'tnum') == true);
      expect(tabular, findsWidgets);
    });
  });
}
