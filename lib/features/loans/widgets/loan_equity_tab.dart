import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/money_format.dart';
import '../../../data/models/loan.dart';
import '../../../data/models/loan_collateral.dart';
import '../../../data/models/loan_valuation.dart';
import '../../../data/services/equity_analyzer.dart';
import '../../../data/services/sale_analyzer.dart';
import '../loans_providers.dart';
import '../../../core/utils/i18n_lite.dart';

class LoanEquityTab extends ConsumerWidget {
  final Loan loan;
  final LoanCollateral? collateral;
  final List<LoanValuation> valuations;
  final int saldoActualBps;

  const LoanEquityTab({
    super.key,
    required this.loan,
    required this.collateral,
    required this.valuations,
    required this.saldoActualBps,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.app.colors;
    final col = collateral;
    if (col == null) {
      return Center(
          child: Text(tr(context, 'Agrega los datos de la propiedad o vehículo en el asistente.', 'Add the property or vehicle details in the wizard.'),
              style: TextStyle(color: c.textSecondary)));
    }
    final equity = EquityAnalyzer.analyze(EquityInputs(
      valorCompraBps: col.valorCompraBps,
      avaluoBancoBps: col.avaluoBancoBps,
      valorMercadoActualBps: col.valorMercadoActualBps,
      montoOriginalBps: loan.montoOriginalBps,
      abonoInicialBps: col.abonoInicialBps,
      descuentoPromotorBps: col.descuentoPromotorBps,
      voucherBps: col.voucherBps,
      gastosCierreBps: col.gastosCierreBps,
      comisionBancariaBps: col.comisionBancariaBps,
      otrosGastosBps: col.otrosGastosBps,
      saldoActualBps: saldoActualBps,
    ));
    Widget kpi(String label, String value, {String? tip, Color? color}) =>
        Card(
          margin: const EdgeInsets.all(4),
          child: ListTile(
            dense: true,
            title: Row(children: [
              Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
              if (tip != null) ...[
                const SizedBox(width: 3),
                Tooltip(message: tip, child: Icon(Icons.help_outline, size: 13, color: c.textSecondary)),
              ],
            ]),
            subtitle: Text(value,
                style: TextStyle(fontWeight: FontWeight.w700, color: color)),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        Wrap(children: [
          SizedBox(width: 170, child: kpi('LTV inicial', '${equity.ltvInicialPct?.toStringAsFixed(2) ?? '-'}%',
              tip: 'Préstamo original sobre avalúo o precio de compra.', color: c.warning)),
          SizedBox(width: 170, child: kpi('LTV actual', '${equity.ltvActualPct.toStringAsFixed(2)}%',
              tip: 'Saldo actual sobre valor de mercado. Más de 90% = riesgo alto.', color: equity.ltvActualPct > Decimal.fromInt(90) ? c.danger : c.success)),
          SizedBox(width: 170, child: kpi('Equity', MoneyFormat.format(equity.equity), tip: 'Valor de mercado menos saldo hipotecario.')),
          SizedBox(width: 170, child: kpi('Plusvalía', MoneyFormat.format(equity.plusvalia), tip: 'Valor de mercado menos precio de compra.')),
          SizedBox(width: 170, child: kpi('Precio neto', MoneyFormat.format(equity.precioNeto), tip: 'Precio de compra menos descuentos y vouchers.')),
          SizedBox(width: 170, child: kpi('Aporte propio', MoneyFormat.format(equity.aportePropio), tip: 'Diferencia entre precio neto y monto financiado.')),
        ]),
        if (equity.alertas.isNotEmpty)
          Card(
            color: c.warning.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final a in equity.alertas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text('• $a', style: TextStyle(fontSize: 11, color: c.warning)),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text(tr(context, 'Historial de valoraciones', 'Valuation history'),
              style: TextStyle(fontWeight: FontWeight.w700))),
          TextButton.icon(
            key: const ValueKey('loanUpdateValue'),
            onPressed: () async {
              final ctrl = TextEditingController(
                  text: DecimalUtils.fromBps(col.valorMercadoActualBps).toDouble().toStringAsFixed(2));
              final val = await showDialog<double>(context: context, builder: (ctx) => AlertDialog(
                title: Text(tr(context, 'Actualizar valor de mercado', 'Update market value')),
                content: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: tr(context, 'Valor en USD', 'Value in USD'))),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr(context, 'Cancelar', 'Cancel'))),
                  FilledButton(onPressed: () => Navigator.pop(ctx, double.tryParse(ctrl.text)), child: Text(tr(context, 'Guardar', 'Save'))),
                ],
              ));
              if (val == null || val <= 0) return;
              final newBps = DecimalUtils.toBps(Decimal.parse(val.toStringAsFixed(2)));
              col.valorMercadoActualBps = newBps;
              col.fechaValoracion = DateTime.now();
              final colRepo = await ref.read(loanCollateralRepoProvider.future);
              await colRepo.upsert(col);
              final valRepo = await ref.read(loanValuationRepoProvider.future);
              await valRepo.insert(LoanValuation(loanId: loan.id, valorBps: newBps, fuente: ValuationSource.mercado));
              ref.invalidate(loanDetailProvider(loan.id));
            },
            icon: const Icon(Icons.edit, size: 16),
            label: Text(tr(context, 'Actualizar valor', 'Update value')),
          ),
        ]),
        for (final v in valuations.reversed)
          ListTile(
            dense: true,
            leading: const Icon(Icons.timeline, size: 18),
            title: Text(MoneyFormat.format(DecimalUtils.fromBps(v.valorBps))),
            subtitle: Text('${v.fecha.toIso8601String().substring(0, 10)} · ${v.fuente.name}'),
          ),
        const SizedBox(height: 8),
        Text(tr(context, 'Datos indicativos. Confirma avalúos, impuestos y costos con tu contador o abogado.', 'Indicative data. Confirm appraisals, taxes and costs with your accountant or lawyer.'),
            style: TextStyle(fontSize: 11, color: c.textSecondary)),
      ],
    );
  }
}

