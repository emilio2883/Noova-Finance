import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/app.dart';
import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/app_lifecycle.dart';
import 'package:noova_finance/core/router.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/features/auth/lock_screen.dart';
import 'package:noova_finance/data/services/pin_hasher.dart';
import 'package:noova_finance/features/transaction/providers/draft_provider.dart';
import 'package:noova_finance/features/transaction/quick_add_modal.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String _path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

/// Pumps the real app and returns the live router (built once by the root
/// state — the same instance the lifecycle observer drives).
Future<GoRouter> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: NoovaApp()));
  await _settle(tester);
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

WidgetsBindingObserver _observerOf(WidgetTester tester) =>
    tester.state(find.byType(NoovaApp)) as WidgetsBindingObserver;

/// Fake settings repo so `LockGate` resolves a PIN hash without a real DB read
/// for the lock route (the rest of the app still uses the real providers).
class _FakeSettingsRepo implements SettingsRepository {
  AppSettings _settings;
  _FakeSettingsRepo(this._settings);

  @override
  Future<AppSettings> get() async => _settings;

  @override
  Future<void> update(AppSettings s) async => _settings = s;
}

/// Pumps the real app with a PIN configured (and the given unlock state) and
/// returns the live router. `unlocked:true` starts on Inicio as a logged-in
/// session; `unlocked:false` simulates a cold start that lands on /lock.
Future<GoRouter> _pumpAppWithPin(
  WidgetTester tester, {
  bool unlocked = true,
}) async {
  UnlockState.instance.pinRequired = true;
  UnlockState.instance.unlocked = unlocked;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepoProvider.overrideWith(
          (ref) async => _FakeSettingsRepo(AppSettings(pinHash: '1234')),
        ),
      ],
      child: const NoovaApp(),
    ),
  );
  await _settle(tester);
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Future<void> _enterPin(WidgetTester tester, String pin) async {
  for (final ch in pin.split('')) {
    await tester.tap(find.text(ch));
    await tester.pump();
  }
}

