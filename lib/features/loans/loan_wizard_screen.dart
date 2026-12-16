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

class LoanWizardScreen extends ConsumerStatefulWidget {
  const LoanWizardScreen({super.key});

  @override
  ConsumerState<LoanWizardScreen> createState() => _LoanWizardScreenState();
}

class _LoanWizardScreenState extends ConsumerState<LoanWizardScreen> {
  int _step = 0;
  LoanType _tipo = LoanType.hipotecarioVivienda;
  LoanStartMode _mode = LoanStartMode.saldoActual;
  int _base = 360;
  Convencion _conv = Convencion.conv30360;

  late final Map<String, TextEditingController> c = {
    'nombre': TextEditingController(text: 'Préstamo'),
    'banco': TextEditingController(),
    'monto': TextEditingController(),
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
    'plazo': TextEditingController(),
    'precio': TextEditingController(),
    'avaluo': TextEditingController(),
    'mercado': TextEditingController(),
    'abono': TextEditingController(),
    'descuento': TextEditingController(),
    'voucher': TextEditingController(),
    'gastos': TextEditingController(),
    'comisionBanco': TextEditingController(),
    'otros': TextEditingController(),
    'direccion': TextEditingController(),
    'marca': TextEditingController(),
    'modelo': TextEditingController(),
    'anio': TextEditingController(),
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

  bool get _hasCollateral =>
      _tipo == LoanType.hipotecarioVivienda ||
      _tipo == LoanType.hipotecarioInversion ||
      _tipo == LoanType.autoNuevo ||
      _tipo == LoanType.autoUsado;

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
    if (_hasCollateral && _bps('precio') <= 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'Ingresa el valor de compra del activo.',
              'Enter the asset purchase value.',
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
        ? (int.tryParse(c['diaPago']!.text) ?? 1)
        : vencimiento.day;
    final plazoMeses =
        (vencimiento.year - corte.year) * 12 + vencimiento.month - corte.month;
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

    if (_hasCollateral) {
      final collateral = LoanCollateral(
        loanId: id,
        tipoGarantia: _tipo == LoanType.autoNuevo || _tipo == LoanType.autoUsado
            ? CollateralType.vehiculo
            : CollateralType.inmueble,
        descripcion: c['nombre']!.text.trim(),
        direccion: c['direccion']!.text.trim().isEmpty
            ? null
            : c['direccion']!.text.trim(),
        valorCompraBps: _bps('precio'),
        avaluoBancoBps: _amount('avaluo') > Decimal.zero
            ? _bps('avaluo')
            : null,
        valorMercadoActualBps: _amount('mercado') > Decimal.zero
            ? _bps('mercado')
            : _bps('precio'),
        abonoInicialBps: _amount('abono') > Decimal.zero ? _bps('abono') : null,
        descuentoPromotorBps: _amount('descuento') > Decimal.zero
            ? _bps('descuento')
            : null,
        voucherBps: _amount('voucher') > Decimal.zero ? _bps('voucher') : null,
        gastosCierreBps: _amount('gastos') > Decimal.zero
            ? _bps('gastos')
            : null,
        comisionBancariaBps: _amount('comisionBanco') > Decimal.zero
            ? _bps('comisionBanco')
            : null,
        otrosGastosBps: _amount('otros') > Decimal.zero ? _bps('otros') : null,
        marca: c['marca']!.text.trim().isEmpty ? null : c['marca']!.text.trim(),
        modelo: c['modelo']!.text.trim().isEmpty
            ? null
            : c['modelo']!.text.trim(),
        anio: int.tryParse(c['anio']!.text),
      );
      final colRepo = await ref.read(loanCollateralRepoProvider.future);
      await colRepo.upsert(collateral);
      if (collateral.valorMercadoActualBps > 0) {
        final valRepo = await ref.read(loanValuationRepoProvider.future);
        await valRepo.insert(
          LoanValuation(
            loanId: id,
            valorBps: collateral.valorMercadoActualBps,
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

  Widget _frequencyField() => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: tr(context, 'Frecuencia de pago', 'Payment frequency'),
        isDense: true,
      ),
      child: Text(tr(context, 'Mensual', 'Monthly')),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c0 = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Nuevo préstamo', 'New loan'))),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          final last = _hasCollateral ? 3 : 2;
          if (_step < last) {
            setState(() => _step++);
          } else {
            _save();
          }
        },
        onStepCancel: () {
          if (_step > 0) setState(() => _step--);
        },
        controlsBuilder: (context, details) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: [
              FilledButton(
                key: const ValueKey('loanWizardContinue'),
                onPressed: details.onStepContinue,
                child: Text(
                  _step >= (_hasCollateral ? 3 : 2)
                      ? 'Guardar préstamo'
                      : 'Continuar',
                ),
              ),
              const SizedBox(width: 8),
              if (_step > 0)
                TextButton(
                  onPressed: details.onStepCancel,
                  child: Text(tr(context, 'Atrás', 'Back')),
                ),
            ],
          ),
        ),
        steps: [
          Step(
            title: Text(tr(context, 'Tipo de préstamo', 'Loan type')),
            isActive: _step >= 0,
            content: Column(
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
                const SizedBox(height: 8),
                _field('nombre', 'Nombre del préstamo', number: false),
                _field('banco', 'Banco / entidad (opcional)', number: false),
              ],
            ),
          ),
          Step(
            title: Text(tr(context, 'Modo de inicio', 'Starting mode')),
            isActive: _step >= 1,
            content: Column(
              children: [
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
                const SizedBox(height: 10),
                if (_mode == LoanStartMode.saldoActual) ...[
                  _field('saldo', 'Saldo de capital al corte', suffix: 'USD'),
                  _field('corte', 'Fecha de corte (AAAA-MM-DD)', number: false),
                  _field('proximo', 'Próximo pago (AAAA-MM-DD)', number: false),
                  _field(
                    'culminacion',
                    'Fecha de culminación (AAAA-MM-DD)',
                    number: false,
                  ),
                ] else ...[
                  _field('saldoInicial', 'Saldo inicial', suffix: 'USD'),
                  _field('saldoCapital', 'Saldo a capital', suffix: 'USD'),
                  _field('cuota', 'Mensualidad', suffix: 'USD'),
                  _field('tasa', 'Tasa de interés', suffix: '%'),
                  _frequencyField(),
                  _field(
                    'vencimiento',
                    'Fecha de vencimiento (AAAA-MM-DD)',
                    number: false,
                  ),
                  _field('feci', 'FECI anual', suffix: '%'),
                  Row(
                    children: [
                      Expanded(
                        child: _field('seguro', 'Seguro / mes', suffix: 'USD'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field(
                          'comision',
                          'Comisión / mes',
                          suffix: 'USD',
                        ),
                      ),
                    ],
                  ),
                ],
                if (_mode == LoanStartMode.saldoActual) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _field('tasa', 'Tasa anual', suffix: '%'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field('cuota', 'Cuota mensual', suffix: 'USD'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _field('seguro', 'Seguro / mes', suffix: 'USD'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field(
                          'comision',
                          'Comisión / mes',
                          suffix: 'USD',
                        ),
                      ),
                    ],
                  ),
                  _field('feci', 'FECI anual', suffix: '%'),
                ],
              ],
            ),
          ),
          Step(
            title: Text(
              tr(context, 'Convención y revisión', 'Convention and review'),
            ),
            isActive: _step >= 2,
            content: Column(
              children: [
                DropdownButtonFormField<int>(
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
                const SizedBox(height: 8),
                DropdownButtonFormField<Convencion>(
                  key: const ValueKey('wizard_conv'),
                  value: _conv,
                  decoration: InputDecoration(
                    labelText: tr(context, 'Convención', 'Convention'),
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: Convencion.conv30360,
                      child: Text('30/360'),
                    ),
                    DropdownMenuItem(
                      value: Convencion.actual360,
                      child: Text(
                        tr(context, 'Días reales / 360', 'Actual days / 360'),
                      ),
                    ),
                    DropdownMenuItem(
                      value: Convencion.actual365,
                      child: Text(
                        tr(context, 'Días reales / 365', 'Actual days / 365'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _conv = v!),
                ),
                const SizedBox(height: 10),
                Text(
                  'El plan se proyecta desde hoy en modo saldo actual, sin reconstruir el pasado.',
                  style: TextStyle(fontSize: 11, color: c0.textSecondary),
                ),
              ],
            ),
          ),
          if (_hasCollateral)
            Step(
              title: Text(
                tr(context, 'Valor y garantía', 'Value and collateral'),
              ),
              isActive: _step >= 3,
              content: Column(
                children: [
                  _field(
                    'precio',
                    'Valor de compra del activo (estimado)',
                    suffix: 'USD',
                  ),
                  _field(
                    'mercado',
                    'Valor de mercado actual (opcional, estimado)',
                    suffix: 'USD',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
