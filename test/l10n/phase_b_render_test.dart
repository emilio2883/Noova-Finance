import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/budget.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/savings_contribution.dart';
import 'package:noova_finance/data/models/savings_goal.dart';
import 'package:noova_finance/data/models/search_filters.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/budget_repo.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/recurring_repo.dart';
import 'package:noova_finance/data/repositories/savings_goal_repo.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/features/auth/lock_screen.dart';
import 'package:noova_finance/features/budgets/budgets_screen.dart';
import 'package:noova_finance/features/categories/categories_screen.dart';
import 'package:noova_finance/features/charts/charts_screen.dart';
import 'package:noova_finance/features/dashboard/widgets/recent_transactions.dart';
import 'package:noova_finance/features/goals/goals_providers.dart';
import 'package:noova_finance/features/goals/goals_screen.dart';
import 'package:noova_finance/features/import/import_screen.dart';
import 'package:noova_finance/features/investments/investment_editor_sheet.dart';
import 'package:noova_finance/features/onboarding/onboarding_screen.dart';
import 'package:noova_finance/features/quincenal/quincenal_screen.dart';
import 'package:noova_finance/features/recurring/recurring_screen.dart';
import 'package:noova_finance/features/search/search_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_about_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_appearance_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_data_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_general_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_investments_screen.dart';
import 'package:noova_finance/features/settings/widgets/pin_setup.dart';
import 'package:noova_finance/features/subscriptions/subscriptions_screen.dart';
import 'package:noova_finance/features/transaction/transaction_detail_screen.dart';
import 'package:noova_finance/features/voice/voice_entry_sheet.dart';
import 'package:noova_finance/shared/widgets/period_selector.dart';

import '../support/l10n.dart';

// ── Fakes mínimos (sin Isar) ────────────────────────────────────────────────

class _FakeSettingsRepo implements SettingsRepository {
  AppSettings settings;
  _FakeSettingsRepo([AppSettings? s]) : settings = s ?? AppSettings();
  @override
  Future<AppSettings> get() async => settings;
  @override
  Future<void> update(AppSettings s) async => settings = s;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeCategoryRepo implements CategoryRepository {
  @override
  Future<List<Category>> getAll() async => const [];
  @override
  Future<List<Category>> getActive(TransactionType type) async => const [];
  @override
  Future<List<Category>> getTopLevel(TransactionType type) async => const [];
  @override
  Future<List<Category>> getChildren(int parentId) async => const [];
  @override
  Future<List<Category>> getLeaves(TransactionType type) async => const [];
  @override
  Future<Category?> getById(int id) async => null;
  @override
  Future<List<int>> getSelfAndDescendantIds(int categoryId) async => [
    categoryId,
  ];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeTransactionRepo implements TransactionRepository {
  @override
  Future<List<Transaction>> getAll() async => const [];
  @override
  Future<List<Transaction>> getByDateRange(
    DateTime start,
    DateTime end,
  ) async => const [];
  @override
  Future<List<Transaction>> getRecent({int limit = 15}) async => const [];
  @override
  Future<List<Transaction>> getUpTo(DateTime date) async => const [];
  @override
  Future<List<Transaction>> getByCategoryAndRange(
    int categoryId,
    DateTime start,
    DateTime end,
  ) async => const [];
  @override
  Future<Decimal> totalByCategoryAndRange(
    int categoryId,
    DateTime start,
    DateTime end,
  ) async => Decimal.zero;
  @override
  Future<List<Transaction>> search(SearchFilters f) async => const [];
  @override
  Future<int> count() async => 0;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeBudgetRepo implements BudgetRepository {
  @override
  Future<List<Budget>> getAll() async => const [];
  @override
  Future<List<Budget>> getActive() async => const [];
  @override
  Future<Budget?> getById(int id) async => null;
  @override
  Future<Budget?> getByCategory(int categoryId) async => null;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeRecurringRepo implements RecurringRepository {
  @override
  Future<List<RecurringRule>> getAll() async => const [];
  @override
  Future<List<RecurringRule>> getActive() async => const [];
  @override
  Future<RecurringRule?> getById(int id) async => null;
  @override
  Future<List<RecurringRule>> findDue(DateTime now) async => const [];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeSavingsGoalRepo implements SavingsGoalRepository {
  @override
  Future<List<SavingsGoal>> getAll() async => const [];
  @override
  Future<List<SavingsGoal>> getActive() async => const [];
  @override
  Future<SavingsGoal?> getById(int id) async => null;
  @override
  Future<List<SavingsContribution>> getContributions(int goalId) async =>
      const [];
  @override
  Future<int> generateRecurring({DateTime? now}) async => 0;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

/// Overrides de repositorios para montar pantallas sin Isar.
List<Override> _repos() => [
  settingsRepoProvider.overrideWith((ref) async => _FakeSettingsRepo()),
  categoryRepoProvider.overrideWith((ref) async => _FakeCategoryRepo()),
  transactionRepoProvider.overrideWith((ref) async => _FakeTransactionRepo()),
  budgetRepoProvider.overrideWith((ref) async => _FakeBudgetRepo()),
  recurringRepoProvider.overrideWith((ref) async => _FakeRecurringRepo()),
  savingsGoalRepoProvider.overrideWith((ref) async => _FakeSavingsGoalRepo()),
];

// ── Arnés de render ─────────────────────────────────────────────────────────

Future<void> _frames(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 40));
  }
}

Widget _app(
  Widget child,
  Locale locale, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: wrapL10n(child, locale: locale, theme: NoovaTheme.lightTheme),
  );
}

/// Captura todos los textos visibles (Text.data) del árbol renderizado.
Set<String> _texts(WidgetTester t) => t
    .widgetList<Text>(find.byType(Text))
    .map((w) => w.data)
    .whereType<String>()
    .toSet();

/// Monta [screen] en es y en en; verifica que el texto visible CAMBIA de idioma
/// y que el centinela español desaparece en inglés (SC-001, render por grupo).
Future<void> _checkBilingual(
  WidgetTester t,
  Widget Function() screen,
  String esSentinel, {
  List<Override> overrides = const [],
}) async {
  t.view.physicalSize = const Size(1400, 3200);
  t.view.devicePixelRatio = 1.0;
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
  });

