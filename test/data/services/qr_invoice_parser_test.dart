import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/services/qr_invoice_parser.dart';

void main() {
  test('parsea URL DGI con CUFE y monto/fecha', () {
    final cufe = 'a' * 64;
    final r = QrInvoiceParser.parse(
        'https://dgi-fep.mef.gob.pa/Consultas/FacturasPorQR?cufe=$cufe&total=45.67&fecha=2026-12-10&nombre=Super%20Rey');
    expect(r.cufe, cufe);
    expect(r.amountBps, 456700);
    expect(r.date, DateTime(2026, 12, 10));
    expect(r.merchant, 'Super Rey');
  });

  test('parsea JSON y key/value', () {
    final r = QrInvoiceParser.parse(
        '{"chFE":"ABCDEF0123456789ABCDEF0123456789","monto":"12,34","razonSocial":"Farmacia"}');
    expect(r.cufe, 'ABCDEF0123456789ABCDEF0123456789');
    expect(r.amountBps, 123400);
    expect(r.merchant, 'Farmacia');
  });

  test('sin datos no inventa monto ni CUFE', () {
    final r = QrInvoiceParser.parse('texto sin formato');
    expect(r.cufe, isNull);
    expect(r.amountBps, isNull);
  });
}
