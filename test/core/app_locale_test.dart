import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/app_locale.dart';

void main() {
  group('resolveAppLocale — modos fijos (FR-002/FR-004)', () {
    test('Español siempre resuelve a es (ignora el sistema)', () {
      expect(resolveAppLocale(AppLocaleMode.es, const Locale('en')),
          const Locale('es'));
      expect(resolveAppLocale(AppLocaleMode.es, const Locale('es')),
          const Locale('es'));
    });

    test('English siempre resuelve a en (ignora el sistema)', () {
      expect(resolveAppLocale(AppLocaleMode.en, const Locale('es')),
          const Locale('en'));
      expect(resolveAppLocale(AppLocaleMode.en, const Locale('fr')),
          const Locale('en'));
    });
  });

  group('resolveAppLocale — Auto (sistema + respaldo es) (FR-004/SC-003)', () {
    test('Auto con sistema en inglés -> en', () {
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('en')),
          const Locale('en'));
    });

    test('Auto con sistema en español -> es', () {
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('es')),
          const Locale('es'));
    });

    test('Auto con sistema NO soportado (fr) -> es (respaldo)', () {
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('fr')),
          const Locale('es'));
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('pt')),
          const Locale('es'));
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('de')),
          const Locale('es'));
    });

    test('Auto resuelve por languageCode ignorando la región', () {
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('en', 'US')),
          const Locale('en'));
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('es', 'MX')),
          const Locale('es'));
      expect(resolveAppLocale(AppLocaleMode.system, const Locale('es', '419')),
          const Locale('es'));
    });
  });

  group('AppLocaleMode serialización (D3 / FR-008)', () {
    test('fromStorage: null o desconocido -> es (respaldo seguro)', () {
      expect(AppLocaleMode.fromStorage(null), AppLocaleMode.es);
      expect(AppLocaleMode.fromStorage(''), AppLocaleMode.es);
      expect(AppLocaleMode.fromStorage('garbage'), AppLocaleMode.es);
      expect(AppLocaleMode.fromStorage('ES'), AppLocaleMode.es);
    });

    test('fromStorage reconoce los valores válidos', () {
      expect(AppLocaleMode.fromStorage('es'), AppLocaleMode.es);
      expect(AppLocaleMode.fromStorage('en'), AppLocaleMode.en);
      expect(AppLocaleMode.fromStorage('system'), AppLocaleMode.system);
    });

    test('toStorage hace round-trip estable', () {
      for (final m in AppLocaleMode.values) {
        expect(AppLocaleMode.fromStorage(m.toStorage()), m);
      }
      expect(AppLocaleMode.es.toStorage(), 'es');
      expect(AppLocaleMode.en.toStorage(), 'en');
      expect(AppLocaleMode.system.toStorage(), 'system');
    });
  });

  group('supportedAppLocales — solo es/en, LTR (FR-005/FR-006)', () {
    test('son exactamente español e inglés, es primero', () {
      expect(supportedAppLocales, const [Locale('es'), Locale('en')]);
      expect(supportedAppLocales.length, 2);
    });
  });
}
