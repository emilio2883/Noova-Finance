import 'package:flutter/widgets.dart';

/// Preferencia de idioma persistida (AppSettings.localeMode).
///
/// - [system]  → sigue el idioma del sistema (respaldo español).
/// - [es]      → Español (default de fábrica).
/// - [en]      → English.
enum AppLocaleMode {
  system,
  es,
  en;

  /// Serializa a/desde `String` para `AppSettings` ('es' | 'en' | 'system').
  ///
  /// Cualquier valor nulo o desconocido (preferencia corrupta) se trata como
  /// [AppLocaleMode.es] (respaldo seguro, FR-008 / US4).
  static AppLocaleMode fromStorage(String? value) {
    switch (value) {
      case 'en':
        return AppLocaleMode.en;
      case 'system':
        return AppLocaleMode.system;
      default:
        return AppLocaleMode.es;
    }
  }

  String toStorage() {
    switch (this) {
      case AppLocaleMode.es:
        return 'es';
      case AppLocaleMode.en:
        return 'en';
      case AppLocaleMode.system:
        return 'system';
    }
  }
}

/// Idiomas soportados por la app: exactamente español e inglés (LTR), con el
/// español primero como default de plantilla. Sin RTL (FR-005 / FR-006).
const List<Locale> supportedAppLocales = <Locale>[
  Locale('es'),
  Locale('en'),
];

/// Resuelve el locale efectivo combinando el modo persistido con el locale del
/// sistema. Función pura (sin widgets) → testeable en unit (SC-003).
///
/// Regla: se resuelve por `languageCode`, ignorando la región (`en-US`→en,
/// `es-MX`→es, `fr`→es).
Locale resolveAppLocale(AppLocaleMode mode, Locale systemLocale) {
  switch (mode) {
    case AppLocaleMode.es:
      return const Locale('es');
    case AppLocaleMode.en:
      return const Locale('en');
    case AppLocaleMode.system:
      return systemLocale.languageCode == 'en'
          ? const Locale('en')
          : const Locale('es');
  }
}