class LoanSaleTab extends StatefulWidget {
  final int saldoActualBps;
  final int valorCompraBps;
  final int valorMercadoBps;
  const LoanSaleTab({super.key, required this.saldoActualBps, required this.valorCompraBps, required this.valorMercadoBps});

  @override
  State<LoanSaleTab> createState() => _LoanSaleTabState();
}

class _LoanSaleTabState extends State<LoanSaleTab> {
  late final precio = TextEditingController(text: DecimalUtils.fromBps(widget.valorMercadoBps).toDouble().toStringAsFixed(2));
  late final catastral = TextEditingController(text: DecimalUtils.fromBps(widget.valorCompraBps).toDouble().toStringAsFixed(2));
  late final costo = TextEditingController(text: DecimalUtils.fromBps(widget.valorCompraBps).toDouble().toStringAsFixed(2));
  final comision = TextEditingController(text: '5.00');
  final itbms = TextEditingController(text: '7.00');
  final gastos = TextEditingController(text: '0.00');
  SaleResult? result;

  Decimal _d(TextEditingController c) => DecimalUtils.tryParse(c.text) ?? Decimal.zero;
  int _bps(TextEditingController c) => DecimalUtils.toBps(_d(c));
  int _pct(TextEditingController c) => (_d(c) * Decimal.fromInt(100)).round().toBigInt().toInt();

  void _calc() {
    setState(() {
      result = SaleAnalyzer.analyze(SaleInput(
        precioVentaBps: _bps(precio),
        valorCatastralBps: _bps(catastral),
        costoFiscalBps: _bps(costo),
        comisionPctBps: _pct(comision),
        itbmsPctBps: _pct(itbms),
        gastosVentaBps: _bps(gastos),
        saldoHipotecarioBps: widget.saldoActualBps,
      ));
    });
  }

