import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/retirement_profile.dart';
import '../../data/models/retirement_scenario.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../../data/services/retirement_calculator.dart';
import '../../data/services/saldo_calculator.dart';
import '../../shared/widgets/main_nav_bar.dart';
import 'retirement_providers.dart';
import 'widgets/retirement_widgets.dart';
import '../../core/utils/i18n_lite.dart';

class RetirementScreen extends ConsumerStatefulWidget {
  const RetirementScreen({super.key});

  @override
  ConsumerState<RetirementScreen> createState() => _RetirementScreenState();
}

class _RetirementScreenState extends ConsumerState<RetirementScreen> {
  late final Map<String, TextEditingController> _c;
  RetirementProfile? _profile;
  RetirementResult? _result;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _c = {
      'edadActual': TextEditingController(text: '35'),
      'edadRetiro': TextEditingController(text: '65'),
      'ingreso': TextEditingController(text: '2500.00'),
      'ahorro': TextEditingController(text: '15000.00'),
      'aporte': TextEditingController(text: '400.00'),
      'rendimiento': TextEditingController(text: '6.50'),
      'comision': TextEditingController(text: '1.00'),
      'inflacion': TextEditingController(text: '2.50'),
      'deseado': TextEditingController(text: '1750.00'),
      'tasaRetiro': TextEditingController(text: '4.00'),
    };
    _load();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _moneyText(int bps) =>
      DecimalUtils.fromBps(bps).toDouble().toStringAsFixed(2);
  String _rateText(int bps) => (bps / 100).toStringAsFixed(2);

  void _setFromProfile(RetirementProfile p) {
    _c['edadActual']!.text = '${p.edadActual}';
    _c['edadRetiro']!.text = '${p.edadRetiro}';
    _c['ingreso']!.text = _moneyText(p.ingresoMensualBps);
    _c['ahorro']!.text = _moneyText(p.ahorroActualBps);
    _c['aporte']!.text = _moneyText(p.aporteMensualBps);
    _c['rendimiento']!.text = _rateText(p.rendimientoBps);
    _c['comision']!.text = _rateText(p.comisionBps);
    _c['inflacion']!.text = _rateText(p.inflacionBps);
    _c['deseado']!.text = _moneyText(p.ingresoDeseadoBps);
    _c['tasaRetiro']!.text = _rateText(p.tasaRetiroBps);
  }

  RetirementProfile _profileFromForm() {
    final base = _profile ?? RetirementProfile();
    int amount(String k) {
      final d = DecimalUtils.tryParse(_c[k]!.text) ?? Decimal.zero;
      return DecimalUtils.toBps(d);
    }

    int rate(String k) {
      final d = DecimalUtils.tryParse(_c[k]!.text) ?? Decimal.zero;
      return (d * Decimal.fromInt(100)).round().toBigInt().toInt();
    }

    return base
      ..edadActual = int.tryParse(_c['edadActual']!.text) ?? 35
      ..edadRetiro = int.tryParse(_c['edadRetiro']!.text) ?? 65
      ..ingresoMensualBps = amount('ingreso')
      ..ahorroActualBps = amount('ahorro')
      ..aporteMensualBps = amount('aporte')
      ..rendimientoBps = rate('rendimiento')
      ..comisionBps = rate('comision')
      ..inflacionBps = rate('inflacion')
      ..ingresoDeseadoBps = amount('deseado')
      ..tasaRetiroBps = rate('tasaRetiro');
  }

  Future<void> _load() async {
    final repo = await ref.read(retirementProfileRepoProvider.future);
    var p = await repo.getActive();
    p ??= RetirementProfile(
      nombre: 'Mi plan',
      edadActual: 35,
      edadRetiro: 65,
      ingresoMensualBps: 2500 * 10000,
      ahorroActualBps: 15000 * 10000,
      aporteMensualBps: 400 * 10000,
      rendimientoBps: 650,
      comisionBps: 100,
      inflacionBps: 250,
      ingresoDeseadoBps: 1750 * 10000,
      tasaRetiroBps: 400,
    );
    _profile = p;
    _setFromProfile(p);
    final inputs = inputsFromProfile(p);
    final result = RetirementCalculator.calculate(inputs);
    if (!mounted) return;
    setState(() {
      _result = result;
      _loading = false;
    });
  }

  Future<void> _compute({bool save = true}) async {
    final p = _profileFromForm();
    final result = RetirementCalculator.calculate(inputsFromProfile(p));
    if (save) {
      final repo = await ref.read(retirementProfileRepoProvider.future);
      final newId = await repo.save(p);
      p.id = newId;
      final scenarioRepo =
          await ref.read(retirementScenarioRepoProvider.future);
      if (result.valid) {
        await scenarioRepo.saveAll(
          p.id,
          [
            for (final s in result.escenarios)
              RetirementScenario(
                profileId: p.id,
                nombre: s.nombre,
                rendimientoBps: s.rendimientoBps,
                capitalProyectadoBps: DecimalUtils.toBps(s.capitalProyectado),
                capitalNecesarioBps:
                    DecimalUtils.toBps(result.capitalNecesario),
                brechaBps: DecimalUtils.toBps(s.brecha),
                aporteRequeridoBps: DecimalUtils.toBps(s.aporteRequerido),
                ingresoEstimadoBps: DecimalUtils.toBps(s.ingresoEstimado),
                replacementBps: DecimalUtils.toBps(s.replacement),
                readiness: s.readiness,
              ),
          ],
        );
      }
      _profile = p;
      ref.invalidate(retirementProfileProvider);
      ref.invalidate(retirementResultProvider);
      ref.invalidate(dashboardProvider);
    }
    if (!mounted) return;
    setState(() => _result = result);
  }

