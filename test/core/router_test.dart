import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/app.dart';
import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/router.dart';

/// Pumps the real app so we get the theme + the stable GoRouter instance built
/// by [_NoovaAppState]. Returns the live router once the first frames settle.
/// Uses fixed pumps (never pumpAndSettle) because DB-backed screens keep an
/// indeterminate progress indicator spinning in the test environment.
Future<GoRouter> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: NoovaApp()));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

String _path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
  });

  testWidgets('cold start resuelve a /dashboard (initialLocation)',
      (tester) async {
    final router = await _pumpApp(tester);
    expect(_path(router), '/dashboard');
  });

  testWidgets('redirect respeta onboarding incompleto -> /onboarding',
      (tester) async {
    AppFlags.onboardingDone = false;
    final router = await _pumpApp(tester);
    expect(_path(router), '/onboarding');
  });

  testWidgets('redirect respeta bloqueo activo -> /lock', (tester) async {
    UnlockState.instance.pinRequired = true;
    UnlockState.instance.unlocked = false;
    final router = await _pumpApp(tester);
    expect(_path(router), '/lock');
  });

  testWidgets('Inversiones es accesible siempre (sin rebote por feature flag)',
      (tester) async {
    final router = await _pumpApp(tester);
    router.go('/investments');
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(_path(router), '/investments');
  });
}
