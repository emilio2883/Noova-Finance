import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/app_locale.dart';
import 'package:noova_finance/core/locale_provider.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';

/// In-memory SettingsRepository: no Isar needed. Holds one AppSettings row so a
/// second provider container (a simulated app "restart") reads the same value.
class _FakeSettingsRepo implements SettingsRepository {
  AppSettings settings;
  _FakeSettingsRepo(this.settings);

  @override
  Future<AppSettings> get() async => settings;

  @override
  Future<void> update(AppSettings s) async => settings = s;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

ProviderContainer _container(_FakeSettingsRepo repo) {
  final c = ProviderContainer(
    overrides: [settingsRepoProvider.overrideWith((ref) async => repo)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('AppSettings.localeMode — default sistema (nuevo)', () {
    test('el modelo nuevo arranca en "system"', () {
      expect(AppSettings().localeMode, 'system');
    });

    test('acepta explícitamente el valor', () {
      expect(AppSettings(localeMode: 'en').localeMode, 'en');
    });
  });

  group('LocaleModeNotifier — default, cambio y persistencia (SC-004)', () {
    test('estado inicial por defecto sigue al sistema', () async {
      final c = _container(_FakeSettingsRepo(AppSettings()));
      await c.read(localeModeProvider.notifier).initialized;
      final mode = c.read(localeModeProvider);
      expect(mode, AppLocaleMode.system);
    });

    test('setMode persiste en AppSettings y actualiza el estado', () async {
      final repo = _FakeSettingsRepo(AppSettings());
      final c = _container(repo);
      await c.read(localeModeProvider.notifier).initialized;

      await c.read(localeModeProvider.notifier).setMode(AppLocaleMode.en);

      expect(c.read(localeModeProvider), AppLocaleMode.en);
      expect(repo.settings.localeMode, 'en');
    });

    test('persistencia tras reinicio: una nueva instancia relee "en"',
        () async {
      final repo = _FakeSettingsRepo(AppSettings());
      final c1 = _container(repo);
      await c1.read(localeModeProvider.notifier).initialized;
      await c1.read(localeModeProvider.notifier).setMode(AppLocaleMode.en);
      expect(repo.settings.localeMode, 'en');

      // Simula reinicio: nuevo ProviderContainer sobre el mismo almacenamiento.
      final c2 = _container(repo);
      await c2.read(localeModeProvider.notifier).initialized;
      expect(c2.read(localeModeProvider), AppLocaleMode.en);
    });

    test('preferencia corrupta en disco se lee como Español', () async {
      final repo = _FakeSettingsRepo(AppSettings(localeMode: 'zzz'));
      final c = _container(repo);
      await c.read(localeModeProvider.notifier).initialized;
      expect(c.read(localeModeProvider), AppLocaleMode.es);
    });
  });
}