  await t.pumpWidget(_app(screen(), const Locale('es'), overrides: overrides));
  await _frames(t);
  expect(
    find.textContaining(esSentinel, findRichText: true),
    findsWidgets,
    reason: 'ES debe contener "$esSentinel"',
  );
  final esTexts = _texts(t);

  await t.pumpWidget(const SizedBox.shrink());
  await t.pump();

  await t.pumpWidget(_app(screen(), const Locale('en'), overrides: overrides));
  await _frames(t);
  expect(
    find.textContaining(esSentinel, findRichText: true),
    findsNothing,
    reason: 'EN no debe contener el texto ES "$esSentinel"',
  );
  final enTexts = _texts(t);

  expect(
    esTexts,
    isNot(equals(enTexts)),
    reason: 'El texto renderizado debe cambiar entre es y en',
  );
}

void main() {
  group('Fase (b) — render es/en por grupo del inventario (SC-001)', () {
    // 1 · auth / lock
    testWidgets('auth/lock — LockScreen', (t) async {
      await _checkBilingual(
        t,
        () => LockScreen(
          verifyPin: (pin) async => pin == '1234',
          pinLength: 4,
          onUnlocked: () {},
        ),
        'Ingresa tu PIN',
        overrides: _repos(),
      );
    });

    // 2 · budgets
    testWidgets('budgets — BudgetsScreen', (t) async {
      await _checkBilingual(
        t,
        () => const BudgetsScreen(),
        'Presupuestos',
        overrides: _repos(),
      );
    });

    // 3 · categories
    testWidgets('categories — CategoriesScreen', (t) async {
      await _checkBilingual(
        t,
        () => const CategoriesScreen(),
        'Categorías',
        overrides: _repos(),
      );
    });

    // 4 · charts (resto) — incluye PeriodSelector (F1)
    testWidgets('charts — ChartsScreen (Análisis)', (t) async {
      await _checkBilingual(
        t,
        () => const ChartsScreen(),
        'Análisis',
        overrides: _repos(),
      );
    });

    // 5 · dashboard (resto)
    testWidgets('dashboard (resto) — RecentTransactions', (t) async {
      await _checkBilingual(
        t,
        () => const Scaffold(body: RecentTransactions(transactions: [])),
        'Sin transacciones todavía',
        overrides: _repos(),
      );
    });

    // 6 · goals
    testWidgets('goals — GoalsScreen', (t) async {
      await _checkBilingual(
        t,
        () => const GoalsScreen(),
        'Metas de ahorro',
        overrides: [
          ..._repos(),
          savingsGoalsProvider.overrideWith((ref) async => <SavingsGoal>[]),
        ],
      );
    });

    // 7 · import
    testWidgets('import — ImportScreen', (t) async {
      await _checkBilingual(
        t,
        () => const ImportScreen(),
        'Importar Excel',
        overrides: _repos(),
      );
    });

    // 8 · investments (resto)
    testWidgets('investments (resto) — InvestmentEditorSheet', (t) async {
      await _checkBilingual(
        t,
        () => const Scaffold(
          body: SingleChildScrollView(child: InvestmentEditorSheet()),
        ),
        'Agregar activo',
        overrides: _repos(),
      );
    });

    // 9 · onboarding
    testWidgets('onboarding — OnboardingScreen', (t) async {
      await _checkBilingual(
        t,
        () => const OnboardingScreen(),
        'Bienvenido a Noova Finance',
      );
    });

    // 10 · quincenal (Consumo)
    testWidgets('quincenal — QuincenalScreen (Consumo)', (t) async {
      await _checkBilingual(
        t,
        () => const QuincenalScreen(),
        'Consumo',
        overrides: _repos(),
      );
    });

    // 11 · recurring
    testWidgets('recurring — RecurringScreen', (t) async {
      await _checkBilingual(
        t,
        () => const RecurringScreen(),
        'Recurrentes',
        overrides: _repos(),
      );
    });

    // 12 · search
    testWidgets('search — SearchScreen', (t) async {
      await _checkBilingual(
        t,
        () => const SearchScreen(),
        'Buscar en descripciones…',
        overrides: _repos(),
      );
    });

    // 13 · settings (hijas + PIN)
    testWidgets('settings — SettingsAboutScreen', (t) async {
      await _checkBilingual(
        t,
        () => const SettingsAboutScreen(),
        'Acerca de Noova Finance',
        overrides: _repos(),
      );
    });

    testWidgets('settings — SettingsAppearanceScreen', (t) async {
      await _checkBilingual(
        t,
        () => const SettingsAppearanceScreen(),
        'Modo oscuro',
        overrides: _repos(),
      );
    });

    testWidgets('settings — SettingsInvestmentsScreen', (t) async {
      await _checkBilingual(
        t,
        () => const SettingsInvestmentsScreen(),
        'Mostrar Inversiones y Portafolio en Inicio',
        overrides: _repos(),
      );
    });

    testWidgets('settings — SettingsGeneralScreen', (t) async {
      await _checkBilingual(
        t,
        () => const SettingsGeneralScreen(),
        'Categorías',
        overrides: _repos(),
      );
    });

    testWidgets('settings — SettingsDataScreen', (t) async {
      await _checkBilingual(
        t,
        () => const SettingsDataScreen(),
        'Datos y respaldos',
        overrides: _repos(),
      );
    });

    testWidgets('settings — PinSetupDialog (sin PIN)', (t) async {
      await _checkBilingual(
        t,
        () => const Scaffold(body: Center(child: PinSetupDialog())),
        'Configura un PIN para bloquear la app.',
        overrides: _repos(),
      );
    });

    // 14 · subscriptions
    testWidgets('subscriptions — SubscriptionsScreen', (t) async {
      await _checkBilingual(
        t,
        () => const SubscriptionsScreen(),
        'Suscripciones',
        overrides: _repos(),
      );
    });

    // 15 · transaction (detalle)
    testWidgets('transaction (detalle) — TransactionDetailScreen', (t) async {
      final txn = Transaction(
        date: DateTime(2026, 1, 2),
        amountBps: 12345,
        type: TransactionType.expense,
        categoryId: 1,
      );
      await _checkBilingual(
        t,
        () => TransactionDetailScreen(transaction: txn),
        'Transacción',
        overrides: _repos(),
      );
    });

    // 16 · voice (UI)
    testWidgets('voice (UI) — VoiceEntrySheet', (t) async {
      await _checkBilingual(
        t,
        () => const Scaffold(body: VoiceEntrySheet()),
        'Registro por voz',
        overrides: _repos(),
      );
    });

    // 17 · shared (resto) — PeriodSelector (F1): mes y año desde el catálogo
    testWidgets('shared (resto) — PeriodSelector mes es/en', (t) async {
      await _checkBilingual(
        t,
        () => Scaffold(
          body: PeriodSelector(
            view: PeriodView.mes,
            anchor: DateTime(2026, 1, 15),
            onViewChanged: (_) {},
            onShift: (_) {},
          ),
        ),
        'Ene 2026',
      );
    });

    testWidgets(
      'shared (resto) — PeriodSelector año usa periodYearLabel (F1)',
      (t) async {
        Widget year(Locale l) => _app(
          Scaffold(
            body: PeriodSelector(
              view: PeriodView.anio,
              anchor: DateTime(2026, 5, 10),
              onViewChanged: (_) {},
              onShift: (_) {},
            ),
          ),
          l,
        );

        await t.pumpWidget(year(const Locale('es')));
        await t.pump();
        expect(find.text('Año 2026'), findsOneWidget);

        await t.pumpWidget(const SizedBox.shrink());
        await t.pump();

        await t.pumpWidget(year(const Locale('en')));
        await t.pump();
        expect(find.text('Year 2026'), findsOneWidget);
        expect(find.text('Año 2026'), findsNothing);
      },
    );
  });
}
