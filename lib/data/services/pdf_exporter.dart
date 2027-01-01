import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:decimal/decimal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../models/loan.dart';
import '../repositories/holding_repo.dart';
import '../repositories/price_snapshot_repo.dart';
import '../repositories/loan_repo.dart';
import '../repositories/condition_segment_repo.dart';
import '../repositories/loan_payment_repo.dart';
import 'portfolio_calculator.dart';
import 'loan_calculator.dart';
import '../models/transaction.dart';
import '../repositories/category_repo.dart';
import '../repositories/transaction_repo.dart';
import 'saldo_calculator.dart';

/// High-level PDF report: summary, period-vs-previous comparatives, top
/// categories and educational suggestions, plus a movements table.
///
/// Localized (FR-007): receives [AppLocalizations] and [Locale] from the UI
/// caller; money is formatted double-free per locale via [MoneyFormat] (Art. V).
class PdfExporter {
  final TransactionRepository _txnRepo;
  final CategoryRepository _catRepo;
  final HoldingRepository? _holdingRepo;
  final PriceSnapshotRepository? _priceRepo;
  final LoanRepository? _loanRepo;
  final ConditionSegmentRepository? _condRepo;
  final LoanPaymentRepository? _payRepo;

  PdfExporter(
    this._txnRepo,
    this._catRepo, {
    HoldingRepository? holdingRepo,
    PriceSnapshotRepository? priceRepo,
    LoanRepository? loanRepo,
    ConditionSegmentRepository? condRepo,
    LoanPaymentRepository? payRepo,
  }) : _holdingRepo = holdingRepo,
       _priceRepo = priceRepo,
       _loanRepo = loanRepo,
       _condRepo = condRepo,
       _payRepo = payRepo;

  static String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  static double _pct(Decimal cur, Decimal prev) {
    if (prev == Decimal.zero) return cur == Decimal.zero ? 0 : 100;
    return (cur.toDouble() - prev.toDouble()) / prev.toDouble() * 100;
  }

  static int _share(Decimal part, Decimal total) {
    if (total == Decimal.zero) return 0;
    return (part.toDouble() / total.toDouble() * 100).round();
  }

