import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/features/transaction/transaction_detail_screen.dart';

import '../../support/l10n.dart';

class _FakeCategoryRepo implements CategoryRepository {
  final List<Category> cats;
  _FakeCategoryRepo(this.cats);
  @override
  Future<List<Category>> getAll() async => cats;
  @override
  Future<List<Category>> getActive(TransactionType type) async =>
      cats.where((c) => c.type == type).toList();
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

void main() {
  testWidgets('salary detail exposes legal deduction fields', (t) async {
    final salary = Transaction(
      date: DateTime(2026, 12, 19),
      amountBps: 100000000,
      type: TransactionType.income,
      categoryId: 1,
    )..id = 1;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith(
            (ref) async => _FakeCategoryRepo([
              Category(name: 'Salario', type: TransactionType.income)..id = 1,
            ]),
          ),
          transactionRepoProvider.overrideWith(
            (ref) async => _FakeTxnRepo([salary]),
          ),
        ],
        child: wrapL10n(
          TransactionDetailScreen(transaction: salary),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(find.text('Deducciones de ley'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'ISR'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Seguro Social'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Seguro Educativo'), findsOneWidget);
  });
}
