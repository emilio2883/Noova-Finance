import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/features/transaction/providers/draft_provider.dart';
import 'package:noova_finance/features/transaction/quick_add_modal.dart';

/// Wraps [QuickAddModal] in the Noova theme (it reads `context.app`) and a
/// ProviderScope, exposing the container so we can read the draft counter.
Future<ProviderContainer> _pumpModal(
  WidgetTester tester, {
  required ValueNotifier<bool> visible,
}) async {
  late ProviderContainer container;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: NoovaTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (ctx) {
              container = ProviderScope.containerOf(ctx);
              return ValueListenableBuilder<bool>(
                valueListenable: visible,
                builder: (_, show, __) =>
                    show ? const QuickAddModal() : const SizedBox.shrink(),
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump(); // let the post-frame registration run
  await tester.pump();
  return container;
}

/// Pumps a fixed number of frames (never pumpAndSettle: the category loader
/// keeps an indeterminate spinner alive in the test environment).
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Opens [QuickAddModal] as a real modal bottom sheet and returns its state
/// (which is a [WidgetsBindingObserver]) so we can drive the resume event.
Future<WidgetsBindingObserver> _openModalViaSheet(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: NoovaTheme.lightTheme,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: ElevatedButton(
                onPressed: () => showModalBottomSheet(
                  context: ctx,
                  isScrollControlled: true,
                  builder: (_) => const QuickAddModal(),
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await _pumpFrames(tester); // sheet open animation
  expect(find.byType(QuickAddModal), findsOneWidget);
  return tester.state(find.byType(QuickAddModal)) as WidgetsBindingObserver;
}

void main() {
  testWidgets('modal vacío NO es borrador (FR-008)', (tester) async {
    final visible = ValueNotifier(true);
    final container = await _pumpModal(tester, visible: visible);

    expect(container.read(activeDraftCountProvider), 0);
  });

  testWidgets('introducir un dato cuenta como borrador y no se duplica',
      (tester) async {
    final visible = ValueNotifier(true);
    final container = await _pumpModal(tester, visible: visible);

    // Descripción: el segundo TextField (el primero es el monto).
    await tester.enterText(find.byType(TextField).at(1), 'Café');
    await tester.pump();
    expect(container.read(activeDraftCountProvider), 1);

    // Seguir escribiendo en el mismo borrador no vuelve a contar.
    await tester.enterText(find.byType(TextField).at(1), 'Café con leche');
    await tester.pump();
    expect(container.read(activeDraftCountProvider), 1);
  });

  testWidgets('al cerrar/descartar el modal el contador vuelve a cero',
      (tester) async {
    final visible = ValueNotifier(true);
    final container = await _pumpModal(tester, visible: visible);

    await tester.enterText(find.byType(TextField).at(1), 'Café');
    await tester.pump();
    expect(container.read(activeDraftCountProvider), 1);

    // Descartar la hoja (dispose) libera el conteo.
    visible.value = false;
    await tester.pump();
    await tester.pump();
    expect(container.read(activeDraftCountProvider), 0);
  });

  // D4b: al reanudar, una hoja de captura VACÍA se descarta (no es borrador y
  // no debe quedar como overlay sobre Inicio), pero una hoja CON datos se
  // conserva.
  testWidgets('resume descarta la hoja vacía (D4b)', (tester) async {
    final observer = await _openModalViaSheet(tester);
    expect(find.byType(QuickAddModal), findsOneWidget);

    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _pumpFrames(tester);

    expect(find.byType(QuickAddModal), findsNothing);
  });

  testWidgets('resume conserva la hoja con datos (D4b)', (tester) async {
    final observer = await _openModalViaSheet(tester);
    await tester.enterText(find.byType(TextField).at(1), 'Café');
    await tester.pump();

    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _pumpFrames(tester);

    expect(find.byType(QuickAddModal), findsOneWidget);
  });
}
