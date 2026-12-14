import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/app.dart';
import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/router.dart';

/// US6 / FR-011 / FR-012 — Abrir la app desde una notificación entra a Inicio y
/// en v1 se ignora cualquier destino/deep-link (no hay routing por payload).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String _path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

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

  testWidgets('arranque desde notificación (cold start) aterriza en /dashboard',
      (tester) async {
    final router = await _pumpApp(tester);
    expect(_path(router), '/dashboard');
  });

  testWidgets(
      'abrir desde notificación con la app en otra pantalla preserva la pantalla',
      (tester) async {
    final router = await _pumpApp(tester);

    // Estaba en otra pantalla cuando llega el resume de la notificación.
    router.go('/settings');
    await _settle(tester);
    expect(_path(router), '/settings');

    // v1 ignora el payload; el resume ya no resetea a Inicio (spec 023 FR-002).
    _observerOf(tester).didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _settle(tester);

    expect(_path(router), '/settings');
  });

  test(
      'notification_service NO registra onDidReceiveNotificationResponse '
      '(FR-011/FR-012: sin deep-link en v1)', () {
    final candidates = <String>[
      'lib/core/services/notification_service.dart',
      '../lib/core/services/notification_service.dart',
      '${Directory.current.path}/lib/core/services/notification_service.dart',
    ];
    File? file;
    for (final c in candidates) {
      final f = File(c);
      if (f.existsSync()) {
        file = f;
        break;
      }
    }
    expect(file, isNotNull,
        reason:
            'no se encontró notification_service.dart (cwd=${Directory.current.path})');

    final src = file!.readAsStringSync();
    // Sin handler de toque → sin navegación profunda: la app entra a Inicio.
    expect(src.contains('onDidReceiveNotificationResponse'), isFalse,
        reason: 'v1 no debe registrar onDidReceiveNotificationResponse');
    expect(src.contains('onDidReceiveBackgroundNotificationResponse'), isFalse,
        reason: 'v1 no debe registrar respuestas en segundo plano');
    expect(src.contains('getNotificationAppLaunchDetails'), isFalse,
        reason: 'v1 no debe inspeccionar el payload de lanzamiento');
  });
}