void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
    // Keep the opportunistic legacy→v2 re-hash fast in tests.
    PinHasher.targetIterations = 1000;
  });

  group('resolveEntryDestination (función pura)', () {
    test('onboarding incompleto precede a bloqueo y borrador', () {
      expect(
        resolveEntryDestination(
          isResume: true,
          onboardingDone: false,
          lockRequired: true,
          unlocked: false,
          activeDraftCount: 3,
        ),
        EntryDestination.onboarding,
      );
    });

    test('bloqueo activo gana sobre el destino por defecto', () {
      expect(
        resolveEntryDestination(
          isResume: true,
          onboardingDone: true,
          lockRequired: true,
          unlocked: false,
          activeDraftCount: 0,
        ),
        EntryDestination.lock,
      );
    });

    test('resume con borrador activo preserva la pantalla', () {
      expect(
        resolveEntryDestination(
          isResume: true,
          onboardingDone: true,
          lockRequired: false,
          unlocked: false,
          activeDraftCount: 1,
        ),
        EntryDestination.preserve,
      );
    });

    test('resume sin borrador preserva la pantalla actual', () {
      expect(
        resolveEntryDestination(
          isResume: true,
          onboardingDone: true,
          lockRequired: false,
          unlocked: false,
          activeDraftCount: 0,
        ),
        EntryDestination.preserve,
      );
    });

    test('cold start NO preserva borrador aunque el contador > 0 (FR-013)', () {
      expect(
        resolveEntryDestination(
          isResume: false,
          onboardingDone: true,
          lockRequired: false,
          unlocked: false,
          activeDraftCount: 5,
        ),
        EntryDestination.dashboard,
      );
    });

    test('desbloqueado con pin requerido ya no bloquea', () {
      expect(
        resolveEntryDestination(
          isResume: true,
          onboardingDone: true,
          lockRequired: true,
          unlocked: true,
          activeDraftCount: 0,
        ),
        EntryDestination.preserve,
      );
    });
  });

  group('entryNavigationTarget (idempotencia, D6/FR-014)', () {
    test('preserve no navega', () {
      expect(
          entryNavigationTarget(EntryDestination.preserve, '/goals'), isNull);
    });
    test('dashboard ya estando en /dashboard es no-op', () {
      expect(
        entryNavigationTarget(EntryDestination.dashboard, '/dashboard'),
        isNull,
      );
    });
    test('dashboard desde otra ruta navega a /dashboard', () {
      expect(
        entryNavigationTarget(EntryDestination.dashboard, '/goals'),
        '/dashboard',
      );
    });
    test('onboarding ya estando en /onboarding es no-op', () {
      expect(
        entryNavigationTarget(EntryDestination.onboarding, '/onboarding'),
        isNull,
      );
    });
    test('lock ya estando en /lock es no-op', () {
      expect(entryNavigationTarget(EntryDestination.lock, '/lock'), isNull);
    });
  });

  group('activeDraftCountProvider (contador)', () {
    test('incrementa, decrementa y no baja de cero', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(activeDraftCountProvider.notifier);

      expect(container.read(activeDraftCountProvider), 0);
      notifier.increment();
      expect(container.read(activeDraftCountProvider), 1);
      notifier.increment();
      expect(container.read(activeDraftCountProvider), 2);
      notifier.decrement();
      expect(container.read(activeDraftCountProvider), 1);
      notifier.decrement();
      notifier.decrement(); // extra decrement clamps at 0
      expect(container.read(activeDraftCountProvider), 0);
    });

    test('reset vuelve a cero', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(activeDraftCountProvider.notifier);
      notifier.increment();
      notifier.increment();
      notifier.reset();
      expect(container.read(activeDraftCountProvider), 0);
    });
  });

  group('shouldRelockOnResume (función pura, FR-001/003/007/011/012)', () {
    test('sin PIN nunca re-bloquea (no-op, comportamiento Cambio 2 intacto)',
        () {
      expect(
        shouldRelockOnResume(
          pinRequired: false,
          wentToBackground: true,
          backgroundDuration: const Duration(seconds: 10),
        ),
        isFalse,
      );
    });

    test('con PIN sin paso a segundo plano (cold start) no re-bloquea', () {
      expect(
        shouldRelockOnResume(
          pinRequired: true,
          wentToBackground: false,
          backgroundDuration: Duration.zero,
        ),
        isFalse,
      );
    });

    test('con PIN + background + grace 0 re-bloquea inmediatamente', () {
      expect(
        shouldRelockOnResume(
          pinRequired: true,
          wentToBackground: true,
          backgroundDuration: Duration.zero,
        ),
        isTrue,
      );
    });

    test('dentro del grace period NO re-bloquea', () {
      expect(
        shouldRelockOnResume(
          pinRequired: true,
          wentToBackground: true,
          backgroundDuration: const Duration(seconds: 1),
          grace: const Duration(seconds: 2),
        ),
        isFalse,
      );
    });

    test('fuera del grace period re-bloquea', () {
      expect(
        shouldRelockOnResume(
          pinRequired: true,
          wentToBackground: true,
          backgroundDuration: const Duration(seconds: 3),
          grace: const Duration(seconds: 2),
        ),
        isTrue,
      );
    });

    test('kRelockGracePeriod por defecto es cero (re-bloqueo inmediato)', () {
      expect(kRelockGracePeriod, Duration.zero);
    });

    test('determinista: misma entrada produce misma salida (FR-013)', () {
      bool call() => shouldRelockOnResume(
            pinRequired: true,
            wentToBackground: true,
            backgroundDuration: const Duration(milliseconds: 5),
          );
      expect(call(), call());
    });
  });

  testWidgets(
      'paused→resumed preserva la pantalla actual (no resetea a Inicio)',
      (tester) async {
    final router = await _pumpApp(tester);
    expect(_path(router), '/dashboard');

    // Simula estar en Metas (no-Inicio) al pasar a segundo plano.
    router.go('/goals');
    await _settle(tester);
    expect(_path(router), '/goals');

    final observer = _observerOf(tester);
    observer.didChangeAppLifecycleState(AppLifecycleState.paused);
    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _settle(tester);

    expect(_path(router), '/goals');
  });

  testWidgets('resume con borrador activo NO resetea a Inicio', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NoovaApp()));
    await _settle(tester);
    final ctx = tester.element(find.byType(Scaffold).first);
    final router = GoRouter.of(ctx);
    final container = ProviderScope.containerOf(ctx);

    router.go('/goals');
    await _settle(tester);
    expect(_path(router), '/goals');

    // Hay un borrador de captura con datos abierto.
    container.read(activeDraftCountProvider.notifier).increment();
    expect(container.read(activeDraftCountProvider), 1);

    _observerOf(tester).didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _settle(tester);

    // Se preserva la pantalla; no se navega a Inicio.
    expect(_path(router), '/goals');
  });

  testWidgets('resume con onboarding incompleto permanece en /onboarding',
      (tester) async {
    AppFlags.onboardingDone = false;
    final router = await _pumpApp(tester);
    expect(_path(router), '/onboarding');

    _observerOf(tester).didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _settle(tester);

    expect(_path(router), '/onboarding');
  });

  testWidgets('resume ya estando en Inicio es no-op idempotente',
      (tester) async {
    final router = await _pumpApp(tester);
    expect(_path(router), '/dashboard');

    final observer = _observerOf(tester);
    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _settle(tester);

    expect(_path(router), '/dashboard');
  });

  group('Re-bloqueo con PIN al volver del segundo plano (spec 009)', () {
    testWidgets(
        'con PIN: paused→resumed exige /lock y tras PIN correcto → /dashboard',
        (tester) async {
      final router = await _pumpAppWithPin(tester);
      expect(_path(router), '/dashboard');

      // Estando desbloqueado en Metas, pasa a segundo plano.
      router.go('/goals');
      await _settle(tester);
      expect(_path(router), '/goals');

      final observer = _observerOf(tester);
      observer.didChangeAppLifecycleState(AppLifecycleState.paused);
      observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _settle(tester);

      // Se re-exige el desbloqueo: /lock visible, contenido oculto.
      expect(_path(router), '/lock');
      expect(find.byType(LockScreen), findsOneWidget);
      expect(UnlockState.instance.unlocked, isFalse);

      // PIN correcto → Inicio.
      await _enterPin(tester, '1234');
      await _settle(tester);

      expect(_path(router), '/dashboard');
      expect(UnlockState.instance.unlocked, isTrue);
    });

    testWidgets(
        'con PIN + borrador dirty: resume va a /lock sin mostrar el borrador; unlock → /dashboard',
        (tester) async {
      final router = await _pumpAppWithPin(tester);
      final container = ProviderScope.containerOf(
          tester.element(find.byType(Scaffold).first));

      router.go('/goals');
      await _settle(tester);

      // Simula un borrador de captura con datos.
      container.read(activeDraftCountProvider.notifier).increment();
      expect(container.read(activeDraftCountProvider), 1);

      final observer = _observerOf(tester);
      observer.didChangeAppLifecycleState(AppLifecycleState.paused);
      observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _settle(tester);

      // SEGURIDAD > borrador: /lock primero, borrador NO visible.
      expect(_path(router), '/lock');
      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.byType(QuickAddModal), findsNothing);

      // Tras desbloquear → Inicio (no se restaura el borrador).
      await _enterPin(tester, '1234');
      await _settle(tester);

      expect(_path(router), '/dashboard');
      expect(find.byType(QuickAddModal), findsNothing);
    });

    testWidgets(
        'con PIN: inactive→resumed NO re-bloquea (sin pasar por paused)',
        (tester) async {
      final router = await _pumpAppWithPin(tester);
      router.go('/goals');
      await _settle(tester);
      expect(_path(router), '/goals');

      final observer = _observerOf(tester);
      observer.didChangeAppLifecycleState(AppLifecycleState.inactive);
      observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _settle(tester);

      // No se re-arma el bloqueo: sigue desbloqueado y NO aparece /lock.
      expect(UnlockState.instance.unlocked, isTrue);
      expect(find.byType(LockScreen), findsNothing);
      // El resume normal preserva la pantalla actual (nunca /lock).
      expect(_path(router), '/goals');
    });

    testWidgets('con PIN: cold start y reanudar ya en /lock es idempotente',
        (tester) async {
      // cold start (unlocked=false) → /lock por la guarda existente (FR-007).
      final router = await _pumpAppWithPin(tester, unlocked: false);
      expect(_path(router), '/lock');
      expect(find.byType(LockScreen), findsOneWidget);

      final observer = _observerOf(tester);
      observer.didChangeAppLifecycleState(AppLifecycleState.paused);
      observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _settle(tester);
      expect(_path(router), '/lock');

      // Segundo pause→resume: mismo destino, sin navegación espuria.
      observer.didChangeAppLifecycleState(AppLifecycleState.paused);
      observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await _settle(tester);
      expect(_path(router), '/lock');
    });
  });
}
