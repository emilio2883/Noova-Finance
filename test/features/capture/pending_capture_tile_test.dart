import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/pending_capture.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/features/capture/widgets/pending_capture_tile.dart';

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

class _FakeTxnRepo implements TransactionRepository {
  @override
  Future<List<Transaction>> getRecent({int limit = 15}) async => const [];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  testWidgets('captura usa el selector buscador y permite elegir categoría', (
    t,
  ) async {
    t.view.physicalSize = const Size(1080, 2600);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);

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
    final item = PendingCapture(
      merchant: 'Starbucks',
      amountBps: 50000,
      cardLast4: '1234',
      confidence: 0.9,
      dedupeHash: 'h1',
    )..id = 7;

    int? approvedCat;
    int? approvedAmt;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith((ref) async => _FakeCatRepo(cats)),
          transactionRepoProvider.overrideWith((ref) async => _FakeTxnRepo()),
        ],
        child: wrapL10n(
          Scaffold(
            body: SingleChildScrollView(
              child: PendingCaptureTile(
                item: item,
                categories: const [],
                onApprove:
                    (
                      i, {
                      required amountBps,
                      required categoryId,
                      String? description,
                    }) async {
                      approvedAmt = amountBps;
                      approvedCat = categoryId;
                    },
                onDiscard: (i) async {},
              ),
            ),
          ),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.pumpAndSettle();

    // The searchable category selector is used (not a plain dropdown).
    expect(find.byKey(const ValueKey('categorySelectorField')), findsOneWidget);

    // Approve without category → no approval.
    await t.tap(find.byKey(const ValueKey('captureApprove_7')));
    await t.pumpAndSettle();
    expect(approvedCat, isNull);

    // Open picker, search, select Banana.
    await t.tap(find.byKey(const ValueKey('categorySelectorField')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('catPickerSearch')), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('catPickerSearch')), 'ban');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('catRow_3')));
    await t.pumpAndSettle();

    // Approve now succeeds with the chosen category and captured amount.
    await t.tap(find.byKey(const ValueKey('captureApprove_7')));
    await t.pumpAndSettle();
    expect(approvedCat, 3);
    expect(approvedAmt, 50000);
  });
}
