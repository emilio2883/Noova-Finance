import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/features/onboarding/onboarding_screen.dart';

import '../../support/l10n.dart';

Widget _app(Widget child) =>
    ProviderScope(child: wrapL10n(child, theme: NoovaTheme.lightTheme));

Future<void> _frames(WidgetTester t, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 40));
  }
}

void main() {
  testWidgets('onboarding: "Saltar" presente y selección con check inmediato', (
    t,
  ) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 1.0;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
    });

    await t.pumpWidget(_app(const OnboardingScreen()));
    await _frames(t);

    // Global skip is available from the start.
    expect(find.byKey(const ValueKey('onboardSkipTop')), findsOneWidget);

    // Welcome → features → how-to-start.
    await t.tap(find.byType(FilledButton).first);
    await _frames(t, 20);
    await t.tap(find.byKey(const ValueKey('onboardFeaturesContinue')));
    await _frames(t, 20);

    // Choosing "import" shows an immediate check (visual confirmation).
    await t.tap(find.byKey(const ValueKey('onboardChooseImport')));
    await t.pump();
    expect(find.byIcon(Icons.check_circle), findsWidgets);

    // Let the brief delay + page transition finish (no pending timers).
    await _frames(t, 20);
  });
}
