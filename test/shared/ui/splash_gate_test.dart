import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/shared/ui/splash_gate.dart';

void main() {
  testWidgets('showSplash off: renderea el child directo (sin overlay)', (
    t,
  ) async {
    AppFlags.showSplash = false;
    await t.pumpWidget(
      const MaterialApp(
        home: SplashGate(child: Scaffold(body: Text('APP'))),
      ),
    );
    await t.pump();
    expect(find.text('APP'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('showSplash on: revela el child y quita el overlay', (t) async {
    AppFlags.showSplash = true;
    addTearDown(() => AppFlags.showSplash = false);
    await t.pumpWidget(
      const MaterialApp(
        home: SplashGate(child: Scaffold(body: Text('APP'))),
      ),
    );
    await t.pump();
    // El contenido existe desde el inicio (debajo del overlay de revelado).
    expect(find.text('APP'), findsOneWidget);
    // La animación termina y el overlay desaparece.
    await t.pumpAndSettle(
      const Duration(milliseconds: 50),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
    expect(find.text('APP'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
