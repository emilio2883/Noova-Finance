import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/router.dart';
import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/features/settings/settings_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_about_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_appearance_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_data_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_general_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_security_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_advanced_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_investments_screen.dart';
import 'package:noova_finance/features/settings/screens/settings_language_screen.dart';
import 'package:noova_finance/shared/widgets/main_nav_bar.dart';

/// Fake SettingsRepository so the settings screens never need a real Isar DB.
class _FakeSettingsRepo implements SettingsRepository {
  AppSettings settings;
  _FakeSettingsRepo(this.settings);

  @override
  Future<AppSettings> get() async => settings;

  @override
  Future<void> update(AppSettings s) async => settings = s;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

_FakeSettingsRepo _fake({
  bool voice = false,
  bool investments = false,
  bool navReminder = true,
}) =>
    _FakeSettingsRepo(AppSettings(
      voiceEntryEnabled: voice,
      investmentsEnabled: investments,
      navReminderEnabled: navReminder,
    ));

Future<void> _frames(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String _path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

/// Lightweight stand-in for a navigation destination so the settings widgets
/// can be exercised in isolation from unrelated DB-backed screens.
class _Stub extends StatelessWidget {
  final String name;
  const _Stub(this.name);

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(name)), body: Center(child: Text(name)));
}

/// Router mirroring production wiring: hub `/settings` with its six child
/// routes, plus stub destinations for the navigation targets.
GoRouter _testRouter() => GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (c, s) => const SettingsScreen(),
          routes: [
            GoRoute(
                path: 'general',
                builder: (c, s) => const SettingsGeneralScreen()),
            GoRoute(
                path: 'apariencia',
                builder: (c, s) => const SettingsAppearanceScreen()),
            GoRoute(
                path: 'inversiones',
                builder: (c, s) => const SettingsInvestmentsScreen()),
            GoRoute(
                path: 'datos', builder: (c, s) => const SettingsDataScreen()),
            GoRoute(
                path: 'avanzadas',
                builder: (c, s) => const SettingsAdvancedScreen()),
            GoRoute(
                path: 'seguridad',
                builder: (c, s) => const SettingsSecurityScreen()),
            GoRoute(
                path: 'idioma',
                builder: (c, s) => const SettingsLanguageScreen()),
            GoRoute(
                path: 'acerca', builder: (c, s) => const SettingsAboutScreen()),
          ],
        ),
        GoRoute(
            path: '/categories', builder: (c, s) => const _Stub('categories')),
        GoRoute(path: '/budgets', builder: (c, s) => const _Stub('budgets')),
        GoRoute(
            path: '/recurring', builder: (c, s) => const _Stub('recurring')),
        GoRoute(
            path: '/subscriptions',
            builder: (c, s) => const _Stub('subscriptions')),
        GoRoute(path: '/search', builder: (c, s) => const _Stub('search')),
        GoRoute(path: '/import', builder: (c, s) => const _Stub('import')),
        GoRoute(
            path: '/investments',
            builder: (c, s) => const _Stub('investments')),
      ],
    );

