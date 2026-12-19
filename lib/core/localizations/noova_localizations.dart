import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import '../../l10n/app_localizations.dart';

/// Delegates used by the app and by widget tests so the Spanish calendar
/// shows `L M M J V S D` instead of Flutter's default `L M X J V S D`.
const List<LocalizationsDelegate<dynamic>> noovaLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      NoovaMaterialLocalizationsDelegate(),
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ];

/// Spanish Material localizations with the weekday mnemonic requested by users:
/// Wednesday is `M` (miércoles), not the default `X` used by intl.
///
// ignore: deprecated_member_use
class NoovaMaterialLocalizationEs extends MaterialLocalizationEs {
  const NoovaMaterialLocalizationEs({
    super.localeName = 'es',
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  });

  @override
  List<String> get narrowWeekdays => const <String>[
    'D',
    'L',
    'M',
    'M',
    'J',
    'V',
    'S',
  ];
}

class NoovaMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const NoovaMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'es' || locale.languageCode == 'en';

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    if (locale.languageCode != 'es') {
      return GlobalMaterialLocalizations.delegate.load(locale);
    }
    // This initializes intl date symbols synchronously, just like Flutter's
    // own delegate, without loading the full date data bundle asynchronously.
    GlobalMaterialLocalizations.delegate.load(locale);
    final name = intl.Intl.canonicalizedLocale(locale.toString());
    final formatLocale = intl.DateFormat.localeExists(name)
        ? name
        : locale.languageCode;
    return SynchronousFuture<MaterialLocalizations>(
      NoovaMaterialLocalizationEs(
        localeName: name,
        fullYearFormat: intl.DateFormat.y(formatLocale),
        compactDateFormat: intl.DateFormat.yMd(formatLocale),
        shortDateFormat: intl.DateFormat.yMMMd(formatLocale),
        mediumDateFormat: intl.DateFormat.MMMEd(formatLocale),
        longDateFormat: intl.DateFormat.yMMMMEEEEd(formatLocale),
        yearMonthFormat: intl.DateFormat.yMMMM(formatLocale),
        shortMonthDayFormat: intl.DateFormat.MMMd(formatLocale),
        decimalFormat: intl.NumberFormat.decimalPattern(formatLocale),
        twoDigitZeroPaddedFormat: intl.NumberFormat('00', formatLocale),
      ),
    );
  }

  @override
  bool shouldReload(NoovaMaterialLocalizationsDelegate old) => false;
}
