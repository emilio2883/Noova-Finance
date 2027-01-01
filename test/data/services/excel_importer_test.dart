import 'package:decimal/decimal.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'dart:io';

import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/budget.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/data/services/excel_importer.dart';

void main() {
  late Isar isar;
  late TransactionRepository txnRepo;
  late CategoryRepository catRepo;
  late ExcelImporter importer;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    final dir = Directory.systemTemp;
    isar = await Isar.open(
      [
        TransactionSchema,
        CategorySchema,
        RecurringRuleSchema,
        BudgetSchema,
        AppSettingsSchema,
      ],
      directory: dir.path,
      name: 'test_importer_\${DateTime.now().millisecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() async {
      await isar.transactions.clear();
      await isar.categorys.clear();
    });
    txnRepo = TransactionRepository(isar);
    catRepo = CategoryRepository(isar);
    await catRepo.seedDefaults();
    importer = ExcelImporter(txnRepo, catRepo);
  });

  /// Builds a small workbook mimicking the real structure.
  Future<List<int>> buildWorkbook() async {
    final wb = xls.Workbook();
    final sheet = wb.worksheets[0];
    sheet.name = 'Y26';

    // Row 1: months
    sheet.getRangeByName('B1').setText('Enero');
    // Row 2: quincena headers
    sheet.getRangeByName('B2').setText('1-15');
    sheet.getRangeByName('C2').setText('15-30');

    // Row 3: Saldo Inicial
    sheet.getRangeByName('A3').setText('Saldo Inicial');
    sheet.getRangeByName('B3').setNumber(1000.0);

    // Row 4: Salario (income)
    sheet.getRangeByName('A4').setText('Salario');
    sheet.getRangeByName('B4').setNumber(2800.0);

    // Row 5: Restaurante (expense, negative in Excel)
    sheet.getRangeByName('A5').setText('Restaurante');
    sheet.getRangeByName('B5').setNumber(-150.50);

    // Row 6: group row (must be skipped)
    sheet.getRangeByName('A6').setText('Alimentos');
    sheet.getRangeByName('B6').setNumber(-150.50);

    final bytes = await wb.save();
    wb.dispose();
    return bytes;
  }

  test('imports income and expense rows with correct types', () async {
    final result = await importer.importBytes(await buildWorkbook());
    expect(result.success, isTrue);
    expect(result.imported, 2); // Salario + Restaurante (Alimentos skipped)

    final all = await txnRepo.getAll();
    expect(all.length, 3); // Salario + Restaurante + Saldo Inicial

    final salarioCat = await catRepo.getByImportKey('Salario');
    final salario = all.firstWhere(
      (t) => t.categoryId == salarioCat!.id,
      orElse: () => throw StateError('missing Salario'),
    );
    expect(salario.type, TransactionType.income);
    expect(salario.amount, Decimal.parse('2800.0'));
    expect(salario.date, DateTime(2026, 1, 1)); // quincena 1 -> day 1

    final restauranteCat = await catRepo.getByImportKey('Restaurante');
    final restaurante = all.firstWhere(
      (t) => t.categoryId == restauranteCat!.id,
      orElse: () => throw StateError('missing Restaurante'),
    );
    expect(restaurante.type, TransactionType.expense);
    expect(restaurante.amount, Decimal.parse('150.50'));
  });

  test('group rows are skipped (no double counting)', () async {
    final result = await importer.importBytes(await buildWorkbook());
    expect(result.imported, 2);
    // No transaction with the Alimentos category directly from the group row
    final alimentosCat = await catRepo.getByImportKey('Alimentos');
    expect(alimentosCat, isNull); // Alimentos is not a leaf category
  });

  test('import is idempotent: re-import creates no duplicates', () async {
    final bytes = await buildWorkbook();
    final first = await importer.importBytes(bytes);
    expect(first.imported, 2);

    final second = await importer.importBytes(bytes);
    expect(second.imported, 0);
    expect(second.skippedDuplicates, 2);

    final all = await txnRepo.getAll();
    expect(all.length, 3); // no duplicates; opening balance not re-added
  });

  test('captures opening balance from Saldo Inicial', () async {
    final result = await importer.importBytes(await buildWorkbook());
    expect(result.openingBalance, Decimal.parse('1000.0'));
  });

  test('preview no escribe y importPlan carga el plan transformado', () async {
    final bytes = await buildWorkbook();
    final preview = await importer.preview(bytes, sourceName: 'test.xlsx');

    // Staging: nothing written to the DB yet.
    expect((await txnRepo.getAll()).length, 0);
    expect(preview.movements.length, 2); // Salario + Restaurante
    expect(preview.openingBalance, Decimal.parse('1000.0'));

    // Transform: user changes Restaurante from expense to income.
    final restaurante = preview.categories.firstWhere(
      (c) => c.name == 'Restaurante',
    );
    restaurante.type = TransactionType.income;

    final result = await importer.importPlan(preview);
    expect(result.success, isTrue);
    expect(result.imported, 2);

    final all = await txnRepo.getAll();
    expect(all.length, 3); // + Saldo Inicial
    final cat = await catRepo.getByImportKey('Restaurante');
    final t = all.firstWhere((x) => x.categoryId == cat!.id);
    expect(t.type, TransactionType.income);
  });

  test('rechaza archivos sin hojas Ynn', () async {
    final wb = xls.Workbook();
    wb.worksheets[0].getRangeByName('A1').setText('sin formato');
    final bytes = await wb.save();
    wb.dispose();
    final result = await importer.importBytes(bytes);
    expect(result.success, isFalse);
    expect(result.error, contains('Ynn'));
  });

  test(
    'subcategoría cambiada a tipo opuesto al grupo se desvincula al importar',
    () async {
      final wb = xls.Workbook();
      final sheet = wb.worksheets[0];
      sheet.name = 'Y26';
      sheet.getRangeByName('B1').setText('Enero');
      sheet.getRangeByName('B2').setText('1-15');
      sheet.getRangeByName('C2').setText('15-30');
      sheet.getRangeByName('A3').setText('Casa');
      sheet.getRangeByName('B3').setNumber(-50.0);
      sheet.getRangeByName('A4').setText('Mascotas');
      sheet.getRangeByName('B4').setNumber(-25.0);

      final preview = await importer.preview(
        await wb.save(),
        sourceName: 'tipos.xlsx',
      );
      wb.dispose();
      final mascotas = preview.categories.firstWhere(
        (c) => c.name == 'Mascotas',
      );
      // User changes it to income while still visually under the expense group.
      mascotas.type = TransactionType.income;

      final result = await importer.importPlan(preview);
      expect(result.success, isTrue);

      final cat = await catRepo.getByImportKey('Mascotas');
      expect(cat, isNotNull);
      expect(cat!.type, TransactionType.income);
      expect(cat.parentId, isNull); // cannot hang under an expense group
    },
  );
}
