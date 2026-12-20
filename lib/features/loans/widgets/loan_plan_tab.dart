import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/i18n_lite.dart';
import '../../../data/models/condition_segment.dart';
import '../../../data/models/loan.dart';
import '../../../data/models/loan_payment.dart';
import '../../../data/services/loan_calculator.dart';
import 'loan_widgets.dart';

/// "Plan" tab: period-by-period amortization table. In `real` mode every real
/// payment's interest cell is editable and the plan recalculates on change
/// (D11 / FR-017). Export delegates to [onExport] with the current plan.
class LoanPlanTab extends StatefulWidget {
  final Loan loan;
  final List<ConditionSegment> conds;
  final List<LoanPayment> pagos;

  /// Persists an edited payment (optional in tests).
  final Future<void> Function(LoanPayment payment)? onPersistPayment;

  /// Triggers Excel export for the given (current) plan (optional in tests).
  final Future<void> Function(LoanPlan plan)? onExport;

  const LoanPlanTab({
    super.key,
    required this.loan,
    required this.conds,
    required this.pagos,
    this.onPersistPayment,
    this.onExport,
  });

  @override
  State<LoanPlanTab> createState() => _LoanPlanTabState();
}

class _LoanPlanTabState extends State<LoanPlanTab> {
  late List<LoanPayment> _pagos;
  late LoanPlan _plan;

  @override
  void initState() {
    super.initState();
    _pagos = [...widget.pagos]..sort((a, b) => a.fecha.compareTo(b.fecha));
    _plan = LoanCalculator.build(widget.loan, widget.conds, pagos: _pagos);
  }

