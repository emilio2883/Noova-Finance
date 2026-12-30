import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../core/utils/i18n_lite.dart';
import '../../data/models/condition_segment.dart';
import '../../data/models/loan.dart';
import '../../shared/ui/loading_state.dart';
import '../../shared/widgets/date_picker_field.dart';
import '../../shared/widgets/day_of_month_field.dart';
import 'loans_providers.dart';
import 'widgets/loan_condiciones_tab.dart';

/// Registro / edición de un préstamo (campos + tramos de condición).
class LoanEditScreen extends ConsumerWidget {
  final int? loanId;
  const LoanEditScreen({super.key, this.loanId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (loanId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.loansNewTitle)),
        body: LoanEditForm(
          initial: null,
          initialConds: const [],
          onSave: (loan, conds) => _persistNew(context, ref, loan, conds),
        ),
      );
    }
    final async = ref.watch(loanDetailProvider(loanId!));
    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.loansEditTitle)),
        body: const LoadingState(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.loansEditTitle)),
        body: Center(child: Text(l10n.loansLoadError)),
      ),
      data: (detail) => Scaffold(
        appBar: AppBar(title: Text(l10n.loansEditTitle)),
        body: detail == null
            ? Center(child: Text(l10n.loansLoadError))
            : LoanEditForm(
                initial: detail.loan,
                initialConds: detail.conds,
                onSave: (loan, conds) =>
                    _persistEdit(context, ref, loan, conds),
              ),
      ),
    );
  }

  Future<void> _persistNew(
    BuildContext context,
    WidgetRef ref,
    Loan loan,
    List<ConditionSegment> conds,
  ) async {
    final loanRepo = await ref.read(loanRepoProvider.future);
    final condRepo = await ref.read(conditionSegmentRepoProvider.future);
    final id = await loanRepo.insert(loan);
    for (final c in conds) {
      c.loanId = id;
      await condRepo.insert(c);
    }
    ref.invalidate(loansListProvider);
    ref.invalidate(loansDebtProvider);
    if (context.mounted) context.pop();
  }

  Future<void> _persistEdit(
    BuildContext context,
    WidgetRef ref,
    Loan loan,
    List<ConditionSegment> conds,
  ) async {
    final loanRepo = await ref.read(loanRepoProvider.future);
    final condRepo = await ref.read(conditionSegmentRepoProvider.future);
    await loanRepo.update(loan);
    final existing = await condRepo.byLoan(loan.id);
    for (final c in existing) {
      await condRepo.delete(c.id);
    }
    for (final c in conds) {
      c.loanId = loan.id;
      await condRepo.insert(c);
    }
    ref.invalidate(loansListProvider);
    ref.invalidate(loansDebtProvider);
    ref.invalidate(loanDetailProvider(loan.id));
    if (context.mounted) context.pop();
  }
}

class LoanEditForm extends StatefulWidget {
  final Loan? initial;
  final List<ConditionSegment> initialConds;
  final Future<void> Function(Loan loan, List<ConditionSegment> conds) onSave;

  const LoanEditForm({
    super.key,
    required this.initial,
    required this.initialConds,
    required this.onSave,
  });

  @override
  State<LoanEditForm> createState() => _LoanEditFormState();
}

class _LoanEditFormState extends State<LoanEditForm> {
  late final TextEditingController _nombre;
  late final TextEditingController _banco;
  late final TextEditingController _monto;
  late final TextEditingController _saldoInicial;
  late final TextEditingController _saldoBanco;
  late int _diaPagoVal;

  late int _base;
  late Convencion _conv;
  late ModoPrestamo _modo;
  late DateTime _emision;
  late bool _hasCulminacion;
  late DateTime _culminacion;
  List<ConditionSegment> _conds = const [];

