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
import 'package:noova_finance/features/transaction/providers/transaction_provider.dart';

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

class _FakeTransactionService implements TransactionService {
  List<int>? deletedIds;
  @override
  Future<void> deleteMany(Iterable<int> ids) async {
    deletedIds = ids.toList();
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

Future<void> _frames(WidgetTester t, [int n = 14]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('long press selects a movement and deletes the selected set', (
    t,
  ) async {
    t.view.physicalSize = const Size(1200, 5000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });
    final txn = Transaction(
      date: DateTime(2026, 12, 19),
      amountBps: 500000,
      type: TransactionType.expense,
      categoryId: 1,
      description: 'Prueba',
    )..id = 10;
    final repo = _FakeTxnRepo([txn]);
    final service = _FakeTransactionService();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith(
            (ref) async => _FakeCategoryRepo([
              Category(name: 'Comida', type: TransactionType.expense)..id = 1,
            ]),
          ),
          transactionRepoProvider.overrideWith((ref) async => repo),
          transactionServiceProvider.overrideWithValue(service),
        ],
        child: wrapL10n(const QuincenalScreen(), theme: NoovaTheme.lightTheme),
      ),
    );
    await _frames(t);
    // Wait until the list actually renders the category (CI slower w/ coverage).
    for (var i = 0; i < 200 && find.text('Comida').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Comida'), findsWidgets);

    await t.longPress(find.text('Comida').last);
    await t.pump();
    expect(find.text('1 seleccionados'), findsOneWidget);

    await t.tap(find.widgetWithText(TextButton, 'Eliminar').first);
    await t.pumpAndSettle();
    expect(find.text('Eliminar movimientos'), findsOneWidget);

    await t.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await t.pumpAndSettle();
    expect(service.deletedIds, contains(10));
  });
}
