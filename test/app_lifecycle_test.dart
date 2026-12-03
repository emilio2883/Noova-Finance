import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/app.dart';
import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/app_lifecycle.dart';
import 'package:noova_finance/core/router.dart';
import 'package:noova_finance/features/transaction/providers/draft_provider.dart';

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

void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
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

    test('resume sin borrador va a Inicio', () {
      expect(
        resolveEntryDestination(
          isResume: true,
          onboardingDone: true,
          lockRequired: false,
          unlocked: false,
          activeDraftCount: 0,
        ),
        EntryDestination.dashboard,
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
        EntryDestination.dashboard,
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

  testWidgets('paused→resumed aterriza en Inicio desde otra pantalla',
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

    expect(_path(router), '/dashboard');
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
}
