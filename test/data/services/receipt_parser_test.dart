import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/services/receipt_parser.dart';

void main() {
  test('detecta total, fecha y comercio', () {
    final r = ReceiptParser.parse(
        'SUPERMERCADO REY\nFecha 10/12/2026\nSubtotal USD 40.00\nITBMS 2.00\nTOTAL USD 45.67');
    expect(r.amountBps, 456700);
    expect(r.date, DateTime(2026, 12, 10));
    expect(r.merchant, 'SUPERMERCADO REY');
  });

  test('prefiere linea TOTAL y tolera formato PAB', () {
    final r = ReceiptParser.parse(
        'FARMACIA DEL PUEBLO\nPAB 12,34\nTOTAL PAB 12,34\n2026-12-10');
    expect(r.amountBps, 123400);
    expect(r.date, DateTime(2026, 12, 10));
    expect(r.merchant, 'FARMACIA DEL PUEBLO');
  });

  test('usa el mayor monto si no hay TOTAL', () {
    final r = ReceiptParser.parse('CAFE\nItem 3.00\nItem 4.50');
    expect(r.amountBps, 45000);
  });
}