  Widget _field(TextEditingController c, String label, {String? suffix}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, suffixText: suffix, isDense: true),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final r = result;
    return ListView(padding: const EdgeInsets.all(12), children: [
      Text(tr(context, 'Análisis de venta y neto', 'Sale and net analysis'), style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(tr(context, 'ITBI 2% y anticipo ISR 3% son estimaciones indicativas; confirma con tu contador.', 'ITBI 2% and ISR 3% advance are indicative estimates; confirm with your accountant.'),
          style: TextStyle(fontSize: 11, color: c.textSecondary)),
      _field(precio, 'Precio de venta', suffix: 'USD'),
      _field(catastral, 'Valor catastral', suffix: 'USD'),
      _field(costo, 'Costo fiscal', suffix: 'USD'),
      Row(children: [
        Expanded(child: _field(comision, 'Comisión corretaje', suffix: '%')),
        const SizedBox(width: 8),
        Expanded(child: _field(itbms, 'ITBMS sobre comisión', suffix: '%')),
      ]),
      _field(gastos, 'Gastos de venta', suffix: 'USD'),
      FilledButton(onPressed: _calc, child: Text(tr(context, 'Calcular venta', 'Calculate sale'))),
      if (r != null) ...[
        const SizedBox(height: 8),
        Card(child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _row('ITBI (2%)', r.itbi),
          _row('Anticipo ISR (3%)', r.anticipoIsr),
          _row('Comisión total (con ITBMS)', r.comisionTotal),
          _row('Ganancia estimada', r.ganancia),
          _row('ISR 10% estimado', r.isr10),
          _row('ISR final estimado', r.isrFinal),
          _row('Excedente', r.excedente),
          const Divider(),
          _row('Neto del vendedor', r.netoVendedor, highlight: true),
          _row('Efectivo en el cierre', r.efectivoCierre),
        ]))),
        Text(tr(context, 'Opciones: ISR 10% sobre ganancia o 3% definitivo. La comisión es negociable, no es impuesto.', 'Options: ISR 10% on gain or 3% definitive. The commission is negotiable, not a tax.'),
            style: TextStyle(fontSize: 11, color: c.textSecondary)),
      ],
    ]);
  }

  Widget _row(String label, Decimal value, {bool highlight = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
          Text(MoneyFormat.format(value),
              style: TextStyle(fontSize: 12, fontWeight: highlight ? FontWeight.w800 : FontWeight.w500)),
        ]),
      );
}

class LoanLearningTab extends StatelessWidget {
  const LoanLearningTab({super.key});

  static const _items = [
    ('Amortización', 'Cada pago cubre primero intereses y luego capital.'),
    ('Tasa de interés', 'Porcentaje anual que cobra el banco; afecta el interés de cada período.'),
    ('Cuota', 'Pago total mensual: interés + capital + seguro + comisión + FECI.'),
    ('Saldo de capital', 'Lo que aún debes del préstamo; baja cuando pagas capital.'),
    ('FECI', 'Fondo Especial de Compensación de Intereses; sobretasa sobre el saldo (Ley 4 de 1994).'),
    ('Amortización negativa', 'Si la cuota no cubre intereses y cargos, la deuda puede crecer.'),
    ('LTV inicial', 'Monto del préstamo dividido entre el avalúo o precio de compra.'),
    ('LTV actual', 'Saldo actual dividido entre el valor de mercado actual.'),
    ('Equity', 'Valor de mercado menos el saldo hipotecario.'),
    ('Plusvalía', 'Aumento del valor de la propiedad frente al precio de compra.'),
    ('ITBI', 'Impuesto de transferencia inmobiliaria del 2%, normalmente a cargo del vendedor.'),
    ('Anticipo ISR', 'Adelanto del 3% sobre la venta; puede ser crédito o reembolsable.'),
    ('ISR ganancia', '10% sobre la ganancia neta de la venta, después de gastos deducibles.'),
    ('Comisión de corretaje', 'Honorario negociable (3–6% + ITBMS 7%), no es un impuesto.'),
    ('Neto de venta', 'Lo que recibe el vendedor después de impuestos, comisión, gastos y saldo hipotecario.'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return ListView(padding: const EdgeInsets.all(12), children: [
      for (final e in _items)
        ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 8),
          title: Text(e.$1, style: const TextStyle(fontSize: 13)),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(e.$2, style: TextStyle(fontSize: 12, color: c.textSecondary)),
              ),
            ),
          ],
        ),
    ]);
  }
}