  @override
  void initState() {
    super.initState();
    final l = widget.initial;
    _nombre = TextEditingController(text: l?.nombre ?? '');
    _banco = TextEditingController(text: l?.banco ?? '');
    _monto = TextEditingController(
      text: l == null
          ? ''
          : DecimalUtils.fromBps(l.principalBps).toStringAsFixed(2),
    );
    _saldoInicial = TextEditingController(
      text: l?.saldoInicialBps == null
          ? ''
          : DecimalUtils.fromBps(l!.saldoInicialBps!).toStringAsFixed(2),
    );
    _saldoBanco = TextEditingController(
      text: l?.saldoBancoBps == null
          ? ''
          : DecimalUtils.fromBps(l!.saldoBancoBps!).toStringAsFixed(2),
    );
    _diaPagoVal = (l?.diaPago ?? 1).clamp(1, 31);
    _base = l?.baseAnual ?? 360;
    _conv = l?.convencion ?? Convencion.conv30360;
    _modo = l?.modo ?? ModoPrestamo.calc;
    _emision =
        l?.fechaEmision ??
        DateTime(DateTime.now().year, DateTime.now().month, 1);
    _hasCulminacion = l?.fechaCulminacion != null;
    _culminacion =
        l?.fechaCulminacion ??
        DateTime(_emision.year + 5, _emision.month, _emision.day);
    _conds = widget.initialConds;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _banco.dispose();
    _monto.dispose();
    _saldoInicial.dispose();
    _saldoBanco.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.loansErrorNombre)));
      return;
    }
    final monto = DecimalUtils.tryParse(_monto.text) ?? Decimal.zero;
    final saldo = _saldoInicial.text.trim().isEmpty
        ? null
        : DecimalUtils.tryParse(_saldoInicial.text);
    if ((monto <= Decimal.zero) && (saldo == null || saldo <= Decimal.zero)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.loansErrorMonto)));
      return;
    }
    if (_hasCulminacion && !_culminacion.isAfter(_emision)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'La fecha de culminación debe ser posterior al inicio.',
              'The end date must be after the start date.',
            ),
          ),
        ),
      );
      return;
    }
    if (_conds.isEmpty ||
        _conds.every((c) => c.cuotaBps <= 0 && c.tasaBps <= 0)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.loansErrorCondicion)));
      return;
    }
    final base = widget.initial ?? Loan();
    base
      ..nombre = nombre
      ..banco = _banco.text.trim().isEmpty ? null : _banco.text.trim()
      ..principalBps = DecimalUtils.toBps(
        monto < Decimal.zero ? Decimal.zero : monto,
      )
      ..saldoInicialBps = saldo == null || saldo <= Decimal.zero
          ? null
          : DecimalUtils.toBps(saldo)
      ..saldoBancoBps = _saldoBanco.text.trim().isEmpty
          ? null
          : DecimalUtils.toBps(
              DecimalUtils.tryParse(_saldoBanco.text) ?? Decimal.zero,
            )
      ..saldoBancoFecha = _saldoBanco.text.trim().isEmpty
          ? null
          : DateTime.now()
      ..diaPago = _diaPagoVal
      ..baseAnual = _base
      ..convencion = _conv
      ..modo = _modo
      ..fechaEmision = _emision
      ..fechaCulminacion = _hasCulminacion ? _culminacion : null;
    await widget.onSave(base, _conds);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.loansSectionDatos,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        _text(_nombre, l10n.loansFieldNombre, key: 'loanNombreField'),
        _text(_banco, l10n.loansFieldBanco, key: 'loanBancoField'),
        _text(
          _monto,
          l10n.loansFieldMonto,
          key: 'loanMontoField',
          number: true,
        ),
        const SizedBox(height: 6),
        DatePickerField(
          value: _emision,
          onChanged: (d) => setState(() => _emision = d),
        ),
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: _hasCulminacion,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  tr(context, 'Definir fecha de culminación', 'Set end date'),
                  style: TextStyle(fontSize: 13),
                ),
                onChanged: (v) => setState(() => _hasCulminacion = v ?? false),
              ),
            ),
          ],
        ),
        if (_hasCulminacion) ...[
          DatePickerField(
            value: _culminacion,
            onChanged: (d) => setState(() => _culminacion = d),
          ),
          const SizedBox(height: 4),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DayOfMonthField(
                value: _diaPagoVal,
                onChanged: (d) => setState(() => _diaPagoVal = d),
                labelText: l10n.loansFieldDiaPago,
                fieldKey: const ValueKey('loanDiaPagoField'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<int>(
                value: _base,
                decoration: InputDecoration(
                  labelText: l10n.loansFieldBase,
                  isDense: true,
                  suffixIcon: _help(
                    context,
                    tr(context, 'Base anual', 'Annual basis'),
                    tr(
                      context,
                      'Es el número de días del año que usa el banco para '
                          'prorratear el interés (360 o 365). Con la misma '
                          'tasa, base 360 genera un interés diario un poco '
                          'mayor que 365. Usa el que indique tu contrato.',
                      'Number of days per year the bank uses to prorate '
                          'interest (360 or 365). For the same rate, 360 '
                          'yields slightly higher daily interest. Use the '
                          'one in your contract.',
                    ),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 360, child: Text('360')),
                  DropdownMenuItem(value: 365, child: Text('365')),
                ],
                onChanged: (v) => setState(() => _base = v ?? 360),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<Convencion>(
          value: _conv,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.loansFieldConvencion,
            isDense: true,
            suffixIcon: _help(
              context,
              tr(context, 'Convención de días', 'Day-count convention'),
              tr(
                context,
                'Define cómo se cuentan los días entre pagos: 30/360 asume '
                    'meses de 30 días (interés casi fijo por mes); '
                    'Actual/360 y Actual/365 usan los días reales del '
                    'calendario. Cambia el interés de cada cuota.',
                'How days between payments are counted: 30/360 assumes '
                    '30-day months; Actual/360 and Actual/365 use real '
                    'calendar days. It changes each installment interest.',
              ),
            ),
          ),
          items: [
            DropdownMenuItem(
              value: Convencion.conv30360,
              child: Text(l10n.loansConvencion30360),
            ),
            DropdownMenuItem(
              value: Convencion.actual360,
              child: Text(l10n.loansConvencionActual360),
            ),
            DropdownMenuItem(
              value: Convencion.actual365,
              child: Text(l10n.loansConvencionActual365),
            ),
          ],
          onChanged: (v) => setState(() => _conv = v ?? _conv),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<ModoPrestamo>(
          value: _modo,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.loansFieldModo,
            isDense: true,
            suffixIcon: _help(
              context,
              tr(context, 'Modo de interés', 'Interest mode'),
              tr(
                context,
                'Pago real del interés: usas el interés que cobra el banco '
                    'en cada pago (reconcilia al centavo). Calculado: la app '
                    'calcula el interés con la tasa y la convención.',
                'Real interest: use the interest charged by the bank on each '
                    'payment (reconciles to the cent). Calculated: the app '
                    'computes interest from rate and convention.',
              ),
            ),
          ),
          items: [
            DropdownMenuItem(
              value: ModoPrestamo.real,
              child: Text(l10n.loansModoReal),
            ),
            DropdownMenuItem(
              value: ModoPrestamo.calc,
              child: Text(l10n.loansModoCalc),
            ),
          ],
          onChanged: (v) => setState(() => _modo = v ?? _modo),
        ),
        const SizedBox(height: 12),
        _text(
          _saldoInicial,
          l10n.loansFieldSaldoInicial,
          key: 'loanSaldoInicialField',
          number: true,
        ),
        _text(
          _saldoBanco,
          tr(
            context,
            'Saldo según banco (opcional)',
            'Bank balance (optional)',
          ),
          key: 'loanSaldoBancoField',
          number: true,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.loansSectionCondiciones,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        Text(
          l10n.loansSectionCondicionesSub,
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
        const SizedBox(height: 10),
        LoanConditionsEditor(
          loanId: widget.initial?.id ?? 0,
          initial: widget.initialConds,
          onChanged: (l) => _conds = l,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('loanSaveButton'),
          onPressed: _save,
          icon: const Icon(Icons.save_outlined, size: 18),
          label: Text(l10n.commonSave),
        ),
      ],
    );
  }

  Widget _help(BuildContext context, String title, String body) {
    return IconButton(
      icon: const Icon(Icons.help_outline, size: 18),
      tooltip: tr(context, '¿Qué es?', 'What is this?'),
      onPressed: () => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context).commonClose),
            ),
          ],
        ),
      ),
    );
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    required String key,
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        key: ValueKey(key),
        controller: controller,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(labelText: label, isDense: true),
      ),
    );
  }
}
