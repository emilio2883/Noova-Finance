import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/app.dart';
import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/router.dart';
import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/features/transaction/providers/draft_provider.dart';
import 'package:noova_finance/features/transaction/providers/transaction_provider.dart';
import 'package:noova_finance/features/transaction/quick_add_modal.dart';

/// In-memory category repo: returns a fixed, non-empty expense list so the
/// picker exercises its real UI (and its auto-select of a default category).
class _FakeCategoryRepo implements CategoryRepository {
  final List<Category> cats;
  _FakeCategoryRepo(this.cats);

  @override
  Future<List<Category>> getActive(TransactionType type) async =>
      cats.where((c) => c.type == type).toList();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// No-op transaction service so saving never touches the real DB.
class _FakeTxnService extends TransactionService {
  _FakeTxnService(super.ref);

  @override
  Future<void> insert({
    required DateTime date,
    required Decimal amount,
    required TransactionType type,
    required int categoryId,
    String? description,
    bool isRecurring = false,
    bool isTaxDeductible = false,
    String? cufe,
    String? taxDocumentType,
    RecurringFrequency frequency = RecurringFrequency.monthly,
    int? activationDay,
    DateTime? endDate,
      String? importHash,
  }) async {}
}

List<Override> _overrides() {
  final cats = <Category>[
    (Category(name: 'Comida', type: TransactionType.expense)..id = 1),
    (Category(name: 'Transporte', type: TransactionType.expense)..id = 2),
  ];
  return [
    categoryRepoProvider.overrideWith((ref) async => _FakeCategoryRepo(cats)),
    transactionServiceProvider.overrideWith((ref) => _FakeTxnService(ref)),
  ];
}

Future<void> _frames(WidgetTester tester, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String _path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

/// Opens [QuickAddModal] as a real modal bottom sheet and returns its state
/// (a [WidgetsBindingObserver]) so the resume event can be driven.
Future<void> _openModalViaSheet(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(),
      child: MaterialApp(
        theme: NoovaTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: ElevatedButton(
                onPressed: () => showModalBottomSheet(
                  context: ctx,
                  isScrollControlled: true,
                  builder: (_) => const QuickAddModal(),
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await _frames(tester);
  expect(find.byType(QuickAddModal), findsOneWidget);
}

/// Fills amount, enables "Guardar y otro" and taps Guardar (one saved txn).
Future<void> _saveAndAnother(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '12.50');
  await tester.pump();
  // "Guardar y otro" es ahora la acción principal (no cierra la hoja).
  await tester.tap(find.byKey(const ValueKey('quickAddSave')));
  await _frames(tester);
}

void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
  });

  group('Guardar y otro deja el formulario limpio (bug falso-borrador T4)', () {
    testWidgets(
        'tras "Guardar y otro": contador 0, selector vacío y resume descarta la hoja',
        (tester) async {
      await _openModalViaSheet(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(QuickAddModal)),
      );

      await _saveAndAnother(tester);

      // Ni cuenta como borrador ni retiene la categoría previa.
      expect(
        container.read(activeDraftCountProvider),
        0,
        reason:
            'Guardar y otro no debe dejar un borrador falso (contador != 1)',
      );
      // El picker vuelve al estado vacío (hint), no a la categoría anterior.
      expect(
        find.text('Categorías'),
        findsOneWidget,
        reason:
            'el formulario debe quedar realmente vacío (_categoryId == null)',
      );
      expect(find.text('Comida'), findsNothing);

      // `_hasDraftData == false` ⇒ al reanudar se descarta la hoja vacía.
      final observer =
          tester.state(find.byType(QuickAddModal)) as WidgetsBindingObserver;
      observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _frames(tester);
      expect(find.byType(QuickAddModal), findsNothing);
    });
  });

  testWidgets('resume tras "Guardar y otro" aterriza en /dashboard',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: _overrides(), child: const NoovaApp()),
    );
    await _frames(tester);
    final ctx = tester.element(find.byType(Scaffold).first);
    final router = GoRouter.of(ctx);
    expect(_path(router), '/dashboard');

    // Abre el modal de captura sobre el Inicio real.
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const QuickAddModal(),
    );
    await _frames(tester);
    expect(find.byType(QuickAddModal), findsOneWidget);

    await _saveAndAnother(tester);
    // Sigue abierto tras guardar (Guardar y otro), listo para la siguiente.
    expect(find.byType(QuickAddModal), findsOneWidget);

    // Resume real: el observer raíz navega y el modal se descarta por vacío.
    final rootObserver =
        tester.state(find.byType(NoovaApp)) as WidgetsBindingObserver;
    final modalObserver =
        tester.state(find.byType(QuickAddModal)) as WidgetsBindingObserver;
    rootObserver.didChangeAppLifecycleState(AppLifecycleState.resumed);
    modalObserver.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _frames(tester);

    expect(_path(router), '/dashboard');
    expect(find.byType(QuickAddModal), findsNothing);
  });
}
