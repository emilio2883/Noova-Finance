import 'dart:ui' show Locale;

import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

import 'currency.dart';
import 'decimal_utils.dart';

/// Money formatting (Option A: one currency per user).
///
/// Constitution Article V: money is exact — never `double`/float. This
/// formatter derives grouping/decimal output from the exact value of a
/// [Decimal] (or an `int amountBps`), formatting the integer part as an `int`
/// and appending the exact fraction. It never calls `.format(double)` on a
/// monetary amount.
///
/// The display currency ([symbol] + [decimals]) is configured once from the
/// user's setting via [configure]; defaults keep the historical `$1,234.56`
/// (en-US separators) output. Some LATAM currencies use 0 decimals (CLP/COP).
class MoneyFormat {
  /// Current display symbol (e.g. `$`, `B/.`, `S/`, `R$`).
  static String symbol = r'$';

  /// Current number of display decimals (2 for most, 0 for CLP/COP/PYG…).
  static int decimals = 2;

  /// Configure display currency from a [CurrencyInfo].
  static void configure(CurrencyInfo info) {
    symbol = info.symbol;
    decimals = info.decimals;
  }

  /// Reset to the historical USD display (used by tests / defaults).
  static void reset() {
    symbol = r'$';
    decimals = 2;
  }

  /// Format a [Decimal] as `$1,234.56` (en-US separators), double-free.
  static String format(Decimal value) {
    final core = _splitExact(value);
    final body = decimals > 0
        ? '${_groupThousands(core.intDigits)}.${core.frac}'
        : _groupThousands(core.intDigits);
    return core.negative ? '-$symbol$body' : '$symbol$body';
  }

  /// Split into grouped-integer text, exact fraction and sign, for rich display
  /// where the fraction renders smaller (spec 040). Double-free.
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

  /// Locale-aware, double-free money formatter (separators by locale, symbol +
  /// decimals by the configured currency).
  static MoneyLocale forLocale(Locale locale) => MoneyLocale._(locale);

  /// Format for compact display, e.g. "$1.2k" for charts (non-monetary display
  /// approximation for chart axis labels only — never used for exact ledgers).
  static String compact(Decimal value) {
    final negative = value < Decimal.zero;
    final abs = negative ? -value : value;
    final d = abs.toDouble();
    final sign = negative ? '-' : '';
    if (d >= 1000000) {
      return '$sign$symbol${(d / 1000000).toStringAsFixed(1)}M';
    }
    if (d >= 1000) {
      return '$sign$symbol${(d / 1000).toStringAsFixed(1)}k';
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
    final scale = decimals;
    final rounded = value.round(scale: scale);
    final negative = rounded < Decimal.zero;
    final abs = negative ? -rounded : rounded;
    final factor = _pow10(scale);
    // Integer of abs * 10^scale (exact, since abs has scale <= `scale`).
    final scaled = abs.shift(scale).toBigInt().toInt();
    final intPart = scaled ~/ factor;
    final frac = scale == 0
        ? ''
        : (scaled % factor).toString().padLeft(scale, '0');
    return _MoneyCore(negative, intPart.toString(), frac);
  }

  static int _pow10(int n) {
    var r = 1;
    for (var i = 0; i < n; i++) {
      r *= 10;
    }
    return r;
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
    final body = MoneyFormat.decimals > 0
        ? '$grouped$decSep${c.frac}'
        : grouped;
    final sym = MoneyFormat.symbol;
    return c.negative ? '-$sym$body' : '$sym$body';
  }

  String amountBps(int bps) => amount(DecimalUtils.fromBps(bps));
}
