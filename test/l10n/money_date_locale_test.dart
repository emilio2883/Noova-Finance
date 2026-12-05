import 'dart:ui' show Locale;

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/utils/app_date_format.dart';
import 'package:noova_finance/core/utils/decimal_utils.dart';
import 'package:noova_finance/core/utils/money_format.dart';

/// FR-006 / SC-005 (Art. V) — dinero exacto (double-free) y locale-aware; fechas
/// de UI por locale. Nunca usa double para formatear dinero.
void main() {
  group('MoneyFormat — formato base double-free preservado', () {
    test('valores con signo y agrupación', () {
      expect(MoneyFormat.format(Decimal.parse('1234.56')), r'$1,234.56');
      expect(MoneyFormat.format(Decimal.parse('-1234.56')), r'-$1,234.56');
      expect(MoneyFormat.format(Decimal.zero), r'$0.00');
      expect(MoneyFormat.format(Decimal.parse('1000000')), r'$1,000,000.00');
      expect(MoneyFormat.format(Decimal.parse('0.10')), r'$0.10');
    });
  });

  group('MoneyFormat.forLocale — separadores por locale, valor exacto', () {
    test('mismo monto cambia solo separadores/símbolo', () {
      final v = Decimal.parse('1234.56');
      expect(MoneyFormat.forLocale(const Locale('en')).amount(v), r'$1,234.56');
      expect(MoneyFormat.forLocale(const Locale('es')).amount(v), r'$1.234,56');
    });

    test('amountBps es exacto (double-free) en tabla de montos', () {
      // amountBps -> formateado -> normalizado -> Decimal == original.
      final table = <int>[
        0,
        1, // 0.0001 -> 0.00
        5, // 0.0005 -> 0.00
        50, // 0.0050 -> 0.01 (half-up a 2 dec)
        100, // 0.0100
        12345, // 1.2345 -> 1.23
        123456, // 12.3456 -> 12.35
        -123456,
        100000000, // 10,000.00
        999999999, // 99,999.99 (aprox) exacto
      ];
      final money = MoneyFormat.forLocale(const Locale('en'));
      for (final bps in table) {
        final expected = DecimalUtils.fromBps(bps).round(scale: 2);
        final formatted = money.amountBps(bps);
        // normalizar salida "$1,234.56" -> "1234.56"
        final norm = formatted
            .replaceAll(r'$', '')
            .replaceAll(',', '')
            .replaceAll('-', '');
        final parsed = Decimal.parse(norm);
        final absExpected = expected < Decimal.zero ? -expected : expected;
        expect(parsed, absExpected, reason: 'bps=$bps formatted=$formatted');
      }
    });
  });

  group('AppDateFormat — orden por locale, mismo instante', () {
    test('es vs en cambian solo el orden', () {
      final d = DateTime(2026, 12, 4);
      expect(AppDateFormat.of(const Locale('es')).short(d), '4/12/2026');
      expect(AppDateFormat.of(const Locale('en')).short(d), '12/4/2026');
    });
  });
}
