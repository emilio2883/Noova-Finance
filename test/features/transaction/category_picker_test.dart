import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/shared/widgets/category_selector.dart';

import '../../support/l10n.dart';

class _FakeCatRepo implements CategoryRepository {
  final List<Category> cats;
  _FakeCatRepo(this.cats);
  int _cmp(Category a, Category b) {
    if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  @override
  Future<List<Category>> getActive(TransactionType type) async {
    final l =
        cats.where((c) => c.type == type && !c.isGroup && c.isActive).toList()
          ..sort(_cmp);
    return l;
  }

  @override
  Future<List<Category>> getAll() async => cats;

  @override
  Future<void> update(Category c) async {}

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeTxnRepo implements TransactionRepository {
  @override
  Future<List<Transaction>> getRecent({int limit = 15}) async => const [];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  testWidgets('picker: favoritas, búsqueda, grupo y selección', (t) async {
    final cats = <Category>[
      (Category(
        name: 'Transporte',
        type: TransactionType.expense,
        isGroup: true,
      ))..id = 10,
      (Category(name: 'Bus', type: TransactionType.expense, parentId: 10))
        ..id = 2,
      (Category(name: 'Banana', type: TransactionType.expense))..id = 3,
      (Category(
        name: 'Zapato',
        type: TransactionType.expense,
        isFavorite: true,
      ))..id = 1,
    ];
    int? picked;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith((ref) async => _FakeCatRepo(cats)),
          transactionRepoProvider.overrideWith((ref) async => _FakeTxnRepo()),
        ],
        child: wrapL10n(
          Scaffold(
            body: CategorySelector(
              type: TransactionType.expense,
              autoSelectFirst: false,
              onChanged: (id) => picked = id,
            ),
          ),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.pumpAndSettle();
    // No selection → hint.
    expect(find.text('Categorías'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('categorySelectorField')));
    await t.pumpAndSettle();

    // Search field + rows (favorite Zapato present) + parent subtitle.
    expect(find.byKey(const ValueKey('catPickerSearch')), findsOneWidget);
    expect(find.byKey(const ValueKey('catRow_1')), findsOneWidget); // Zapato
    expect(find.text('Transporte'), findsWidgets); // parent subtitle of Bus

    // Filter by name.
    await t.enterText(find.byKey(const ValueKey('catPickerSearch')), 'ban');
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('catRow_3')), findsOneWidget); // Banana
    expect(
      find.byKey(const ValueKey('catRow_1')),
      findsNothing,
    ); // Zapato hidden

    // Filter by parent group name → finds Bus.
    await t.enterText(find.byKey(const ValueKey('catPickerSearch')), 'transp');
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('catRow_2')), findsOneWidget); // Bus

    // Clear and select Banana.
    await t.enterText(find.byKey(const ValueKey('catPickerSearch')), '');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('catRow_3')));
    await t.pumpAndSettle();
    expect(picked, 3);
  });
}
