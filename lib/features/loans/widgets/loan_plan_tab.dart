import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.loansInteresUpdated)),
      );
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
        title: const Text('Editar cuota (total pagado)'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Cuota total'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (saved != true) return;
    final parsed = DecimalUtils.tryParse(ctrl.text);
    if (parsed == null) return;
    payment.cuotaBps = DecimalUtils.toBps(parsed);
    setState(_recompute);
    if (widget.onPersistPayment != null) await widget.onPersistPayment!(payment);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cuota actualizada ✓')));
    }
  }

  DateTime? _parseDate(String s) {
    final t = s.trim();
    final iso = DateTime.tryParse(t);
    if (iso != null) return iso;
    final m = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})$').firstMatch(t);
    if (m != null) {
      var y = int.parse(m.group(3)!);
      if (y < 100) y += 2000;
      return DateTime(y, int.parse(m.group(2)!), int.parse(m.group(1)!));
    }
    return null;
  }

  int _toBps(String s) {
    final d = DecimalUtils.tryParse(s.trim());
    return d == null ? 0 : DecimalUtils.toBps(d);
  }

  Future<void> _bulkPayments() async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cargar pagos reales (masivo)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Una línea por pago, separada por punto y coma:\n'
                'fecha;cuota;interes[;seguro;comision;feci]\n'
                'Ejemplo:\n2024-01-15;250.00;10.00\n15/02/2024;250.00;9.50',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('bulkPaymentsField'),
                controller: ctrl,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                    hintText: 'fecha;cuota;interes', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              key: const ValueKey('bulkPaymentsSave'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (ok != true) return;
    final added = <LoanPayment>[];
    for (final raw in ctrl.text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final parts = line.split(RegExp(r'[;\t]'));
      if (parts.length < 3) continue;
      final fecha = _parseDate(parts[0]);
      if (fecha == null) continue;
      final cuota = _toBps(parts[1]);
      final interes = _toBps(parts[2]);
      if (cuota == 0 && interes == 0) continue;
      added.add(LoanPayment(
        loanId: widget.loan.id,
        fecha: fecha,
        cuotaBps: cuota,
        interesRealBps: interes,
        seguroBps: parts.length > 3 ? _toBps(parts[3]) : 0,
        comisionBps: parts.length > 4 ? _toBps(parts[4]) : 0,
        feciBps: parts.length > 5 ? _toBps(parts[5]) : 0,
      ));
    }
    if (added.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No se reconoció ningún pago. Revisa el formato.')));
      }
      return;
    }
    for (final p in added) {
      if (widget.onPersistPayment != null) await widget.onPersistPayment!(p);
    }
    _pagos = [..._pagos, ...added]..sort((a, b) => a.fecha.compareTo(b.fecha));
    setState(_recompute);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${added.length} pagos cargados ✓')));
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
        title: const Text('Agregar pago real'),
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
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Cuota total'),
                ),
                TextField(
                  key: const ValueKey('payInteresField'),
                  controller: interes,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Interés real'),
                ),
                TextField(
                  controller: seguro,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Seguro (opcional)'),
                ),
                TextField(
                  controller: comision,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Comisión (opcional)'),
                ),
                TextField(
                  controller: feci,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'FECI (opcional)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              key: const ValueKey('paySaveButton'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonSave)),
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
    if (widget.onPersistPayment != null) await widget.onPersistPayment!(payment);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pago real agregado ✓')));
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
                  tooltip: 'Agregar pago real',
                  onPressed: _addRealPayment,
                  icon: const Icon(Icons.add_card, size: 20),
                ),
              if (editable)
                IconButton.filledTonal(
                  key: const ValueKey('loansBulkPayments'),
                  tooltip: 'Cargar pagos (masivo)',
                  onPressed: _bulkPayments,
                  icon: const Icon(Icons.playlist_add, size: 20),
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
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                headingRowHeight: 40,
                dataRowMinHeight: 34,
                dataRowMaxHeight: 40,
                columnSpacing: 18,
                columns: [
                  DataColumn(label: Text(l10n.loansColNum)),
                  DataColumn(label: Text(l10n.loansColFecha)),
                  DataColumn(label: Text(l10n.loansColDias)),
                  DataColumn(label: Text(l10n.loansColTasa)),
                  DataColumn(label: Text(l10n.loansColInteres)),
                  DataColumn(label: Text(l10n.loansColSegCom)),
                  DataColumn(label: Text(l10n.loansColFeci)),
                  DataColumn(label: Text(l10n.loansColCapital)),
                  DataColumn(label: Text(l10n.loansColTotalPagado)),
                  DataColumn(label: Text(l10n.loansColSaldo)),
                ],
                rows: _buildRows(context, editable),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<DataRow> _buildRows(BuildContext context, bool editable) {
    final rows = <DataRow>[];
    var realIdx = 0;
    for (var i = 0; i < _plan.rows.length; i++) {
      final r = _plan.rows[i];
      final canEdit = editable && r.real;
      final int? paymentIndex = r.real ? realIdx : null;
      if (r.real) realIdx++;

      rows.add(
        DataRow(
          cells: [
            DataCell(Text('${i + 1}')),
            DataCell(Text(loanDate(r.fecha))),
            DataCell(Text('${r.dias}')),
            DataCell(
                Text('${(r.tasa * Decimal.fromInt(100)).toStringAsFixed(2)}%')),
            DataCell(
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
                        color: canEdit ? context.app.colors.primary : null,
                        decoration: canEdit ? TextDecoration.underline : null,
                      ),
                    ),
                    if (canEdit) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.edit,
                          size: 12, color: context.app.colors.primary),
                    ],
                  ],
                ),
              ),
            ),
            DataCell(Text(loanMoney(r.seguro + r.comision),
                key: ValueKey('planSegCom_$i'))),
            DataCell(Text(loanMoney(r.feci), key: ValueKey('planFeci_$i'))),
            DataCell(
                Text(loanMoney(r.capital), key: ValueKey('planCapital_$i'))),
            DataCell(
              (editable && r.real)
                  ? InkWell(
                      key: ValueKey('planTotalCell_$i'),
                      onTap: () => _editCuota(paymentIndex!),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(loanMoney(r.totalPagado),
                              key: ValueKey('planTotal_$i')),
                          const SizedBox(width: 4),
                          Icon(Icons.edit,
                              size: 12, color: context.app.colors.primary),
                        ],
                      ),
                    )
                  : Text(loanMoney(r.totalPagado), key: ValueKey('planTotal_$i')),
            ),
            DataCell(Text(loanMoney(r.saldo), key: ValueKey('planSaldo_$i'))),
          ],
        ),
      );
    }
    return rows;
  }
}