  Future<Uint8List> buildReport({
    required DateTime start,
    required DateTime end,
    required AppLocalizations l10n,
    required Locale locale,
    String? title,
  }) async {
    final money = MoneyFormat.forLocale(locale);
    String m(Decimal v) => money.amount(v);

    final txns = await _txnRepo.getByDateRange(start, end);
    final cats = await _catRepo.getAll();
    final byId = {for (final c in cats) c.id: c};

    // Balance personal: efectivo + inversiones − préstamos.
    Decimal cash = Decimal.zero, invValue = Decimal.zero, debt = Decimal.zero;
    try {
      final allTxns = await _txnRepo.getAll();
      cash = SaldoCalculator.saldo(allTxns, DateTime.now());
    } catch (_) {}
    if (_holdingRepo != null && _priceRepo != null) {
      try {
        final holdings = await _holdingRepo.getAll();
        final prices = await _priceRepo.latestAll();
        invValue = DecimalUtils.fromBps(
          PortfolioCalculator.compute(holdings, prices).marketValueBps,
        );
      } catch (_) {}
    }
    if (_loanRepo != null && _condRepo != null && _payRepo != null) {
      try {
        final loans = await _loanRepo.getAll();
        for (final l in loans) {
          if (l.estado != EstadoPrestamo.activo) continue;
          final cs = await _condRepo.byLoan(l.id);
          final ps = await _payRepo.byLoan(l.id);
          debt += LoanCalculator.build(l, cs, pagos: ps).saldoHoy;
        }
      } catch (_) {}
    }
    final assets = cash + invValue;
    final netWorth = assets - debt;

    final ing = SaldoCalculator.ingresos(txns, start, end);
    final gas = SaldoCalculator.gastos(txns, start, end);
    final util = ing - gas;

    // Previous month for comparatives.
    final prevEndDay = start.subtract(const Duration(days: 1));
    final prevStart = DateTime(prevEndDay.year, prevEndDay.month, 1);
    final prevEnd = DateTime(
      prevEndDay.year,
      prevEndDay.month,
      prevEndDay.day,
      23,
      59,
    );
    final ingPrev = SaldoCalculator.ingresos(txns, prevStart, prevEnd);
    final gasPrev = SaldoCalculator.gastos(txns, prevStart, prevEnd);
    final utilPrev = ingPrev - gasPrev;

    // Top expense categories (principal rollup).
    final byLeaf = SaldoCalculator.gastosPorCategoria(txns, start, end);
    final tops = <MapEntry<String, Decimal>>[];
    for (final p in cats.where(
      (c) =>
          c.isGroup && c.parentId == null && c.type == TransactionType.expense,
    )) {
      var total = byLeaf[p.id] ?? Decimal.zero;
      for (final ch in cats.where((c) => c.parentId == p.id)) {
        total += byLeaf[ch.id] ?? Decimal.zero;
      }
      if (total > Decimal.zero) tops.add(MapEntry(p.name, total));
    }
    tops.sort((a, b) => b.value.compareTo(a.value));
    final topN = tops.take(3).toList();

    final suggestions = <String>[];
    if (util < Decimal.zero) {
      suggestions.add(l10n.pdfSuggestionOver);
    } else if (util > Decimal.zero) {
      suggestions.add(l10n.pdfSuggestionPositive);
    }
    if (topN.isNotEmpty && gas > Decimal.zero) {
      final t = topN.first;
      suggestions.add(l10n.pdfSuggestionTop(t.key, _share(t.value, gas)));
    }
    if (gasPrev > Decimal.zero) {
      final d = _pct(gas, gasPrev);
      if (d > 10) {
        suggestions.add(l10n.pdfSuggestionUp(d.round().abs()));
      } else if (d < -10) {
        suggestions.add(l10n.pdfSuggestionDown(d.abs().round()));
      }
    }

    // Gastos fijos vs variables (según categoría) e indicadores clave.
    var gastoFijo = Decimal.zero;
    var gastoVariable = Decimal.zero;
    for (final e in byLeaf.entries) {
      final cat = byId[e.key];
      if (cat == null) continue;
      if (cat.isVariable) {
        gastoVariable += e.value;
      } else {
        gastoFijo += e.value;
      }
    }
    double pctOf(Decimal part, Decimal total) =>
        total == Decimal.zero ? 0 : (part.toDouble() / total.toDouble() * 100);
    final tasaAhorro = pctOf(util, ing);
    final gastoIngreso = pctOf(gas, ing);
    final varShare = pctOf(gastoVariable, gas);
    final topShare = topN.isEmpty ? 0.0 : pctOf(topN.first.value, gas);

    final en = locale.languageCode == 'en';
    final conclusions = <String>[];
    if (tasaAhorro >= 20) {
      conclusions.add(
        en
            ? 'Healthy savings rate (${tasaAhorro.toStringAsFixed(0)}%).'
            : 'Tasa de ahorro saludable (${tasaAhorro.toStringAsFixed(0)}%).',
      );
    } else if (tasaAhorro >= 0) {
      conclusions.add(
        en
            ? 'Savings rate is low (${tasaAhorro.toStringAsFixed(0)}%); aim for 20%.'
            : 'Tasa de ahorro baja (${tasaAhorro.toStringAsFixed(0)}%); apunta a 20%.',
      );
    } else {
      conclusions.add(
        en
            ? 'You are spending more than you earn this period.'
            : 'Estás gastando más de lo que ingresas en este periodo.',
      );
    }
    if (gastoIngreso > 90) {
      conclusions.add(
        en
            ? 'Expenses consume ${gastoIngreso.toStringAsFixed(0)}% of income.'
            : 'Los gastos consumen ${gastoIngreso.toStringAsFixed(0)}% del ingreso.',
      );
    }
    if (varShare > 60) {
      conclusions.add(
        en
            ? 'Variable spending is high (${varShare.toStringAsFixed(0)}% of expenses).'
            : 'El gasto variable es alto (${varShare.toStringAsFixed(0)}% de los gastos).',
      );
    }
    if (topN.isNotEmpty && topShare > 40) {
      conclusions.add(
        en
            ? 'High concentration in "${topN.first.key}" (${topShare.toStringAsFixed(0)}%).'
            : 'Alta concentración en "${topN.first.key}" (${topShare.toStringAsFixed(0)}%).',
      );
    }

    conclusions.add(
      en
          ? (netWorth >= Decimal.zero
                ? 'Net worth is positive: ${m(netWorth)}.'
                : 'Net worth is negative: ${m(netWorth)}.')
          : (netWorth >= Decimal.zero
                ? 'Patrimonio neto positivo: ${m(netWorth)}.'
                : 'Patrimonio neto negativo: ${m(netWorth)}.'),
    );
    if (assets > Decimal.zero && debt > assets) {
      conclusions.add(
        en
            ? 'Debt exceeds assets; prioritize deleveraging.'
            : 'La deuda supera los activos; prioriza reducir deuda.',
      );
    }

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Header(level: 0, text: title ?? l10n.pdfReportTitle),
          pw.Text(l10n.pdfPeriod(_date(start), _date(end))),
          pw.SizedBox(height: 10),
          pw.Text(
            l10n.pdfSummary,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
          ),
          pw.SizedBox(height: 4),
          _kv(l10n.utilidadIngresos, m(ing)),
          _kv(l10n.utilidadGastos, m(gas)),
          _kv(l10n.utilidadUtilidad, m(util)),
          pw.SizedBox(height: 12),
          pw.Text(
            l10n.pdfComparative,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
          ),
          pw.SizedBox(height: 4),
          _kv(
            l10n.utilidadGastos,
            '${m(gas)}  (${_pct(gas, gasPrev).toStringAsFixed(0)}%)',
          ),
          _kv(
            l10n.utilidadIngresos,
            '${m(ing)}  (${_pct(ing, ingPrev).toStringAsFixed(0)}%)',
          ),
          _kv(
            l10n.utilidadUtilidad,
            '${m(util)}  (${_pct(util, utilPrev).toStringAsFixed(0)}%)',
          ),
          if (topN.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              l10n.pdfTopAnalysis,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
            ),
            pw.SizedBox(height: 4),
            for (var i = 0; i < topN.length; i++)
              _kv(
                '${i + 1}. ${topN[i].key}',
                '${m(topN[i].value)}  (${_share(topN[i].value, gas)}%)',
              ),
          ],
          if (tops.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              l10n.pdfDistribution,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
            ),
            pw.SizedBox(height: 4),
            pw.TableHelper.fromTextArray(
              headers: [l10n.commonCategory, l10n.commonAmount, '%'],
              data: [
                for (final t in tops)
                  [t.key, m(t.value), '${_share(t.value, gas)}%'],
              ],
            ),
          ],
          if (suggestions.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              l10n.pdfSuggestions,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
            ),
            pw.SizedBox(height: 4),
            for (final s in suggestions) pw.Bullet(text: s),
          ],
          pw.SizedBox(height: 14),
          pw.Text(
            en ? 'Personal balance sheet' : 'Balance personal',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
          ),
          pw.SizedBox(height: 4),
          _kv(en ? 'Cash' : 'Efectivo', m(cash)),
          _kv(en ? 'Investments' : 'Inversiones', m(invValue)),
          _kv(en ? 'Total assets' : 'Total activos', m(assets)),
          _kv(en ? 'Loans / debts' : 'Préstamos / deudas', m(debt)),
          _kv(en ? 'Net worth' : 'Patrimonio neto', m(netWorth)),
          pw.SizedBox(height: 6),
          _kv(
            en ? 'Debt / assets' : 'Deuda / activos',
            '${(assets == Decimal.zero ? 0 : (debt.toDouble() / assets.toDouble() * 100)).toStringAsFixed(0)}%',
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            en ? 'Income statement' : 'Estado de Resultados',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
          ),
          pw.SizedBox(height: 4),
          _kv(en ? 'Total income' : 'Ingresos totales', m(ing)),
          _kv(en ? 'Fixed expenses' : 'Gastos fijos', m(gastoFijo)),
          _kv(en ? 'Variable expenses' : 'Gastos variables', m(gastoVariable)),
          _kv(en ? 'Result (cash flow)' : 'Resultado (flujo)', m(util)),
          pw.SizedBox(height: 12),
          pw.Text(
            en ? 'Key indicators' : 'Indicadores clave',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
          ),
          pw.SizedBox(height: 4),
          _kv(
            en ? 'Savings rate' : 'Tasa de ahorro',
            '${tasaAhorro.toStringAsFixed(0)}%',
          ),
          _kv(
            en ? 'Expense / income' : 'Gasto / ingreso',
            '${gastoIngreso.toStringAsFixed(0)}%',
          ),
          _kv(
            en ? 'Variable share of expenses' : 'Gasto variable / total',
            '${varShare.toStringAsFixed(0)}%',
          ),
          _kv(
            en ? 'Top category share' : 'Concentración top categoría',
            '${topShare.toStringAsFixed(0)}%',
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            en ? 'Conclusions' : 'Conclusiones',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
          ),
          pw.SizedBox(height: 4),
          for (final s in conclusions) pw.Bullet(text: s),
          pw.SizedBox(height: 16),
          pw.Text(
            l10n.pdfMovements(txns.length),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: [
              l10n.dateLabel,
              l10n.commonType,
              l10n.commonCategory,
              l10n.commonAmount,
            ],
            data: [
              for (final t in txns)
                [
                  _date(t.date),
                  t.type == TransactionType.income
                      ? l10n.commonIncome
                      : l10n.commonExpense,
                  byId[t.categoryId]?.name ?? '',
                  m(t.type == TransactionType.income ? t.amount : -t.amount),
                ],
            ],
          ),
        ],
      ),
    );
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
    required AppLocalizations l10n,
    required Locale locale,
  }) async {
    final bytes = await buildReport(
      start: start,
      end: end,
      l10n: l10n,
      locale: locale,
    );
    final dir = await getApplicationDocumentsDirectory();
    final now = DateTime.now();
    final name =
        'noova_reporte_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.pdf';
    final f = File('${dir.path}/$name');
    await f.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(f.path)], text: l10n.pdfReportTitle),
    );
    return f;
  }
}
