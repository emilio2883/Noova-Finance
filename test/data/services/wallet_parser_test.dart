import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/services/notification_capture_service.dart';

void main() {
  group('Wallet notification parser', () {
    test('ES example: Pago de \$12.34 en Starbucks · ••1234', () {
      final p = NotificationCaptureService.parseWalletNotification(
          'Pago con Google Wallet',
          'Pago de \$12.34 en Starbucks · Tarjeta ••1234');
      expect(p.amountBps, 123400);
      expect(p.merchant, 'Starbucks');
      expect(p.last4, '1234');
      expect(p.confidence, greaterThanOrEqualTo(0.9));
    });

    test('EN example: You paid \$42.00 at Exxon with Visa ••4321', () {
      final p = NotificationCaptureService.parseWalletNotification(
          'You paid \$42.00',
          'You paid \$42.00 at Exxon with Visa ••4321');
      expect(p.amountBps, 420000);
      expect(p.merchant, 'Exxon');
      expect(p.last4, '4321');
    });

    test('PAB with thousands and comma decimal -> 1050.25', () {
      final p = NotificationCaptureService.parseWalletNotification(
          'Pago aprobado',
          'PAB 1.050,25 en Supermercado Rey · ••9876');
      expect(p.amountBps, 10502500);
      expect(p.merchant, 'Supermercado Rey');
      expect(p.last4, '9876');
    });

    test('Ambiguous without amount -> low confidence, review', () {
      final p = NotificationCaptureService.parseWalletNotification(
          'Pago aprobado', 'Compra realizada en Comercio');
      expect(p.amountBps, isNull);
      expect(p.confidence, lessThan(0.4));
    });
  });

  test('dedupe hash is stable and minute-bucketed', () {
    final t = DateTime(2026, 1, 2, 10, 5, 10);
    final h1 = NotificationCaptureService.walletDedupeHash(
        packageName: 'com.google.android.apps.walletnfcrel',
        merchant: 'Starbucks',
        amountBps: 123400,
        cardLast4: '1234',
        capturedAt: t);
    final h2 = NotificationCaptureService.walletDedupeHash(
        packageName: 'com.google.android.apps.walletnfcrel',
        merchant: 'Starbucks',
        amountBps: 123400,
        cardLast4: '1234',
        capturedAt: DateTime(2026, 1, 2, 10, 5, 59));
    final h3 = NotificationCaptureService.walletDedupeHash(
        packageName: 'com.google.android.apps.walletnfcrel',
        merchant: 'Starbucks',
        amountBps: 123400,
        cardLast4: '1234',
        capturedAt: DateTime(2026, 1, 2, 10, 6, 1));
    expect(h1, h2);
    expect(h1, isNot(h3));
  });
}
