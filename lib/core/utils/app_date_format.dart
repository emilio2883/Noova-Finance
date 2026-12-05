import 'dart:ui' show Locale;

/// Locale-aware UI date formatting (ADR-010, D2).
///
/// Dates in the interface follow the effective locale order (e.g. `4/12/2026`
/// for `es`, `12/4/2026` for `en`). Interchange formats (CSV/Excel exports and
/// internal date keys) are intentionally NOT localized elsewhere and must not
/// use this helper.
class AppDateFormat {
  final Locale locale;
  AppDateFormat._(this.locale);

  static AppDateFormat of(Locale locale) => AppDateFormat._(locale);

  /// Short numeric date for the locale. `en` uses month/day/year; `es`
  /// (default, LTR) uses day/month/year. Deterministic and free of intl locale
  /// data initialization, valid for the two supported locales.
  String short(DateTime d) => locale.languageCode == 'en'
      ? '${d.month}/${d.day}/${d.year}'
      : '${d.day}/${d.month}/${d.year}';
}
