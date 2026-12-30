import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/condition_segment.dart';
import '../../data/models/loan.dart';
import '../../data/models/loan_collateral.dart';
import '../../data/models/loan_valuation.dart';
import 'loans_providers.dart';
import '../../core/utils/i18n_lite.dart';
import '../../shared/widgets/day_of_month_field.dart';

/// Simplified single-screen "Nuevo préstamo" form (spec 035).
///
/// Only the essentials are visible; base/convención/FECI/seguro/comisión and
/// the optional collateral values live in a collapsed "Opciones avanzadas"
/// section. Dates use pickers. A "Calcular cuota" shortcut fills the payment
/// from monto + tasa + plazo. Garantía is optional now: it is only stored when
/// a purchase value is entered (keeps the "Venta" analysis working).
class LoanWizardScreen extends ConsumerStatefulWidget {
  const LoanWizardScreen({super.key});

  @override
  ConsumerState<LoanWizardScreen> createState() => _LoanWizardScreenState();
}

class _LoanWizardScreenState extends ConsumerState<LoanWizardScreen> {
  LoanType _tipo = LoanType.hipotecarioVivienda;
  LoanStartMode _mode = LoanStartMode.saldoActual;
  int _base = 360;
  Convencion _conv = Convencion.conv30360;
  int _diaPagoVal = 1;

  late final Map<String, TextEditingController> c = {
    'nombre': TextEditingController(text: 'Préstamo'),
    'banco': TextEditingController(),
    'saldo': TextEditingController(),
    'saldoInicial': TextEditingController(),
    'saldoCapital': TextEditingController(),
    'culminacion': TextEditingController(
      text: _date(
        DateTime(
          DateTime.now().year + 5,
          DateTime.now().month,
          DateTime.now().day,
        ),
      ),
    ),
    'vencimiento': TextEditingController(
      text: _date(
        DateTime(
          DateTime.now().year + 5,
          DateTime.now().month,
          DateTime.now().day,
        ),
      ),
    ),
    'corte': TextEditingController(text: _date(DateTime.now())),
    'proximo': TextEditingController(
      text: _date(DateTime(DateTime.now().year, DateTime.now().month + 1, 1)),
    ),
    'tasa': TextEditingController(text: '6.25'),
    'cuota': TextEditingController(),
    'seguro': TextEditingController(),
    'comision': TextEditingController(),
    'feci': TextEditingController(text: '0.00'),
    'diaPago': TextEditingController(text: '1'),
    'precio': TextEditingController(),
    'mercado': TextEditingController(),
  };

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime _parseDate(String s, DateTime fallback) =>
      DateTime.tryParse(s.trim()) ?? fallback;

  Decimal _amount(String k) =>
      DecimalUtils.tryParse(c[k]!.text) ?? Decimal.zero;
  int _bps(String k) => DecimalUtils.toBps(_amount(k));
  int _rate(String k) =>
      (_amount(k) * Decimal.fromInt(100)).round().toBigInt().toInt();

  @override
  void dispose() {
    for (final x in c.values) {
      x.dispose();
    }
    super.dispose();
  }

  bool get _isCollateralType =>
      _tipo == LoanType.hipotecarioVivienda ||
      _tipo == LoanType.hipotecarioInversion ||
      _tipo == LoanType.autoNuevo ||
      _tipo == LoanType.autoUsado;

  Future<void> _pickDate(String key) async {
    final current = _parseDate(c[key]!.text, DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => c[key]!.text = _date(picked));
  }

  Decimal _pow(Decimal base, int exp) {
    var r = Decimal.one;
    for (var k = 0; k < exp; k++) {
      r = r * base;
    }
    return r;
  }

