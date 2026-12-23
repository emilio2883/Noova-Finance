import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/savings_goal.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/features/charts/comparatives.dart';
import 'package:noova_finance/features/dashboard/dashboard_screen.dart';
import 'package:noova_finance/features/dashboard/providers/dashboard_provider.dart';
import 'package:noova_finance/features/dashboard/widgets/saldo_card.dart';
import 'package:noova_finance/features/dashboard/widgets/utilidad_card.dart';
import 'package:noova_finance/features/goals/goals_providers.dart';
import 'package:noova_finance/features/settings/screens/settings_language_screen.dart';
import 'package:noova_finance/features/settings/settings_screen.dart';
import 'package:noova_finance/features/transaction/providers/transaction_provider.dart';
import 'package:noova_finance/features/transaction/quick_add_modal.dart';
import 'package:noova_finance/shared/widgets/amount_input.dart';
import 'package:noova_finance/shared/widgets/category_selector.dart';
import 'package:noova_finance/shared/widgets/date_picker_field.dart';
import 'package:noova_finance/shared/widgets/main_nav_bar.dart';

import '../support/l10n.dart';

class _FakeSettingsRepo implements SettingsRepository {
  AppSettings settings;
  _FakeSettingsRepo(this.settings);
  @override
  Future<AppSettings> get() async => settings;
  @override
  Future<void> update(AppSettings s) async => settings = s;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeCategoryRepo implements CategoryRepository {
  final List<Category> cats;
  _FakeCategoryRepo(this.cats);
  @override
  Future<List<Category>> getActive(TransactionType type) async =>
      cats.where((c) => c.type == type).toList();
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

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

Future<void> _frames(WidgetTester tester, [int n = 10]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Widget _app(
  Widget child,
  Locale locale, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: wrapL10n(
      Scaffold(body: child),
      locale: locale,
      theme: NoovaTheme.lightTheme,
    ),
  );
}

void main() {
  group('MainNavBar carga es/en (SC-001)', () {
    testWidgets('ES', (t) async {
      await t.pumpWidget(
        _app(const MainNavBar(location: '/dashboard'), const Locale('es')),
      );
      await _frames(t);
      expect(find.text('Consumo'), findsOneWidget);
      expect(find.text('Nivel 101'), findsOneWidget);
      expect(find.text('Nivel Pro'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);
    });
    testWidgets('EN', (t) async {
      await t.pumpWidget(
        _app(const MainNavBar(location: '/dashboard'), const Locale('en')),
      );
      await _frames(t);
      expect(find.text('Spending'), findsOneWidget);
      expect(find.text('Level 101'), findsOneWidget);
      expect(find.text('Level Pro'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });
  });

  group('Settings hub carga es/en', () {
    testWidgets('ES', (t) async {
      // El hub actual tiene 7 grupos; con el viewport por defecto (600px) el
      // ListView perezoso no llega a construir el último tile ("Acerca de").
      // Damos una altura realista para que se pinten todos los grupos.
      t.view.physicalSize = const Size(900, 1400);
      t.view.devicePixelRatio = 1.0;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
      });
      await t.pumpWidget(_app(const SettingsScreen(), const Locale('es')));
      await _frames(t);
      expect(find.text('Ajustes'), findsWidgets); // título + nav
      expect(find.text('General'), findsOneWidget);
      expect(find.text('Idioma'), findsOneWidget);
      expect(find.text('Acerca de'), findsOneWidget);
    });
    testWidgets('EN', (t) async {
      t.view.physicalSize = const Size(900, 1400);
      t.view.devicePixelRatio = 1.0;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
      });
      await t.pumpWidget(_app(const SettingsScreen(), const Locale('en')));
      await _frames(t);
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
    });
  });

  group('SettingsLanguageScreen — 3 opciones es/en (FR-001)', () {
    Widget lang(Locale locale) => _app(
      const SettingsLanguageScreen(),
      locale,
      overrides: [
        settingsRepoProvider.overrideWith(
          (ref) async => _FakeSettingsRepo(AppSettings()),
        ),
      ],
    );

    testWidgets('ES muestra Auto/Español/English', (t) async {
      await t.pumpWidget(lang(const Locale('es')));
      await _frames(t);
      expect(find.text('Idioma'), findsWidgets);
      expect(find.text('Auto (seguir el sistema)'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });
    testWidgets('EN muestra Language + Auto(follow system) + endónimos', (
      t,
    ) async {
      await t.pumpWidget(lang(const Locale('en')));
      await _frames(t);
      expect(find.text('Language'), findsWidgets);
      expect(find.text('Auto (follow system)'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });
  });

  group('SaldoCard / UtilidadCard es/en', () {
    Widget saldo(Locale l) => ProviderScope(
      child: wrapL10n(
        Scaffold(
          body: SaldoCard(
            disponibleFormatted: r'$100',
            saldoFormatted: r'$200',
            pendingFormatted: r'$50',
            deltaFormatted: r'$5',
            deltaPositive: true,
          ),
        ),
        locale: l,
        theme: NoovaTheme.lightTheme,
      ),
    );
    testWidgets('SaldoCard ES/EN', (t) async {
      await t.pumpWidget(saldo(const Locale('es')));
      await t.pump();
      expect(find.text('DISPONIBLE PARA GASTAR'), findsOneWidget);
      expect(find.text('Saldo total: \$200'), findsOneWidget);
      expect(find.text('Comprometido esta quincena: \$50'), findsOneWidget);

      await t.pumpWidget(saldo(const Locale('en')));
      await t.pump();
      expect(find.text('AVAILABLE TO SPEND'), findsOneWidget);
      expect(find.text('Total balance: \$200'), findsOneWidget);
      expect(find.text('Committed this fortnight: \$50'), findsOneWidget);
    });

    Widget util(Locale l, {String? ahorro}) => wrapL10n(
      Scaffold(
        body: UtilidadCard(
          ingresos: '1k',
          gastos: '2k',
          utilidad: '3k',
          utilidadPositiva: true,
          ahorro: ahorro,
        ),
      ),
      locale: l,
      theme: NoovaTheme.lightTheme,
    );
    testWidgets('UtilidadCard ES/EN', (t) async {
      await t.pumpWidget(util(const Locale('es'), ahorro: 'X'));
      await t.pump();
      expect(find.text('INGRESOS'), findsOneWidget);
      expect(find.text('GASTOS'), findsOneWidget);
      expect(find.text('UTILIDAD'), findsOneWidget);
      expect(find.text('Incluye ahorro en metas: X'), findsOneWidget);

      await t.pumpWidget(util(const Locale('en'), ahorro: 'X'));
      await t.pump();
      expect(find.text('INCOME'), findsOneWidget);
      expect(find.text('EXPENSES'), findsOneWidget);
      expect(find.text('PROFIT'), findsOneWidget);
      expect(find.text('Includes savings in goals: X'), findsOneWidget);
    });
  });

  group('Widgets compartidos de captura es/en', () {
    testWidgets('AmountInput hint 0.00 y prefijo moneda', (t) async {
      await t.pumpWidget(
        wrapL10n(
          Scaffold(body: AmountInput(onChanged: (_) {})),
          locale: const Locale('en'),
          theme: NoovaTheme.lightTheme,
        ),
      );
      await t.pump();
      expect(find.text('0.00'), findsOneWidget);
    });

    testWidgets('DatePickerField label Fecha/Date', (t) async {
      await t.pumpWidget(
        wrapL10n(
          Scaffold(
            body: DatePickerField(
              value: DateTime(2026, 1, 2),
              onChanged: (_) {},
            ),
          ),
          locale: const Locale('es'),
          theme: NoovaTheme.lightTheme,
        ),
      );
      await t.pump();
      expect(find.text('Fecha'), findsOneWidget);

      await t.pumpWidget(
        wrapL10n(
          Scaffold(
            body: DatePickerField(
              value: DateTime(2026, 1, 2),
              onChanged: (_) {},
            ),
          ),
          locale: const Locale('en'),
          theme: NoovaTheme.lightTheme,
        ),
      );
      await t.pump();
      expect(find.text('Date'), findsOneWidget);
    });

    testWidgets('CategorySelector hint/empty es/en', (t) async {
      Future<void> reset() async {
        await t.pumpWidget(const SizedBox.shrink());
        await t.pump();
      }

      // Con categorías y sin auto-selección → hint "Categorías"/"Categories".
      final cats = [
        (Category(name: 'Food', type: TransactionType.expense)..id = 1),
      ];
      Widget sel(Locale l) => ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith(
            (ref) async => _FakeCategoryRepo(cats),
          ),
        ],
        child: wrapL10n(
          Scaffold(
            body: CategorySelector(
              type: TransactionType.expense,
              autoSelectFirst: false,
              onChanged: (_) {},
            ),
          ),
          locale: l,
          theme: NoovaTheme.lightTheme,
        ),
      );
      await reset();
      await t.pumpWidget(sel(const Locale('es')));
      await _frames(t);
      expect(find.text('Categorías'), findsOneWidget);
      await reset();
      await t.pumpWidget(sel(const Locale('en')));
      await _frames(t);
      expect(find.text('Categories'), findsOneWidget);

      // Sin categorías → "Sin categorías"/"No categories".
      Widget empty(Locale l) => ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith(
            (ref) async => _FakeCategoryRepo(const []),
          ),
        ],
        child: wrapL10n(
          Scaffold(
            body: CategorySelector(
              type: TransactionType.expense,
              onChanged: (_) {},
            ),
          ),
          locale: l,
          theme: NoovaTheme.lightTheme,
        ),
      );
      await reset();
      await t.pumpWidget(empty(const Locale('es')));
      await _frames(t);
      expect(find.text('Sin categorías'), findsOneWidget);
      await reset();
      await t.pumpWidget(empty(const Locale('en')));
      await _frames(t);
      expect(find.text('No categories'), findsOneWidget);
    });
  });

  group('QuickAddModal carga es/en', () {
    Widget qa(Locale l) {
      final cats = [
        (Category(name: 'Food', type: TransactionType.expense)..id = 1),
      ];
      return ProviderScope(
        overrides: [
          categoryRepoProvider.overrideWith(
            (ref) async => _FakeCategoryRepo(cats),
          ),
          transactionServiceProvider.overrideWith(
            (ref) => _FakeTxnService(ref),
          ),
        ],
        child: wrapL10n(
          const Scaffold(body: SingleChildScrollView(child: QuickAddModal())),
          locale: l,
          theme: NoovaTheme.lightTheme,
        ),
      );
    }

    testWidgets('ES', (t) async {
      await t.pumpWidget(qa(const Locale('es')));
      await _frames(t);
      expect(find.text('Gasto'), findsOneWidget);
      expect(find.text('Ingreso'), findsOneWidget);
      expect(find.text('Guardar'), findsOneWidget);
      expect(find.text('Descripción (opcional)'), findsOneWidget);
      expect(find.text('Recurrente (cada mes)'), findsOneWidget);
      expect(find.text('Fecha'), findsOneWidget);
    });
    testWidgets('EN', (t) async {
      await t.pumpWidget(qa(const Locale('en')));
      await _frames(t);
      expect(find.text('Expense'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Description (optional)'), findsOneWidget);
      expect(find.text('Recurring (monthly)'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
    });
  });

  group('DashboardScreen carga es/en (superficie #4)', () {
    DashboardData data() {
      final comparatives = ComparativesResult(
        gasto: StatDelta('Gasto', Decimal.zero, Decimal.zero),
        ingreso: StatDelta('Ingreso', Decimal.zero, Decimal.zero),
        utilidad: StatDelta('Utilidad', Decimal.zero, Decimal.zero),
        gastoDiarioPromedio: Decimal.zero,
        gastoMesPromedio: Decimal.zero,
        gastoQuincenaPromedio: Decimal.zero,
        ingresoMesPromedio: Decimal.zero,
        tendenciaGastoPct: 0,
        topSubidaNombre: null,
        topSubidaMonto: Decimal.zero,
        topBajadaNombre: null,
        topBajadaMonto: Decimal.zero,
      );
      return DashboardData(
        saldo: Decimal.fromInt(100),
        ingresosMes: Decimal.zero,
        gastosMes: Decimal.zero,
        utilidadMes: Decimal.zero,
        ingresosAnio: Decimal.zero,
        gastosAnio: Decimal.zero,
        utilidadAnio: Decimal.zero,
        budgetAlerts: const [],
        ahorroMetasAnio: Decimal.zero,
        utilidadTotalAnio: Decimal.fromInt(10),
        categorySpending: const [],
        globalBudget: Decimal.fromInt(100),
        globalSpent: Decimal.fromInt(40),
        recent: const [],
        disponible: Decimal.fromInt(100),
        pendingQuincena: Decimal.zero,
        saldoDelta: Decimal.zero,
        upcoming7: const [],
        comparatives: comparatives,
        hasTransactions: true,
      );
    }

    Widget dash(Locale l) => ProviderScope(
      overrides: [
        dashboardProvider.overrideWith((ref) async => data()),
        savingsGoalsProvider.overrideWith((ref) async => <SavingsGoal>[]),
        settingsRepoProvider.overrideWith(
          (ref) async => _FakeSettingsRepo(AppSettings()),
        ),
      ],
      child: wrapL10n(
        const DashboardScreen(),
        locale: l,
        theme: NoovaTheme.lightTheme,
      ),
    );

    testWidgets('ES tooltip/tarjetas', (t) async {
      t.view.physicalSize = const Size(1200, 3200);
      t.view.devicePixelRatio = 1.0;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
      });
      await t.pumpWidget(dash(const Locale('es')));
      await _frames(t);
      expect(find.byTooltip('Ver análisis'), findsOneWidget);
      expect(find.text('DISPONIBLE PARA GASTAR'), findsOneWidget);
    });

    testWidgets('EN tooltip/cards', (t) async {
      t.view.physicalSize = const Size(1200, 3200);
      t.view.devicePixelRatio = 1.0;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
      });
      await t.pumpWidget(dash(const Locale('en')));
      await _frames(t);
      expect(find.byTooltip('View analysis'), findsOneWidget);
      expect(find.text('AVAILABLE TO SPEND'), findsOneWidget);
      expect(find.text('Total balance: \$100.00'), findsOneWidget);
    });
  });
}
