import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/core/localizations/noova_localizations.dart';

/// Wraps [child] in a MaterialApp that carries the app's real localization
/// delegates and supported locales. Defaults to Spanish so assertions about
/// the Spanish catalog stay stable regardless of the host test locale.
Widget wrapL10n(
  Widget child, {
  Locale locale = const Locale('es'),
  ThemeData? theme,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: noovaLocalizationsDelegates,
    theme: theme,
    home: child,
  );
}
