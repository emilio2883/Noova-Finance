import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/services/capture_sources.dart';
import 'package:noova_finance/data/services/notification_capture_service.dart';

void main() {
  group('Wallet notification parser', () {
    test('ES example: Pago de \$12.34 en Starbucks · ••1234', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'Pago con Google Wallet',
        'Pago de \$12.34 en Starbucks · Tarjeta ••1234',
      );
      expect(p.amountBps, 123400);
      expect(p.merchant, 'Starbucks');
      expect(p.last4, '1234');
      expect(p.confidence, greaterThanOrEqualTo(0.9));
    });

    test('EN example: You paid \$42.00 at Exxon with Visa ••4321', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'You paid \$42.00',
        'You paid \$42.00 at Exxon with Visa ••4321',
      );
      expect(p.amountBps, 420000);
      expect(p.merchant, 'Exxon');
      expect(p.last4, '4321');
    });

    test('PAB with thousands and comma decimal -> 1050.25', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'Pago aprobado',
        'PAB 1.050,25 en Supermercado Rey · ••9876',
      );
      expect(p.amountBps, 10502500);
      expect(p.merchant, 'Supermercado Rey');
      expect(p.last4, '9876');
    });

    test('Ambiguous without amount -> low confidence, review', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'Pago aprobado',
        'Compra realizada en Comercio',
      );
      expect(p.amountBps, isNull);
      expect(p.confidence, lessThan(0.4));
    });

    test('merchant "to" (EN): You paid \$9.99 to Netflix', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'Google Wallet',
        'You paid \$9.99 to Netflix',
      );
      expect(p.amountBps, 99900);
      expect(p.merchant, 'Netflix');
    });

    test('merchant "para" (ES): Pago de \$7.50 para Uber Eats', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'Pago con Google Wallet',
        'Pago de \$7.50 para Uber Eats',
      );
      expect(p.amountBps, 75000);
      expect(p.merchant, 'Uber Eats');
    });

    test('merchant title-only: title is the store name', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'Supermercado Rey',
        'Pago de \$30.00 · ••5555',
      );
      expect(p.amountBps, 300000);
      expect(p.merchant, 'Supermercado Rey');
    });

    test('merchant strips card tail with "with Visa"', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'You paid \$12.00',
        'You paid \$12.00 at Shell with Visa ••4321',
      );
      expect(p.merchant, 'Shell');
    });
  });

  test('dedupe hash is stable and minute-bucketed', () {
    final t = DateTime(2026, 1, 2, 10, 5, 10);
    final h1 = NotificationCaptureService.walletDedupeHash(
      packageName: 'com.google.android.apps.walletnfcrel',
      merchant: 'Starbucks',
      amountBps: 123400,
      cardLast4: '1234',
      capturedAt: t,
    );
    final h2 = NotificationCaptureService.walletDedupeHash(
      packageName: 'com.google.android.apps.walletnfcrel',
      merchant: 'Starbucks',
      amountBps: 123400,
      cardLast4: '1234',
      capturedAt: DateTime(2026, 1, 2, 10, 5, 59),
    );
    final h3 = NotificationCaptureService.walletDedupeHash(
      packageName: 'com.google.android.apps.walletnfcrel',
      merchant: 'Starbucks',
      amountBps: 123400,
      cardLast4: '1234',
      capturedAt: DateTime(2026, 1, 2, 10, 6, 1),
    );
    expect(h1, h2);
    expect(h1, isNot(h3));
  });

  group('tipo ingreso/gasto', () {
    TransactionType t(String s) => NotificationCaptureService.parseType('', s);
    test('ingresos', () {
      expect(t('Recibiste \$50.00 de Juan'), TransactionType.income);
      expect(t('Abono de \$100.00'), TransactionType.income);
      expect(t('Te transfirió \$20'), TransactionType.income);
      expect(t('Depósito recibido'), TransactionType.income);
      expect(t('Pix recebido de Maria'), TransactionType.income);
    });
    test('gastos', () {
      expect(t('Pagaste \$5.00 en Starbucks'), TransactionType.expense);
      expect(t('Compra en Exxon'), TransactionType.expense);
      expect(t('Pago con tarjeta'), TransactionType.expense);
    });
    test('default gasto', () {
      expect(t('Hola mundo'), TransactionType.expense);
    });
  });

  group('monedas LATAM + fuentes', () {
    test('B/. (balboa PAB)', () {
      final p = NotificationCaptureService.parseWalletNotification(
        'Pago Yappy',
        'B/.12.50 a Juan',
      );
      expect(p.amountBps, 125000);
      expect(p.currency, 'PAB');
    });
    test('label de fuente conocido / fallback', () {
      expect(sourceLabelFor('com.yappy'), 'Yappy');
      expect(sourceLabelFor('com.example.bankapp'), 'example.bankapp');
    });
  });
}
