import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;

import '../models/loan.dart';
import 'loan_calculator.dart';

/// Exports a loan's amortization plan to .xlsx with `syncfusion_flutter_xlsio`
/// (feature 013, plan D10). Money is computed exactly in [Decimal] (per row,
/// via [LoanPlan]); it is only serialized to a numeric cell at the end. Header
/// labels are injected by the caller (localized), so this data-layer file holds
/// no hardcoded UI strings.
class LoanExcelExporter {
  const LoanExcelExporter();

  /// Column headers, in order: #, Fecha, Días, Tasa, Interés, Seg+Com, FECI,
  /// Capital, Total Pagado, Saldo, Abono a capital.
  static const int columnCount = 11;

  /// Builds the workbook bytes for one loan [plan] with the given localized
  /// [headers] (must have [columnCount] entries).
  List<int> buildWorkbookBytes(
    Loan loan,
    LoanPlan plan, {
    required List<String> headers,
    String title = '',
  }) {
    final workbook = xls.Workbook();
    final sheet = workbook.worksheets[0];

    var row = 1;
    // ---- Metadata header ----
    sheet.getRangeByIndex(row, 1).setText(title.isEmpty ? loan.nombre : title);
    row++;
    if (loan.banco != null && loan.banco!.isNotEmpty) {
      sheet.getRangeByIndex(row, 1).setText(loan.banco!);
      row++;
    }
    // ---- Column headers ----
    for (var c = 0; c < columnCount; c++) {
      final cell = sheet.getRangeByIndex(row, c + 1);
      cell.setText(headers[c]);
      cell.cellStyle.bold = true;
    }
    row++;

    // ---- Rows ----
    for (var i = 0; i < plan.rows.length; i++) {
      final r = plan.rows[i];
      sheet.getRangeByIndex(row, 1).setNumber((i + 1).toDouble());
      sheet.getRangeByIndex(row, 2).setText(_date(r.fecha));
      sheet.getRangeByIndex(row, 3).setNumber(r.dias.toDouble());
      sheet.getRangeByIndex(row, 4).setNumber(_num(r.tasa * _hundred));
      sheet.getRangeByIndex(row, 5).setNumber(_num(r.interes));
      sheet.getRangeByIndex(row, 6).setNumber(_num(r.seguro + r.comision));
      sheet.getRangeByIndex(row, 7).setNumber(_num(r.feci));
      sheet.getRangeByIndex(row, 8).setNumber(_num(r.capital));
      sheet.getRangeByIndex(row, 9).setNumber(_num(r.totalPagado));
      sheet.getRangeByIndex(row, 10).setNumber(_num(r.saldo));
      sheet.getRangeByIndex(row, 11).setNumber(_num(r.abonoCapital));
      row++;
    }

    // ---- Totals ----
    sheet.getRangeByIndex(row, 1).setText('Σ');
    sheet.getRangeByIndex(row, 5).setNumber(_num(plan.interesTotal));
    sheet
        .getRangeByIndex(row, 6)
        .setNumber(_num(plan.seguroTotal + plan.comisionTotal));
    sheet.getRangeByIndex(row, 7).setNumber(_num(plan.feciTotal));
    sheet.getRangeByIndex(row, 8).setNumber(_num(plan.capitalTotal));
    sheet.getRangeByIndex(row, 9).setNumber(_num(plan.totalPagadoAcum));
    sheet.getRangeByIndex(row, 11).setNumber(_num(plan.abonoCapitalTotal));

    final bytes = workbook.saveAsStream();
    workbook.dispose();
    return bytes;
  }

  /// Builds the workbook and shares it as a file (via `share_plus`).
  Future<File> exportAndShare(
    Loan loan,
    LoanPlan plan, {
    required List<String> headers,
    String title = '',
  }) async {
    final bytes = buildWorkbookBytes(
      loan,
      plan,
      headers: headers,
      title: title,
    );
    final dir = await getApplicationDocumentsDirectory();
    final safeName = loan.nombre.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    final stamp = DateTime.now();
    final name =
        'prestamo_${safeName}_${stamp.year}${stamp.month.toString().padLeft(2, '0')}${stamp.day.toString().padLeft(2, '0')}.xlsx';
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: loan.nombre),
    );
    return file;
  }

  static final Decimal _hundred = Decimal.fromInt(100);

  static double _num(Decimal v) => double.parse(v.toStringAsFixed(2));

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
