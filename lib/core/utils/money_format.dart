import 'dart:ui' show Locale;

import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

import 'decimal_utils.dart';

/// Money formatting for USD/PAB (1:1 peg).
///
/// Constitution Article V: money is exact — never `double`/float. This
/// formatter derives grouping/decimal output from the exact 2-decimal value of
/// a [Decimal] (or an `int amountBps`), formatting the integer part as an `int`
/// and appending the exact 2-digit fraction. It never calls `.format(double)`
/// on a monetary amount.
///
/// [format] preserves the historical `$1,234.56` (en-US separators) output used
/// across the app and existing tests. [forLocale] returns a locale-aware
/// formatter that only changes the separators/symbol, never the exact value.
class MoneyFormat {
  /// Format a [Decimal] as `$1,234.56` (en-US separators), double-free.
  static String format(Decimal value) {
    final core = _splitExact(value);
    final formatted = '${_groupThousands(core.intDigits)}.${core.frac}';
    return core.negative ? '-\$$formatted' : '\$$formatted';
  }

  /// Split into grouped-integer text, exact 2-digit cents and sign, for rich
  /// display where the cents render smaller (spec 040). Double-free.
  static ({String whole, String cents, bool negative}) richParts(
    Decimal value,
  ) {
    final core = _splitExact(value);
    return (
      whole: _groupThousands(core.intDigits),
      cents: core.frac,
      negative: core.negative,
    );
  }

  /// Locale-aware, double-free money formatter (separators/symbol by locale).
  static MoneyLocale forLocale(Locale locale) => MoneyLocale._(locale);

  /// Format for compact display, e.g. "$1.2k" for charts (non-monetary display
  /// approximation for chart axis labels only — never used for exact ledgers).
  static String compact(Decimal value) {
    final negative = value < Decimal.zero;
    final abs = negative ? -value : value;
    final d = abs.toDouble();
    final sign = negative ? '-' : '';
    if (d >= 1000000) {
      return '$sign\$${(d / 1000000).toStringAsFixed(1)}M';
    }
    if (d >= 1000) {
      return '$sign\$${(d / 1000).toStringAsFixed(1)}k';
    }
    return format(value);
  }

  /// Format a percentage with 0 decimals, e.g. "42%". A ratio, not money;
  /// computed with exact integer rounding (no float).
  static String percent(Decimal value) {
    return '${value.round(scale: 0).toBigInt().toInt()}%';
  }

  // --- internal exact helpers -------------------------------------------------

  static _MoneyCore _splitExact(Decimal value) {
    final rounded = value.round(scale: 2);
    final negative = rounded < Decimal.zero;
    final abs = negative ? -rounded : rounded;
    // Hundredths as an exact integer (abs has scale <= 2 after rounding).
    final hundredths = abs.shift(2).toBigInt().toInt();
    final intPart = hundredths ~/ 100;
    final frac = (hundredths % 100).toString().padLeft(2, '0');
    return _MoneyCore(negative, intPart.toString(), frac);
  }

  static String _groupThousands(String digits) {
    final b = StringBuffer();
    final len = digits.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) b.write(',');
      b.write(digits[i]);
    }
    return b.toString();
  }
}

class _MoneyCore {
  final bool negative;
  final String intDigits;
  final String frac;
  const _MoneyCore(this.negative, this.intDigits, this.frac);
}

/// Locale-aware money formatter produced by [MoneyFormat.forLocale].
class MoneyLocale {
  final Locale locale;
  MoneyLocale._(this.locale);

  String amount(Decimal value) {
    final c = MoneyFormat._splitExact(value);
    final nf = NumberFormat.decimalPattern(locale.toLanguageTag());
    final grouped = nf.format(int.parse(c.intDigits));
    final decSep = nf.symbols.DECIMAL_SEP;
    final body = '$grouped$decSep${c.frac}';
    return c.negative ? '-\$$body' : '\$$body';
  }

  String amountBps(int bps) => amount(DecimalUtils.fromBps(bps));
}
