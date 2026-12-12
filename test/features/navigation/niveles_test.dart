import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/features/settings/screens/settings_basic_screen.dart';
import 'package:noova_finance/shared/widgets/main_nav_bar.dart';

import '../../support/l10n.dart';

Widget _scope(Widget child) => ProviderScope(
      child: wrapL10n(child, theme: NoovaTheme.lightTheme),
    );

void main() {
  group('Barra inferior — hubs de nivel (017)', () {
    testWidgets(
        'Nivel 101 abre menú con Préstamo/Metas/Suscripciones/Presupuestos',
        (t) async {
      await t.pumpWidget(_scope(const Scaffold(
        body: MainNavBar(location: '/dashboard'),
      )));
      await t.pump();

      expect(find.text('Nivel 101'), findsOneWidget);
      expect(find.text('Nivel Pro'), findsOneWidget);

      await t.tap(find.text('Nivel 101'));
      await t.pumpAndSettle();

      expect(find.text('Préstamo'), findsOneWidget);
      expect(find.text('Metas'), findsOneWidget);
      expect(find.text('Suscripciones'), findsOneWidget);
      expect(find.text('Presupuestos'), findsOneWidget);
    });

    testWidgets('Nivel Pro abre menú avanzado', (t) async {
      await t.pumpWidget(_scope(const Scaffold(
        body: MainNavBar(location: '/dashboard'),
      )));
      await t.pump();

      await t.tap(find.text('Nivel Pro'));
      await t.pumpAndSettle();

      expect(find.text('Inversiones / Portafolio'), findsOneWidget);
      expect(find.text('Préstamos y Deudas'), findsOneWidget);
      expect(find.text('QR / CUFE'), findsOneWidget);
      expect(find.text('Mi Retiro'), findsOneWidget);
    });
  });

  group('Ajustes → Funciones Básicas (017)', () {
    testWidgets('lista Préstamo, Metas y Suscripciones', (t) async {
      t.view.physicalSize = const Size(900, 1400);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await t.pumpWidget(_scope(const SettingsBasicScreen()));
      await t.pumpAndSettle();

      expect(find.text('Préstamo'), findsOneWidget);
      expect(find.text('Metas'), findsOneWidget);
      expect(find.text('Suscripciones'), findsOneWidget);
    });
  });
}
