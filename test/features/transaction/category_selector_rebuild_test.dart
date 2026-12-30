import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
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
  Future<List<Category>> getActive(TransactionType type) async =>
      (cats.where((c) => c.type == type && !c.isGroup && c.isActive).toList()
        ..sort(_cmp));

  @override
  Future<List<Category>> getAll() async => cats;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

/// Rebuilds on every keystroke of a sibling field (like quick_add does for the
/// amount/deduction fields), reproducing the condition that used to make the
/// CategorySelector flash its loading bar on each character.
class _Harness extends StatefulWidget {
  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          CategorySelector(
            type: TransactionType.expense,
            autoSelectFirst: false,
            onChanged: (_) {},
          ),
          TextField(onChanged: (_) => setState(() {})),
        ],
      ),
    );
  }
}

class _TypeHarness extends StatefulWidget {
  final ValueChanged<int> onSel;
  const _TypeHarness({required this.onSel});

  @override
  State<_TypeHarness> createState() => _TypeHarnessState();
}

class _TypeHarnessState extends State<_TypeHarness> {
  TransactionType _type = TransactionType.expense;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CategorySelector(type: _type, onChanged: widget.onSel),
        ElevatedButton(
          onPressed: () => setState(() => _type = TransactionType.income),
          child: const Text('toIncome'),
        ),
      ],
    );
  }
}

void main() {
  testWidgets('reconstruir al tipear NO re-dispara el loader del selector', (
    t,
  ) async {
    final cats = <Category>[
      (Category(
        name: 'Transporte',
        type: TransactionType.expense,
        isGroup: true,
      ))..id = 10,
      (Category(name: 'Bus', type: TransactionType.expense, parentId: 10))
        ..id = 2,
      (Category(name: 'Banana', type: TransactionType.expense))..id = 3,
    ];
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith((ref) async => _FakeCatRepo(cats)),
        ],
        child: wrapL10n(
          Scaffold(body: _Harness()),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.pumpAndSettle();

    // Initial load is done → no loader.
    expect(find.byType(LinearProgressIndicator), findsNothing);

    // Typing a character rebuilds the parent; the selector must stay loaded.
    await t.enterText(find.byType(TextField), 'a');
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await t.enterText(find.byType(TextField), 'ab');
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('cambiar a Ingreso recarga y ofrece categorias de ingreso', (
    t,
  ) async {
    final cats = <Category>[
      (Category(name: 'Comida', type: TransactionType.expense))..id = 1,
      (Category(name: 'Salario', type: TransactionType.income))..id = 5,
    ];
    int? last;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith((ref) async => _FakeCatRepo(cats)),
        ],
        child: wrapL10n(
          Scaffold(body: _TypeHarness(onSel: (id) => last = id)),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(last, 1); // auto-selects first expense

    await t.tap(find.text('toIncome'));
    await t.pumpAndSettle();
    expect(last, 5); // reloaded → first income category selected
  });
}