Future<GoRouter> _pumpSettings(
    WidgetTester tester, _FakeSettingsRepo fake) async {
  // Tall surface so all rows are visible and never hidden behind the nav bar
  // when tapping (avoids tap "misses" on low rows).
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  // Unmount any previous tree first: re-pumping the same widget shape reuses
  // the ProviderScope container, which would keep an earlier fake repo alive.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  final router = _testRouter();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [settingsRepoProvider.overrideWith((ref) async => fake)],
      child: MaterialApp.router(
        theme: NoovaTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await _frames(tester);
  return router;
}

Future<void> _openGroup(WidgetTester tester, String group) async {
  final finder = find.byKey(ValueKey('settings_group_$group'));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _frames(tester);
}

Future<void> _tapItem(WidgetTester tester, String item) async {
  final finder = find.byKey(ValueKey('settings_item_$item'));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _frames(tester);
}

Set<String> _itemKeys(WidgetTester tester) {
  final result = <String>{};
  for (final w in tester.allWidgets) {
    final k = w.key;
    if (k is ValueKey<String> && k.value.startsWith('settings_item_')) {
      result.add(k.value.substring('settings_item_'.length));
    }
  }
  return result;
}

void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    AppFlags.voiceEntryEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
  });

  final screenBySlug = <String, Type>{
    'general': SettingsGeneralScreen,
    'apariencia': SettingsAppearanceScreen,
    'inversiones': SettingsInvestmentsScreen,
    'datos': SettingsDataScreen,
    'seguridad': SettingsSecurityScreen,
    'idioma': SettingsLanguageScreen,
    'acerca': SettingsAboutScreen,
    'avanzadas': SettingsAdvancedScreen,
  };

  group('Ajustes agrupados — navegación (FR-001..FR-015)', () {
    testWidgets('N1 · el hub muestra exactamente 6 grupos', (tester) async {
      await _pumpSettings(tester, _fake());
      for (final g in screenBySlug.keys) {
        expect(find.byKey(ValueKey('settings_group_$g')), findsOneWidget,
            reason: 'falta el grupo $g');
      }
      final groupKeys = tester.allWidgets
          .where((w) =>
              w.key is ValueKey<String> &&
              (w.key as ValueKey<String>).value.startsWith('settings_group_'))
          .length;
      expect(groupKeys, 8);
    });

    testWidgets('N2 · cada grupo abre su pantalla hija', (tester) async {
      for (final slug in screenBySlug.keys) {
        await _pumpSettings(tester, _fake());
        await _openGroup(tester, slug);
        expect(find.byType(screenBySlug[slug]!), findsOneWidget,
            reason: 'el grupo $slug no abrió su pantalla hija');
      }
    });

    testWidgets('N3 · ajustes de navegación llegan en ≤2 toques',
        (tester) async {
      const cases = <List<String>>[
        ['general', 'categories', 'categories'],
        ['general', 'recurring', 'recurring'],
        ['general', 'subscriptions', 'subscriptions'],
        ['datos', 'import_excel', 'import'],
        ['inversiones', 'investments_portfolio', 'investments'],
      ];
      for (final c in cases) {
        final router = await _pumpSettings(tester, _fake(investments: true));
        await _openGroup(tester, c[0]); // toque 1
        await _tapItem(tester, c[1]); // toque 2
        expect(find.text(c[2]), findsWidgets,
            reason: '${c[1]} debía abrir el destino "${c[2]}" en 2 toques');
        // Sanity: seguimos dentro de la jerarquía de Ajustes en el router.
        expect(router.routerDelegate.currentConfiguration.uri.path,
            startsWith('/settings'));
      }
    });

    testWidgets('N4 · interruptores operables en ≤2 toques', (tester) async {
      var fake = _fake();
      await _pumpSettings(tester, fake);
      await _openGroup(tester, 'apariencia');
      await _tapItem(tester, 'dark_mode');
      expect(fake.settings.themeMode, 'dark');

      fake = _fake();
      await _pumpSettings(tester, fake);
      await _openGroup(tester, 'general');
      await _tapItem(tester, 'voice');
      expect(fake.settings.voiceEntryEnabled, isTrue);

      fake = _fake();
      await _pumpSettings(tester, fake);
      await _openGroup(tester, 'inversiones');
      await _tapItem(tester, 'investments_show');
      expect(fake.settings.investmentsEnabled, isTrue);

      fake = _fake(navReminder: true);
      await _pumpSettings(tester, fake);
      await _openGroup(tester, 'inversiones');
      await _tapItem(tester, 'investments_nav_reminder');
      expect(fake.settings.navReminderEnabled, isFalse);
    });

    testWidgets('N5 · acciones abren su diálogo en ≤2 toques', (tester) async {
      await _pumpSettings(tester, _fake());
      await _openGroup(tester, 'seguridad');
      await _tapItem(tester, 'pin');
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Cerrar'));
      await _frames(tester);

      await _pumpSettings(tester, _fake());
      await _openGroup(tester, 'acerca');
      await _tapItem(tester, 'about');
      expect(find.byType(AboutDialog), findsOneWidget);

      await _pumpSettings(tester, _fake());
      await _openGroup(tester, 'datos');
      await _tapItem(tester, 'reset_data');
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Borrar todos los datos'), findsWidgets);
      await tester.tap(find.text('Cancelar'));
      await _frames(tester);
    });

    testWidgets('N6 · sin pérdida de features (20 ajustes accionables)',
        (tester) async {
      final fake = _fake(voice: true, investments: true);
      final router = await _pumpSettings(tester, fake);
      final found = <String>{};
      for (final slug in screenBySlug.keys) {
        router.go('/settings/$slug');
        await _frames(tester);
        found.addAll(_itemKeys(tester));
      }
      const expected = <String>{
        'import_excel',
        'export_excel',
        'export_csv',
        'export_pdf',
        'backup',
        'restore',
        'reset_data',
        'sample_switch',
        'categories',
        'recurring',
        'subscriptions',
        'pin',
        'voice',
        'voice_test',
        'dark_mode',
        'investments_show',
        'investments_nav_reminder',
        'investments_portfolio',
        'about',
        'loans',
      };
      expect(found.containsAll(expected), isTrue,
          reason: 'faltan ajustes: ${expected.difference(found)}');
      expect(found.length, expected.length,
          reason: 'ajustes de más: ${found.difference(expected)}');
    });

    testWidgets('N7 · grupo Idioma ofrece selector real Auto/Español/English',
        (tester) async {
      final fake = _fake();
      await _pumpSettings(tester, fake);
      expect(
          find.byKey(const ValueKey('settings_group_idioma')), findsOneWidget);
      await _openGroup(tester, 'idioma');
      expect(find.byType(SettingsLanguageScreen), findsOneWidget);
      // Ya NO es el placeholder "Próximamente": hay tres opciones reales.
      expect(find.textContaining('Próximamente'), findsNothing);
      expect(find.byKey(const ValueKey('lang_option_system')), findsOneWidget);
      expect(find.byKey(const ValueKey('lang_option_es')), findsOneWidget);
      expect(find.byKey(const ValueKey('lang_option_en')), findsOneWidget);
      // Seleccionar English aplica y persiste en AppSettings.
      await tester.tap(find.byKey(const ValueKey('lang_option_en')));
      await _frames(tester);
      expect(fake.settings.localeMode, 'en');
    });

    testWidgets('N8 · Probar registro por voz es condicional al switch',
        (tester) async {
      await _pumpSettings(tester, _fake(voice: false));
      await _openGroup(tester, 'general');
      expect(
          find.byKey(const ValueKey('settings_item_voice_test')), findsNothing);

      await _pumpSettings(tester, _fake(voice: true));
      await _openGroup(tester, 'general');
      expect(find.byKey(const ValueKey('settings_item_voice_test')),
          findsOneWidget);
    });

    testWidgets('N9 · acceso a Portafolio condicionado a Mostrar Inversiones',
        (tester) async {
      // Apagado → la fila existe pero NO navega.
      await _pumpSettings(tester, _fake(investments: false));
      await _openGroup(tester, 'inversiones');
      expect(find.byKey(const ValueKey('settings_item_investments_portfolio')),
          findsOneWidget);
      await _tapItem(tester, 'investments_portfolio');
      expect(find.byType(SettingsInvestmentsScreen), findsOneWidget);
      expect(find.text('investments'), findsNothing);

      // Encendido → navega a la pantalla del portafolio.
      await _pumpSettings(tester, _fake(investments: true));
      await _openGroup(tester, 'inversiones');
      await _tapItem(tester, 'investments_portfolio');
      expect(find.text('investments'), findsWidgets);
    });

    testWidgets('N10 · volver desde una subsección regresa al hub',
        (tester) async {
      await _pumpSettings(tester, _fake());
      await _openGroup(tester, 'general');
      expect(find.byType(SettingsGeneralScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await _frames(tester);
      expect(find.byType(SettingsGeneralScreen), findsNothing);
      expect(
          find.byKey(const ValueKey('settings_group_general')), findsOneWidget);
    });

    testWidgets('N11 · la pestaña Ajustes sigue seleccionada en subsecciones',
        (tester) async {
      await _pumpSettings(tester, _fake());
      await _openGroup(tester, 'datos');
      final nav = tester.widget<MainNavBar>(find.byType(MainNavBar));
      expect(nav.location, '/settings');
    });

    testWidgets('N12 · indicador de último respaldo visible en Datos',
        (tester) async {
      await _pumpSettings(tester, _fake());
      await _openGroup(tester, 'datos');
      expect(
          find.byKey(const ValueKey('settings_backup_status')), findsOneWidget);
      expect(find.textContaining('Sin respaldos'), findsOneWidget);
    });

    testWidgets('N13 · router de producción resuelve las 6 rutas hijas',
        (tester) async {
      final router = buildRouter();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepoProvider.overrideWith((ref) async => _fake())
          ],
          child: MaterialApp.router(
            theme: NoovaTheme.lightTheme,
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      await _frames(tester);
      for (final slug in screenBySlug.keys) {
        router.go('/settings/$slug');
        await _frames(tester);
        expect(_path(router), '/settings/$slug',
            reason: 'la ruta /settings/$slug no resolvió en el router real');
        expect(find.byType(screenBySlug[slug]!), findsOneWidget);
      }
    });
  });
}