  /// Standard annuity payment: cuota = P·i / (1 − (1+i)^−n).
  Decimal _calcCuota(Decimal principal, Decimal annualRatePct, int n) {
    if (n <= 0 || principal <= Decimal.zero) return Decimal.zero;
    final i =
        (((annualRatePct / Decimal.fromInt(100)).toDecimal(
                  scaleOnInfinitePrecision: 12,
                )) /
                Decimal.fromInt(12))
            .toDecimal(scaleOnInfinitePrecision: 12);
    if (i <= Decimal.zero) {
      return DecimalUtils.round2(
        (principal / Decimal.fromInt(n)).toDecimal(
          scaleOnInfinitePrecision: 12,
        ),
      );
    }
    final powN = _pow(Decimal.one + i, n);
    final denom =
        (Decimal.one -
        (Decimal.one / powN).toDecimal(scaleOnInfinitePrecision: 12));
    if (denom <= Decimal.zero) return Decimal.zero;
    return DecimalUtils.round2(
      (principal * i / denom).toDecimal(scaleOnInfinitePrecision: 2),
    );
  }

  int _plazoMeses(DateTime inicio, DateTime fin) =>
      (fin.year - inicio.year) * 12 + fin.month - inicio.month;

  void _fillCuota() {
    final rate = _amount('tasa');
    final DateTime inicio;
    final DateTime fin;
    final Decimal principal;
    if (_mode == LoanStartMode.saldoActual) {
      principal = _amount('saldo');
      inicio = _parseDate(c['corte']!.text, DateTime.now());
      fin = _parseDate(c['culminacion']!.text, DateTime.now());
    } else {
      principal = _amount('saldoCapital');
      inicio = DateTime.now();
      fin = _parseDate(c['vencimiento']!.text, DateTime.now());
    }
    final n = _plazoMeses(inicio, fin);
    final cuota = _calcCuota(principal, rate, n);
    if (cuota > Decimal.zero) {
      setState(() => c['cuota']!.text = cuota.toStringAsFixed(2));
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final saldoActual = _bps('saldo');
    final saldoInicial = _bps('saldoInicial');
    final saldoCapital = _bps('saldoCapital');
    if (_mode == LoanStartMode.saldoActual && saldoActual <= 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'Ingresa el saldo de capital al corte.',
              'Enter the principal balance at the cutoff.',
            ),
          ),
        ),
      );
      return;
    }
    if (_mode == LoanStartMode.originacion &&
        (saldoInicial <= 0 || saldoCapital <= 0)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'Ingresa el saldo inicial y el saldo a capital.',
              'Enter the initial balance and the principal balance.',
            ),
          ),
        ),
      );
      return;
    }
    final corte = _parseDate(c['corte']!.text, DateTime.now());
    final emision = _mode == LoanStartMode.saldoActual ? corte : DateTime.now();
    final vencimiento = _mode == LoanStartMode.saldoActual
        ? _parseDate(
            c['culminacion']!.text,
            DateTime(corte.year + 5, corte.month, corte.day),
          )
        : _parseDate(
            c['vencimiento']!.text,
            DateTime(emision.year + 5, emision.month, emision.day),
          );
    if (!vencimiento.isAfter(emision)) {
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
    final diaPago = _mode == LoanStartMode.saldoActual
        ? _diaPagoVal
        : vencimiento.day;
    final plazoMeses = _plazoMeses(corte, vencimiento);
    final loan = Loan(
      nombre: c['nombre']!.text.trim().isEmpty
          ? 'Préstamo'
          : c['nombre']!.text.trim(),
      banco: c['banco']!.text.trim().isEmpty ? null : c['banco']!.text.trim(),
      tipo: _tipo,
      modoInicio: _mode,
      principalBps: _mode == LoanStartMode.saldoActual
          ? saldoActual
          : saldoCapital,
      montoOriginalBps: _mode == LoanStartMode.originacion
          ? saldoCapital
          : null,
      fechaCorte: _mode == LoanStartMode.saldoActual ? corte : null,
      saldoActualBps: _mode == LoanStartMode.saldoActual ? saldoActual : null,
      saldoInicialBps: _mode == LoanStartMode.saldoActual
          ? saldoActual
          : saldoInicial,
      fechaProximoPago: _mode == LoanStartMode.saldoActual
          ? _parseDate(
              c['proximo']!.text,
              DateTime(corte.year, corte.month + 1, corte.day),
            )
          : null,
      diaPago: diaPago,
      baseAnual: _base,
      convencion: _conv,
      modo: ModoPrestamo.calc,
      tasaActualBps: _rate('tasa'),
      cuotaActualBps: _bps('cuota'),
      seguroActualBps: _bps('seguro'),
      comisionActualBps: _bps('comision'),
      feciActualBps: _rate('feci'),
      plazoRestanteMeses: _mode == LoanStartMode.saldoActual && plazoMeses > 0
          ? plazoMeses
          : null,
      fechaCulminacion: vencimiento,
      fechaVencimiento: vencimiento,
    );
    loan.fechaEmision = emision;
    final loanRepo = await ref.read(loanRepoProvider.future);
    final condRepo = await ref.read(conditionSegmentRepoProvider.future);
    final id = await loanRepo.insert(loan);
    final seg = ConditionSegment(
      loanId: id,
      fechaInicio: _mode == LoanStartMode.saldoActual ? corte : emision,
      tasaBps: _rate('tasa'),
      cuotaBps: _bps('cuota'),
      seguroBps: _bps('seguro'),
      comisionBps: _bps('comision'),
      feciBps: _rate('feci'),
    );
    await condRepo.insert(seg);

    // Optional collateral — only when the user entered a purchase value.
    final precio = _bps('precio');
    if (_isCollateralType && precio > 0) {
      final mercado = _bps('mercado');
      final collateral = LoanCollateral(
        loanId: id,
        tipoGarantia: _tipo == LoanType.autoNuevo || _tipo == LoanType.autoUsado
            ? CollateralType.vehiculo
            : CollateralType.inmueble,
        descripcion: c['nombre']!.text.trim(),
        valorCompraBps: precio,
        valorMercadoActualBps: mercado > 0 ? mercado : precio,
      );
      final colRepo = await ref.read(loanCollateralRepoProvider.future);
      await colRepo.upsert(collateral);
      final vMercado = collateral.valorMercadoActualBps;
      if (vMercado > 0) {
        final valRepo = await ref.read(loanValuationRepoProvider.future);
        await valRepo.insert(
          LoanValuation(
            loanId: id,
            valorBps: vMercado,
            fuente: ValuationSource.mercado,
          ),
        );
      }
    }

    ref.invalidate(loansListProvider);
    ref.invalidate(loansDebtProvider);
    ref.invalidate(loanDetailProvider(id));
    if (!mounted) return;
    context.pop();
  }

  Widget _field(String k, String label, {String? suffix, bool number = true}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          key: ValueKey('wizard_$k'),
          controller: c[k],
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            suffixText: suffix,
            isDense: true,
          ),
        ),
      );

  Widget _dateField(String k, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      key: ValueKey('wizard_$k'),
      controller: c[k],
      readOnly: true,
      onTap: () => _pickDate(k),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        suffixIcon: const Icon(Icons.calendar_today, size: 18),
      ),
    ),
  );

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 6),
    child: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c0 = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Nuevo préstamo', 'New loan'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<LoanType>(
            key: const ValueKey('wizard_type'),
            value: _tipo,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: tr(context, 'Tipo', 'Type'),
              isDense: true,
            ),
            items: [
              for (final t in LoanType.values)
                DropdownMenuItem(
                  value: t,
                  child: Text(loanTypeLabel(context, t)),
                ),
            ],
            onChanged: (v) => setState(() => _tipo = v!),
          ),
          const SizedBox(height: 10),
          _field('nombre', 'Nombre del préstamo', number: false),
          _field('banco', 'Banco / entidad (opcional)', number: false),
          _section(tr(context, '¿Cómo empiezas?', 'Starting point')),
          SegmentedButton<LoanStartMode>(
            segments: [
              ButtonSegment(
                value: LoanStartMode.saldoActual,
                label: Text(
                  tr(
                    context,
                    'Ya tengo el préstamo',
                    'I already have the loan',
                  ),
                ),
              ),
              ButtonSegment(
                value: LoanStartMode.originacion,
                label: Text(
                  tr(context, 'Desde originación', 'From origination'),
                ),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (v) => setState(() => _mode = v.first),
          ),
          const SizedBox(height: 12),
          if (_mode == LoanStartMode.saldoActual) ...[
            _field('saldo', 'Saldo de capital al corte', suffix: 'USD'),
            _dateField('corte', 'Fecha de corte'),
            _dateField('proximo', 'Próximo pago'),
            DayOfMonthField(
              value: _diaPagoVal,
              onChanged: (d) => setState(() => _diaPagoVal = d),
            ),
            _dateField('culminacion', 'Fecha de culminación'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _field('tasa', 'Tasa anual', suffix: '%')),
                const SizedBox(width: 8),
                Expanded(
                  child: _field('cuota', 'Cuota mensual', suffix: 'USD'),
                ),
              ],
            ),
          ] else ...[
            _field('saldoInicial', 'Saldo inicial', suffix: 'USD'),
            _field('saldoCapital', 'Saldo a capital', suffix: 'USD'),
            _dateField('vencimiento', 'Fecha de vencimiento'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _field('tasa', 'Tasa de interés', suffix: '%')),
                const SizedBox(width: 8),
                Expanded(child: _field('cuota', 'Mensualidad', suffix: 'USD')),
              ],
            ),
            InputDecorator(
              decoration: InputDecoration(
                labelText: tr(
                  context,
                  'Frecuencia de pago',
                  'Payment frequency',
                ),
                isDense: true,
              ),
              child: Text(tr(context, 'Mensual', 'Monthly')),
            ),
          ],
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('wizardCalcCuota'),
              onPressed: _fillCuota,
              icon: const Icon(Icons.calculate_outlined, size: 18),
              label: Text(tr(context, 'Calcular cuota', 'Calculate payment')),
            ),
          ),
          const SizedBox(height: 4),
          ExpansionTile(
            key: const ValueKey('wizardAdvanced'),
            tilePadding: EdgeInsets.zero,
            title: Text(
              tr(
                context,
                'Opciones avanzadas (opcional)',
                'Advanced options (optional)',
              ),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            childrenPadding: const EdgeInsets.only(top: 4),
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      key: const ValueKey('wizard_base'),
                      value: _base,
                      decoration: const InputDecoration(
                        labelText: 'Base anual',
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 360, child: Text('360')),
                        DropdownMenuItem(value: 365, child: Text('365')),
                      ],
                      onChanged: (v) => setState(() => _base = v!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<Convencion>(
                      key: const ValueKey('wizard_conv'),
                      value: _conv,
                      decoration: InputDecoration(
                        labelText: tr(context, 'Convención', 'Convention'),
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: Convencion.conv30360,
                          child: Text('30/360'),
                        ),
                        DropdownMenuItem(
                          value: Convencion.actual360,
                          child: Text(
                            tr(context, 'Días reales / 360', 'Actual / 360'),
                          ),
                        ),
                        DropdownMenuItem(
                          value: Convencion.actual365,
                          child: Text(
                            tr(context, 'Días reales / 365', 'Actual / 365'),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _conv = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _field('feci', 'FECI anual', suffix: '%'),
              Row(
                children: [
                  Expanded(
                    child: _field('seguro', 'Seguro / mes', suffix: 'USD'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field('comision', 'Comisión / mes', suffix: 'USD'),
                  ),
                ],
              ),
              if (_isCollateralType) ...[
                _section(
                  tr(
                    context,
                    'Garantía (opcional, para análisis de venta)',
                    'Collateral (optional, for sale analysis)',
                  ),
                ),
                _field('precio', 'Valor de compra del activo', suffix: 'USD'),
                _field('mercado', 'Valor de mercado actual', suffix: 'USD'),
              ],
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('loanWizardSave'),
            onPressed: _save,
            child: Text(tr(context, 'Guardar préstamo', 'Save loan')),
          ),
          const SizedBox(height: 8),
          Text(
            'El plan se proyecta desde hoy en modo saldo actual, sin reconstruir el pasado.',
            style: TextStyle(fontSize: 11, color: c0.textSecondary),
          ),
        ],
      ),
    );
  }
}
