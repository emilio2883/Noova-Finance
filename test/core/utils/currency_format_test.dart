import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/core/utils/currency.dart';
import 'package:noova_finance/core/utils/money_format.dart';

void main() {
  tearDown(MoneyFormat.reset);

  test('USD default keeps historical output', () {
    MoneyFormat.reset();
    expect(MoneyFormat.format(Decimal.parse('1234.56')), r'$1,234.56');
    expect(MoneyFormat.format(Decimal.parse('-99.9')), r'-$99.90');
  });

  test('PAB uses B/. symbol', () {
    MoneyFormat.configure(currencyFor('PAB'));
    expect(MoneyFormat.format(Decimal.parse('10.5')), 'B/.10.50');
  });

  test('CLP has 0 decimals and rounds', () {
    MoneyFormat.configure(currencyFor('CLP'));
    expect(MoneyFormat.format(Decimal.parse('1234.2')), r'$1,234');
    final parts = MoneyFormat.richParts(Decimal.parse('1234.2'));
    expect(parts.cents, '');
    expect(parts.whole, '1,234');
  });

  test('COP groups thousands with 0 decimals', () {
    MoneyFormat.configure(currencyFor('COP'));
    expect(MoneyFormat.format(Decimal.parse('1234567.4')), r'$1,234,567');
  });

  test('unknown code falls back to USD', () {
    expect(currencyFor('ZZZ').code, 'USD');
  });
}
