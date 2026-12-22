import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/utils/money_format.dart';

void main() {
  test('richParts: entero agrupado + centavos exactos', () {
    final p = MoneyFormat.richParts(Decimal.parse('1234.56'));
    expect(p.whole, '1,234');
    expect(p.cents, '56');
    expect(p.negative, isFalse);
  });

  test('richParts: negativo y centavos < 10 con cero', () {
    final p = MoneyFormat.richParts(Decimal.parse('-5.05'));
    expect(p.negative, isTrue);
    expect(p.whole, '5');
    expect(p.cents, '05');
  });

  test('richParts: redondea a 2 decimales', () {
    final p = MoneyFormat.richParts(Decimal.parse('10.005'));
    expect(p.whole, '10');
    expect(p.cents, '01');
  });
}
