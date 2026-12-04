import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/app.dart';
import 'package:noova_finance/core/app_flags.dart';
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

/// SC-003 / US5 — con modo Auto el idioma efectivo sigue al sistema cuando es
/// es/en y cae a Español en cualquier otro caso.
void main() {
  setUp(() {
    AppFlags.onboardingDone = true;
    AppFlags.investmentsEnabled = false;
    AppFlags.voiceEntryEnabled = false;
    UnlockState.instance.pinRequired = false;
    UnlockState.instance.unlocked = false;
  });

  Future<void> pumpAuto(WidgetTester tester, Locale system) async {
    tester.binding.platformDispatcher.localeTestValue = system;
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepoProvider.overrideWith((ref) async =>
              _FakeSettingsRepo(AppSettings(localeMode: 'system'))),
          dashboardProvider.overrideWith((ref) async => throw Exception('x')),
        ],
        child: const NoovaApp(),
      ),
    );
    await _frames(tester);
  }

  testWidgets('Auto + sistema en inglés -> app en inglés', (tester) async {
    await pumpAuto(tester, const Locale('en'));
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Ajustes'), findsNothing);
  });

  testWidgets('Auto + sistema en español -> app en español', (tester) async {
    await pumpAuto(tester, const Locale('es'));
    expect(find.text('Ajustes'), findsWidgets);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('Auto + sistema no soportado (fr) -> respaldo español',
      (tester) async {
    await pumpAuto(tester, const Locale('fr'));
    expect(find.text('Ajustes'), findsWidgets);
    expect(find.text('Settings'), findsNothing);
  });
}
