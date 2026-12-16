import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/app.dart';
import 'package:noova_finance/core/app_flags.dart';
import 'package:noova_finance/core/app_locale.dart';
import 'package:noova_finance/core/locale_provider.dart';
import 'package:noova_finance/core/router.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/features/dashboard/providers/dashboard_provider.dart';

class _FakeSettingsRepo implements SettingsRepository {
  AppSettings settings;
  _FakeSettingsRepo(this.settings);
  @override
  Future<AppSettings> get() async => settings;
  @override
  Future<void> update(AppSettings s) async => settings = s;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

Future<void> _frames(WidgetTester tester, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// SC-001 / FR-003 / FR-009 — cambiar el modo de idioma reconstruye el
/// MaterialApp raíz y actualiza la UI EN VIVO (sin reiniciar). Usa la barra de
/// navegación como superficie observable (siempre montada en el dashboard).
void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    AppFlags.voiceEntryEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
  });

  testWidgets('es -> en -> es en vivo sin reiniciar', (tester) async {
    final repo = _FakeSettingsRepo(AppSettings(localeMode: 'es'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepoProvider.overrideWith((ref) async => repo),
          // Evita tocar Isar: el body del dashboard queda en estado de error,
          // pero la barra de navegación (superficie fase a) sí se monta.
          dashboardProvider.overrideWith((ref) async => throw Exception('x')),
        ],
        child: const NoovaApp(),
      ),
    );
    await _frames(tester);

    // Default Español.
    expect(find.text('Ajustes'), findsWidgets);
    expect(find.text('Settings'), findsNothing);

    final container =
        ProviderScope.containerOf(tester.element(find.byType(NoovaApp)));

    // Cambiar a English en vivo.
    await container.read(localeModeProvider.notifier).setMode(AppLocaleMode.en);
    await _frames(tester);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Ajustes'), findsNothing);

    // Volver a Español en vivo.
    await container.read(localeModeProvider.notifier).setMode(AppLocaleMode.es);
    await _frames(tester);
    expect(find.text('Ajustes'), findsWidgets);
    expect(find.text('Settings'), findsNothing);

    // Persistido.
    expect(repo.settings.localeMode, 'es');
  });
}
