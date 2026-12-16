import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/features/transaction/quick_add_modal.dart';

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('Guardar/Cerrar visibles con textScale 2.0 en altura 500', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: NoovaTheme.lightTheme,
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: const SizedBox(height: 500, child: QuickAddModal()),
            ),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);

    final save = find.byKey(const ValueKey('quickAddSave'));
    final close = find.byKey(const ValueKey('quickAddClose'));
    expect(save, findsOneWidget);
    expect(close, findsOneWidget);

    final saveRect = tester.getRect(save);
    final closeRect = tester.getRect(close);
    // El footer fijo debe quedar dentro del viewport, no empujado fuera por
    // el contenido scrollable a 200% de fuente.
    expect(saveRect.top, greaterThanOrEqualTo(0));
    expect(saveRect.bottom, lessThanOrEqualTo(500));
    expect(closeRect.bottom, lessThanOrEqualTo(500));
  });
}
