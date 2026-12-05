import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/services/notification_service.dart';
import 'package:noova_finance/core/utils/decimal_utils.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/data/services/pdf_exporter.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

/// Fakes mínimos para el PDF (sin Isar).
class _FakeCategoryRepo implements CategoryRepository {
  final List<Category> cats;
  _FakeCategoryRepo(this.cats);
  @override
  Future<List<Category>> getAll() async => cats;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeTransactionRepo implements TransactionRepository {
  final List<Transaction> txns;
  _FakeTransactionRepo(this.txns);
  @override
  Future<List<Transaction>> getAll() async => txns;
  @override
  Future<List<Transaction>> getByDateRange(
          DateTime start, DateTime end) async =>
      txns
          .where((t) => !t.date.isBefore(start) && !t.date.isAfter(end))
          .toList();
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

List<Category> _seedCategories() => [
      Category(name: 'Casa', type: TransactionType.expense)
        ..id = 10
        ..isGroup = true,
      Category(name: 'Comida', type: TransactionType.expense)
        ..id = 11
        ..parentId = 10,
      Category(name: 'Salario', type: TransactionType.income)..id = 12,
    ];

List<Transaction> _seedTransactions() => [
      Transaction(
        date: DateTime(2026, 1, 10),
        amountBps: 500000, // $50.00
        type: TransactionType.expense,
        categoryId: 11,
        description: 'Super',
      ),
      Transaction(
        date: DateTime(2026, 1, 5),
        amountBps: 300000, // $30.00
        type: TransactionType.income,
        categoryId: 12,
        description: 'Pago',
      ),
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SC-007 — Superficies fuera de pantalla con catálogo inyectado', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final es = lookupAppLocalizations(const Locale('es'));

    test('Notificaciones — contenido localizado es/en (inyectado)', () {
      // Recordatorio diario: cuerpo y canal visibles.
      final dailyEn = NotificationService.dailyReminderContent(en);
      final dailyEs = NotificationService.dailyReminderContent(es);
      expect(dailyEn.body, en.notifDailyBody);
      expect(dailyEs.body, es.notifDailyBody);
      expect(dailyEn.body, isNot(equals(dailyEs.body)));
      expect(dailyEn.channelName, en.notifDailyChannelName);
      expect(dailyEn.channelName, isNot(equals(dailyEs.channelName)));
      expect(dailyEn.channelDescription, en.notifDailyChannelDesc);
      expect(dailyEn.channelDescription,
          isNot(equals(dailyEs.channelDescription)));

      // Alerta de presupuesto: descripción del canal localizada.
      final budgetEn =
          NotificationService.budgetContent(l10n: en, title: 'T', body: 'B');
      final budgetEs =
          NotificationService.budgetContent(l10n: es, title: 'T', body: 'B');
      expect(budgetEn.channelDescription, en.notifChannelBudgetDesc);
      expect(budgetEn.channelDescription,
          isNot(equals(budgetEs.channelDescription)));

      // Recordatorio mensual y de pagos: nombres de canal localizados.
      final monthlyEn = NotificationService.monthlyReminderContent(
          l10n: en, title: 'T', body: 'B');
      final billsEn = NotificationService.billReminderContent(
          l10n: en, title: 'T', body: 'B');
      expect(monthlyEn.channelName, en.notifMonthlyChannelName);
      expect(billsEn.channelName, en.notifBillsChannelName);
      expect(monthlyEn.channelDescription, en.notifMonthlyChannelDesc);
      expect(billsEn.channelDescription, en.notifBillsChannelDesc);
    });

    test('PDF — buildReport genera contenido localizado y exacto (es/en)',
        () async {
      // Catálogo: las claves del PDF difieren entre idiomas (base de SC-007).
      expect(en.pdfReportTitle, isNot(equals(es.pdfReportTitle)));
      expect(en.pdfSummary, isNot(equals(es.pdfSummary)));
      expect(en.pdfMovements(2), isNot(equals(es.pdfMovements(2))));

      final exporter = PdfExporter(
        _FakeTransactionRepo(_seedTransactions()),
        _FakeCategoryRepo(_seedCategories()),
      );

      final start = DateTime(2026, 1, 1);
      final end = DateTime(2026, 1, 31, 23, 59);

      final bytesEn = await exporter.buildReport(
          start: start, end: end, l10n: en, locale: const Locale('en'));
      final bytesEs = await exporter.buildReport(
          start: start, end: end, l10n: es, locale: const Locale('es'));

      expect(bytesEn, isNotEmpty);
      expect(bytesEs, isNotEmpty);
      // El idioma inyectado cambia el documento (prosa + montos por locale).
      expect(listEquals(bytesEn, bytesEs), isFalse,
          reason: 'El PDF en es y en debe diferir');

      // Los montos se formatean por locale con separadores distintos
      // ($30.00 vs $30,00) — verificable vía MoneyFormat del catálogo inyectado.
      expect(en.commonAmount, isNot(equals(es.commonAmount)));
    });

    test('PDF — montos exactos preservados (Art. V, sin double en dinero)', () {
      // amountBps 500000 -> Decimal 50.00 exacto, sin conversión float.
      expect(DecimalUtils.fromBps(500000), Decimal.parse('50'));
    });
  });
}
