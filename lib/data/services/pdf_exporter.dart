import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/transaction.dart';
import '../repositories/category_repo.dart';
import '../repositories/transaction_repo.dart';
import 'saldo_calculator.dart';

/// High-level PDF report: summary, period-vs-previous comparatives, top
/// categories and educational suggestions, plus a movements table.
class PdfExporter {
  final TransactionRepository _txnRepo;
  final CategoryRepository _catRepo;
  PdfExporter(this._txnRepo, this._catRepo);

  static String _m(double v) {
    final s = v.abs().toStringAsFixed(2);
    return '${v < 0 ? '-' : ''}USD $s';
  }

  static String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  static double _pct(double cur, double prev) {
    if (prev == 0) return cur == 0 ? 0 : 100;
    return (cur - prev) / prev * 100;
  }

  Future<Uint8List> buildReport({
    required DateTime start,
    required DateTime end,
    String title = 'Reporte Noova Finance',
  }) async {
    final txns = await _txnRepo.getByDateRange(start, end);
    final cats = await _catRepo.getAll();
    final byId = {for (final c in cats) c.id: c};

    final ing = SaldoCalculator.ingresos(txns, start, end).toDouble();
    final gas = SaldoCalculator.gastos(txns, start, end).toDouble();
    final util = ing - gas;

    // Previous month for comparatives.
    final prevEndDay = start.subtract(const Duration(days: 1));
    final prevStart = DateTime(prevEndDay.year, prevEndDay.month, 1);
    final prevEnd = DateTime(prevEndDay.year, prevEndDay.month, prevEndDay.day, 23, 59);
    final ingPrev = SaldoCalculator.ingresos(txns, prevStart, prevEnd).toDouble();
    final gasPrev = SaldoCalculator.gastos(txns, prevStart, prevEnd).toDouble();
    final utilPrev = ingPrev - gasPrev;

    // Top expense categories (principal rollup).
    final byLeaf = SaldoCalculator.gastosPorCategoria(txns, start, end);
    final tops = <MapEntry<String, double>>[];
    for (final p in cats.where((c) =>
        c.isGroup && c.parentId == null && c.type == TransactionType.expense)) {
      var total = (byLeaf[p.id]?.toDouble()) ?? 0;
      for (final ch in cats.where((c) => c.parentId == p.id)) {
        total += byLeaf[ch.id]?.toDouble() ?? 0;
      }
      if (total > 0) tops.add(MapEntry(p.name, total));
    }
    tops.sort((a, b) => b.value.compareTo(a.value));
    final topN = tops.take(3).toList();

    final suggestions = <String>[];
    if (util < 0) {
      suggestions.add('Tus gastos superan tus ingresos este periodo. '
          'Revisa las categorías con mayor gasto y define presupuestos.');
    } else if (util > 0) {
      suggestions.add('Vas en positivo: podrías destinar parte de la utilidad '
          'a una meta de ahorro para fortalecer tu fondo.');
    }
    if (topN.isNotEmpty && gas > 0) {
      final t = topN.first;
      suggestions.add('"${t.key}" concentra el '
          '${(t.value / gas * 100).toStringAsFixed(0)}% de tus gastos. '
          'Es la categoría con mayor oportunidad de optimización.');
    }
    if (gasPrev > 0) {
      final d = _pct(gas, gasPrev);
      if (d > 10) {
        suggestions.add('Tu gasto subió ${d.toStringAsFixed(0)}% frente al mes '
            'anterior. Identifica qué cambió para controlarlo.');
      } else if (d < -10) {
        suggestions.add('¡Bien! Tu gasto bajó ${d.abs().toStringAsFixed(0)}% '
            'frente al mes anterior.');
      }
    }

    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (ctx) => [
        pw.Header(level: 0, text: title),
        pw.Text('Periodo: ${_date(start)} - ${_date(end)}'),
        pw.SizedBox(height: 10),
        pw.Text('Resumen', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
        pw.SizedBox(height: 4),
        _kv('Ingresos', _m(ing)),
        _kv('Gastos', _m(gas)),
        _kv('Utilidad', _m(util)),
        pw.SizedBox(height: 12),
        pw.Text('Comparativo vs mes anterior',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
        pw.SizedBox(height: 4),
        _kv('Gastos', '${_m(gas)}  (${_pct(gas, gasPrev).toStringAsFixed(0)}%)'),
        _kv('Ingresos', '${_m(ing)}  (${_pct(ing, ingPrev).toStringAsFixed(0)}%)'),
        _kv('Utilidad', '${_m(util)}  (${_pct(util, utilPrev).toStringAsFixed(0)}%)'),
        if (topN.isNotEmpty) ...[
          pw.SizedBox(height: 12),
          pw.Text('Análisis: top categorías de gasto',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          pw.SizedBox(height: 4),
          for (var i = 0; i < topN.length; i++)
            _kv('${i + 1}. ${topN[i].key}',
                '${_m(topN[i].value)}  (${(topN[i].value / (gas == 0 ? 1 : gas) * 100).toStringAsFixed(0)}%)'),
        ],
        if (tops.isNotEmpty) ...[
          pw.SizedBox(height: 12),
          pw.Text('Distribución de gastos por categoría',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          pw.SizedBox(height: 4),
          pw.TableHelper.fromTextArray(
            headers: ['Categoría', 'Monto', '%'],
            data: [
              for (final t in tops)
                [
                  t.key,
                  _m(t.value),
                  '${(t.value / (gas == 0 ? 1 : gas) * 100).toStringAsFixed(0)}%',
                ],
            ],
          ),
        ],
        if (suggestions.isNotEmpty) ...[
          pw.SizedBox(height: 12),
          pw.Text('Sugerencias para mejorar tus finanzas',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          pw.SizedBox(height: 4),
          for (final s in suggestions) pw.Bullet(text: s),
        ],
        pw.SizedBox(height: 16),
        pw.Text('Movimientos (${txns.length})',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headers: ['Fecha', 'Tipo', 'Categoria', 'Monto'],
          data: [
            for (final t in txns)
              [
                _date(t.date),
                t.type == TransactionType.income ? 'Ingreso' : 'Gasto',
                byId[t.categoryId]?.name ?? '',
                _m(t.amount.toDouble() * (t.type == TransactionType.income ? 1 : -1)),
              ],
          ],
        ),
      ],
    ));
    return doc.save();
  }

  pw.Widget _kv(String k, String v) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [pw.Text(k), pw.Text(v)],
        ),
      );

  Future<File> exportAndShare({
    required DateTime start,
    required DateTime end,
  }) async {
    final bytes = await buildReport(start: start, end: end);
    final dir = await getApplicationDocumentsDirectory();
    final now = DateTime.now();
    final name =
        'noova_reporte_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.pdf';
    final f = File('${dir.path}/$name');
    await f.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(f.path)], text: 'Reporte Noova Finance');
    return f;
  }
}