  @override
  void didUpdateWidget(covariant LoanPlanTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.pagos, widget.pagos) ||
        !identical(oldWidget.conds, widget.conds)) {
      _pagos = [...widget.pagos]..sort((a, b) => a.fecha.compareTo(b.fecha));
      _plan = LoanCalculator.build(widget.loan, widget.conds, pagos: _pagos);
    }
  }

  void _recompute() {
    _plan = LoanCalculator.build(widget.loan, widget.conds, pagos: _pagos);
  }

  Future<void> _editInteres(int paymentIndex) async {
    final l10n = AppLocalizations.of(context);
    final payment = _pagos[paymentIndex];
    final ctrl = TextEditingController(
      text: DecimalUtils.fromBps(payment.interesRealBps).toStringAsFixed(2),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.loansEditInteresTitle),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.loansEditInteresLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final parsed = DecimalUtils.tryParse(ctrl.text);
    if (parsed == null) return;
    payment.interesRealBps = DecimalUtils.toBps(parsed);
    setState(_recompute);
    if (widget.onPersistPayment != null) {
      await widget.onPersistPayment!(payment);
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.loansInteresUpdated)));
    }
  }

  Future<void> _editCuota(int paymentIndex) async {
    final l10n = AppLocalizations.of(context);
    final payment = _pagos[paymentIndex];
    final ctrl = TextEditingController(
      text: DecimalUtils.fromBps(payment.cuotaBps).toStringAsFixed(2),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          tr(
            context,
            'Editar cuota (total pagado)',
            'Edit payment (total paid)',
          ),
        ),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: tr(context, 'Cuota total', 'Total payment'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final parsed = DecimalUtils.tryParse(ctrl.text);
    if (parsed == null) return;
    payment.cuotaBps = DecimalUtils.toBps(parsed);
    setState(_recompute);
    if (widget.onPersistPayment != null) {
      await widget.onPersistPayment!(payment);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, 'Cuota actualizada ✓', 'Payment updated ✓'),
          ),
        ),
      );
    }
  }

  Future<void> _addRealPayment() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    var fecha = DateTime(now.year, now.month + 1, widget.loan.diaPago);
    final cuota = TextEditingController();
    final interes = TextEditingController();
    final seguro = TextEditingController();
    final comision = TextEditingController();
    final feci = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Agregar pago real', 'Add real payment')),
        content: StatefulBuilder(
          builder: (ctx2, setD) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx2,
                      initialDate: fecha,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(now.year + 40, 12, 31),
                    );
                    if (picked != null) setD(() => fecha = picked);
                  },
                  icon: const Icon(Icons.event, size: 18),
                  label: Text(loanDate(fecha)),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('payCuotaField'),
                  controller: cuota,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: tr(context, 'Cuota total', 'Total payment'),
                  ),
                ),
                TextField(
                  key: const ValueKey('payInteresField'),
                  controller: interes,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: tr(context, 'Interés real', 'Real interest'),
                  ),
                ),
                TextField(
                  controller: seguro,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: tr(
                      context,
                      'Seguro (opcional)',
                      'Insurance (optional)',
                    ),
                  ),
                ),
                TextField(
                  controller: comision,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: tr(
                      context,
                      'Comisión (opcional)',
                      'Fee (optional)',
                    ),
                  ),
                ),
                TextField(
                  controller: feci,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: tr(
                      context,
                      'FECI (opcional)',
                      'FECI (optional)',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('paySaveButton'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (ok != true) return;
    int b(TextEditingController t) {
      final d = DecimalUtils.tryParse(t.text);
      return d == null ? 0 : DecimalUtils.toBps(d);
    }

    final payment = LoanPayment(
      loanId: widget.loan.id,
      fecha: fecha,
      cuotaBps: b(cuota),
      interesRealBps: b(interes),
      seguroBps: b(seguro),
      comisionBps: b(comision),
      feciBps: b(feci),
    );
    _pagos = [..._pagos, payment]..sort((a, b) => a.fecha.compareTo(b.fecha));
    setState(_recompute);
    if (widget.onPersistPayment != null) {
      await widget.onPersistPayment!(payment);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, 'Pago real agregado ✓', 'Real payment added ✓'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    final editable = widget.loan.modo == ModoPrestamo.real;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              if (editable)
                Expanded(
                  child: Text(
                    l10n.loansPlanEditableHint,
                    style: TextStyle(fontSize: 11, color: c.textSecondary),
                  ),
                )
              else
                const Spacer(),
              if (editable)
                IconButton.filledTonal(
                  key: const ValueKey('loansAddRealPayment'),
                  tooltip: tr(context, 'Agregar pago real', 'Add real payment'),
                  onPressed: _addRealPayment,
                  icon: const Icon(Icons.add_card, size: 20),
                ),
              const SizedBox(width: 6),
              FilledButton.icon(
                key: const ValueKey('loansExportButton'),
                onPressed: widget.onExport == null
                    ? null
                    : () => widget.onExport!(_plan),
                icon: const Icon(Icons.download, size: 18),
                label: Text(l10n.loansExport),
              ),
            ],
          ),
        ),
        if (_plan.saldoAlPlazo != null && _plan.saldoAlPlazo! > Decimal.zero)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              tr(
                context,
                'Al plazo quedan ${loanMoney(_plan.saldoAlPlazo!)} sin amortizar: '
                    'la cuota no alcanza a pagar todo el préstamo.',
                'At maturity ${loanMoney(_plan.saldoAlPlazo!)} remains unpaid: '
                    'the payment does not cover the whole loan.',
              ),
              style: TextStyle(fontSize: 11, color: c.danger),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 820,
              child: Column(
                children: [
                  _headerRow(context, l10n),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: _buildRowWidgets(context, editable),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static const _w = [
    40.0,
    90.0,
    50.0,
    70.0,
    90.0,
    80.0,
    70.0,
    100.0,
    110.0,
    100.0,
  ];

  Widget _headerRow(BuildContext context, AppLocalizations l10n) {
    final c = context.app.colors;
    final labels = [
      l10n.loansColNum,
      l10n.loansColFecha,
      l10n.loansColDias,
      l10n.loansColTasa,
      l10n.loansColInteres,
      l10n.loansColSegCom,
      l10n.loansColFeci,
      l10n.loansColCapital,
      l10n.loansColTotalPagado,
      l10n.loansColSaldo,
    ];
    return Container(
      color: c.card,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            SizedBox(
              width: _w[i],
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(int i, Widget child) => SizedBox(
    width: _w[i],
    child: Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: child,
      ),
    ),
  );

  List<Widget> _buildRowWidgets(BuildContext context, bool editable) {
    final c = context.app.colors;
    final out = <Widget>[];
    var realIdx = 0;
    for (var i = 0; i < _plan.rows.length; i++) {
      final r = _plan.rows[i];
      final canEdit = editable && r.real;
      final int? paymentIndex = r.real ? realIdx : null;
      if (r.real) realIdx++;

      final cells = <Widget>[
        _cell(0, Text('${i + 1}')),
        _cell(1, Text(loanDate(r.fecha))),
        _cell(2, Text('${r.dias}')),
        _cell(
          3,
          Text('${(r.tasa * Decimal.fromInt(100)).toStringAsFixed(2)}%'),
        ),
        _cell(
          4,
          InkWell(
            key: ValueKey('planInteresCell_$i'),
            onTap: canEdit ? () => _editInteres(paymentIndex!) : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  loanMoney(r.interes),
                  key: ValueKey('planInteres_$i'),
                  style: TextStyle(
                    color: canEdit ? c.primary : null,
                    decoration: canEdit ? TextDecoration.underline : null,
                  ),
                ),
                if (canEdit) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.edit, size: 12, color: c.primary),
                ],
              ],
            ),
          ),
        ),
        _cell(
          5,
          Text(
            loanMoney(r.seguro + r.comision),
            key: ValueKey('planSegCom_$i'),
          ),
        ),
        _cell(6, Text(loanMoney(r.feci), key: ValueKey('planFeci_$i'))),
        _cell(7, Text(loanMoney(r.capital), key: ValueKey('planCapital_$i'))),
        _cell(
          8,
          (editable && r.real)
              ? InkWell(
                  key: ValueKey('planTotalCell_$i'),
                  onTap: () => _editCuota(paymentIndex!),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        loanMoney(r.totalPagado),
                        key: ValueKey('planTotal_$i'),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.edit, size: 12, color: c.primary),
                    ],
                  ),
                )
              : Text(loanMoney(r.totalPagado), key: ValueKey('planTotal_$i')),
        ),
        _cell(9, Text(loanMoney(r.saldo), key: ValueKey('planSaldo_$i'))),
      ];
      out.add(
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Row(children: cells),
        ),
      );
    }
    return out;
  }
}