  Future<void> _prefillFromNoova() async {
    final txnRepo = await ref.read(transactionRepoProvider.future);
    final all = await txnRepo.getAll();
    final now = DateTime.now();
    var income = Decimal.zero;
    var expense = Decimal.zero;
    var months = 0;
    for (var i = 0; i < 3; i++) {
      final d = DateTime(now.year, now.month - i, 1);
      final start = QuincenaUtils.monthStart(d);
      final end = QuincenaUtils.monthEnd(d);
      income += SaldoCalculator.ingresos(all, start, end);
      expense += SaldoCalculator.gastos(all, start, end);
      months++;
    }
    if (months == 0) return;
    final avgIncome = (income / Decimal.fromInt(months))
        .toDecimal(scaleOnInfinitePrecision: 2);
    final avgExpense = (expense / Decimal.fromInt(months))
        .toDecimal(scaleOnInfinitePrecision: 2);
    _c['ingreso']!.text = avgIncome.toStringAsFixed(2);
    _c['deseado']!.text = avgExpense.toStringAsFixed(2);
    await _compute();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final r = _result;
    final inputs = inputsFromProfile(_profileFromForm());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Retiro'),
        actions: [
          IconButton(
            tooltip: 'Comparar productos',
            icon: const Icon(Icons.compare_arrows),
            onPressed: () => context.push('/retirement/products'),
          ),
          IconButton(
            tooltip: 'Productos contratados',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => context.push('/retirement/holdings'),
          ),
          IconButton(
            tooltip: tr(context, 'Educación financiera', 'Financial education'),
            icon: const Icon(Icons.school_outlined),
            onPressed: () => context.push('/retirement/education'),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/retirement'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          _formCard(context),
          if (r == null || !r.valid)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                r?.error ?? 'Completa los datos para calcular.',
                style: TextStyle(color: c.warning),
              ),
            )
          else ...[
            ReadinessGauge(readiness: r.readiness),
            _kpiGrid(context, r),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Text(
                      tr(context, 'Proyección por escenario',
                          'Projection by scenario'),
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 6),
                  const InfoTooltip(
                      'Tres escenarios de rendimiento nominal: conservador 4.5%, base tu tasa y optimista 8.5%.'),
                ],
              ),
            ),
            ScenarioFanChart(inputs: inputs, target: r.capitalNecesario),
            _waitCard(context, r),
            _legend(context),
          ],
          _holdingsEntry(context),
        ],
      ),
    );
  }

  Widget _holdingsEntry(BuildContext context) {
    final holdings = ref.watch(retirementHoldingsProvider).maybeWhen(
          data: (v) => v,
          orElse: () => const [],
        );
    final c = context.app.colors;
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        key: const ValueKey('ret_holdings_entry'),
        leading: Icon(Icons.inventory_2_outlined, color: c.primary),
        title: const Text('Productos contratados'),
        subtitle: Text(
            holdings.isEmpty
                ? 'Marca un producto en el comparador y registra su saldo aquí.'
                : '${holdings.length} producto(s) en seguimiento',
            style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/retirement/holdings'),
      ),
    );
  }

  Widget _formCard(BuildContext context) {
    final c = context.app.colors;
    Widget field(String key, String label, {String? suffix, String? tip}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          key: ValueKey('ret_$key'),
          controller: _c[key],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            suffixText: suffix,
            suffixIcon: tip == null ? null : InfoTooltip(tip, size: 15),
            isDense: true,
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Tus supuestos',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
                TextButton.icon(
                  key: const ValueKey('ret_prefill'),
                  onPressed: _prefillFromNoova,
                  icon: const Icon(Icons.download_outlined, size: 16),
                  label: Text(tr(context, 'Usar mis datos', 'Use my data')),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(child: field('edadActual', 'Edad actual')),
                const SizedBox(width: 8),
                Expanded(child: field('edadRetiro', 'Edad de retiro')),
              ],
            ),
            Row(
              children: [
                Expanded(
                    child: field('ingreso', 'Ingreso mensual', suffix: 'USD')),
                const SizedBox(width: 8),
                Expanded(
                    child: field('deseado', 'Ingreso deseado', suffix: 'USD')),
              ],
            ),
            Row(
              children: [
                Expanded(
                    child: field('ahorro', 'Ahorro actual', suffix: 'USD')),
                const SizedBox(width: 8),
                Expanded(
                    child: field('aporte', 'Aporte mensual', suffix: 'USD')),
              ],
            ),
            Row(
              children: [
                Expanded(
                    child: field('rendimiento', 'Rendimiento',
                        suffix: '%',
                        tip:
                            'Tasa nominal anual antes de comisión e inflación.')),
                const SizedBox(width: 8),
                Expanded(
                    child: field('comision', 'Comisión',
                        suffix: '%',
                        tip: 'Se resta del rendimiento cada año.')),
              ],
            ),
            Row(
              children: [
                Expanded(
                    child: field('inflacion', 'Inflación',
                        suffix: '%',
                        tip:
                            'Se descuenta para expresar todo en dólares de hoy.')),
                const SizedBox(width: 8),
                Expanded(
                    child: field('tasaRetiro', 'Tasa de retiro',
                        suffix: '%',
                        tip:
                            'Porcentaje del capital que retirarás cada año (regla del 4% = 400 pb).')),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('ret_compute'),
                onPressed: () => _compute(),
                icon: const Icon(Icons.calculate_outlined),
                label: Text(
                    tr(context, 'Guardar y calcular', 'Save and calculate')),
              ),
            ),
            const SizedBox(height: 4),
            Text(
                tr(context, 'Todo se calcula y guarda en tu dispositivo.',
                    'Everything is calculated and stored on your device.'),
                style: TextStyle(fontSize: 11, color: c.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _kpiGrid(BuildContext context, RetirementResult r) {
    final c = context.app.colors;
    final cards = [
      RetirementKpiCard(
          label: 'Capital proyectado',
          icon: Icons.savings_outlined,
          value: MoneyFormat.format(r.capitalProyectado),
          tooltip: tr(
              context,
              'Valor futuro estimado con tus aportes y rendimiento real.',
              'Estimated future value with your contributions and real return.')),
      RetirementKpiCard(
          label: tr(
              context, 'Ingreso mensual estimado', 'Estimated monthly income'),
          icon: Icons.payments_outlined,
          value: MoneyFormat.format(r.ingresoEstimado),
          tooltip: tr(context, 'Capital proyectado × tasa de retiro ÷ 12.',
              'Projected capital × withdrawal rate ÷ 12.')),
      RetirementKpiCard(
          label: tr(context, 'Tasa de reemplazo', 'Replacement rate'),
          icon: Icons.percent,
          value: '${r.replacement.toStringAsFixed(2)}%',
          tooltip: tr(context, 'Ingreso estimado como % de tu ingreso actual.',
              'Estimated income as % of your current income.')),
      RetirementKpiCard(
          label: 'Brecha vs objetivo',
          icon: Icons.flag_outlined,
          value: MoneyFormat.format(r.brecha),
          valueColor: r.brecha > Decimal.zero ? c.expense : c.success,
          tooltip: 'Capital necesario menos capital proyectado.'),
      RetirementKpiCard(
          label: 'Aporte necesario',
          icon: Icons.trending_up,
          value: MoneyFormat.format(r.aporteRequerido),
          tooltip: tr(
              context,
              'Aporte mensual adicional para cerrar la brecha.',
              'Extra monthly contribution to close the gap.')),
      RetirementKpiCard(
          label: tr(context, 'Ahorro fiscal PJP', 'PJP tax savings'),
          icon: Icons.receipt_long_outlined,
          value: MoneyFormat.format(r.ahorroFiscal),
          valueColor: c.success,
          tooltip: tr(
              context,
              'Estimado anual: deducción PJP × tu tasa marginal (10% del ingreso, tope US\$15,000).',
              'Annual estimate: PJP deduction × your marginal rate (10% of income, cap US\$15,000).')),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: LayoutBuilder(builder: (context, constraints) {
        final w = (constraints.maxWidth - 16) / 2;
        return Wrap(
          children: [
            for (final card in cards) SizedBox(width: w, child: card),
          ],
        );
      }),
    );
  }

  Widget _waitCard(BuildContext context, RetirementResult r) {
    final c = context.app.colors;
    if (r.requiredIfWait5 == null) return const SizedBox.shrink();
    final delta = r.requiredIfWait5! - r.aporteRequerido;
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(
                  tr(context, 'Costo de esperar 5 años',
                      'Cost of waiting 5 years'),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              SizedBox(width: 6),
              InfoTooltip(
                  'Si empiezas 5 años después, necesitas aportar más al mes para la misma meta.'),
            ]),
            const SizedBox(height: 6),
            Text(
                'Aporte requerido si esperas: ${MoneyFormat.format(r.requiredIfWait5!)}',
                style: TextStyle(fontSize: 13, color: c.textSecondary)),
            Text(
                tr(context, 'Diferencia: +${MoneyFormat.format(delta)} al mes',
                    'Difference: +${MoneyFormat.format(delta)} per month'),
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: c.warning)),
          ],
        ),
      ),
    );
  }

  Widget _legend(BuildContext context) {
    final c = context.app.colors;
    Widget dot(Color color, String label) =>
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
        ]);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Wrap(spacing: 12, children: [
        dot(c.expense, 'Conservador 4.5%'),
        dot(c.primary, 'Base'),
        dot(c.success, 'Optimista 8.5%'),
      ]),
    );
  }
}
