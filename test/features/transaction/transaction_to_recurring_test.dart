import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/features/recurring/recurring_editor_sheet.dart';
import 'package:noova_finance/features/transaction/transaction_detail_screen.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

class _FakeCategoryRepo implements CategoryRepository {
  final List<Category> cats;
  _FakeCategoryRepo(this.cats);
  @override
  Future<List<Category>> getActive(TransactionType type) async =>
      cats.where((c) => c.type == type).toList();
  @override
  Future<List<Category>> getAll() async => cats;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

Future<void> _frames(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('detalle permite definir el movimiento como recurrente',
      (tester) async {
    final cat = Category(
      name: 'Servicios',
      type: TransactionType.expense,
    )..id = 1;
    final txn = Transaction(
      date: DateTime(2026, 1, 2),
      amountBps: 450000,
      type: TransactionType.expense,
      categoryId: 1,
      description: 'Internet',
    )..id = 10;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith((ref) async {
            return _FakeCategoryRepo([cat]);
          }),
        ],
        child: MaterialApp(
          theme: NoovaTheme.lightTheme,
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TransactionDetailScreen(transaction: txn),
        ),
      ),
    );
    await _frames(tester);

    final action = find.byKey(const ValueKey('txnMakeRecurring'));
    expect(action, findsOneWidget);
    expect(find.text('Definir como recurrente'), findsOneWidget);

    await tester.tap(action);
    await _frames(tester);
    expect(find.byType(RecurringEditorSheet), findsOneWidget);
  });
}
