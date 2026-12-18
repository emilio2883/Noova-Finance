import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import 'package:noova_finance/theme/app_colors.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/savings_goal.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/services/budget_suggestion_engine.dart';
import '../../data/services/saldo_calculator.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../goals/goals_providers.dart';

/// Estrategia de presupuesto: 50/30/20 + Base cero.
///
/// El ingreso base se calcula automáticamente desde Consumo:
/// Ingreso bruto + Otros ingresos − Impuestos y deducciones = Ingreso neto.
/// La estrategia puede definirse por quincena o por mes y cada categoría se
/// muestra una sola vez (consumo real del período + bucket + presupuesto).
class BudgetStrategyScreen extends ConsumerStatefulWidget {
  const BudgetStrategyScreen({super.key});

  @override
  ConsumerState<BudgetStrategyScreen> createState() =>
      _BudgetStrategyScreenState();
}

class _BudgetStrategyScreenState extends ConsumerState<BudgetStrategyScreen> {
  String _t(String es, String en) =>
      Localizations.localeOf(context).languageCode == 'en' ? en : es;

  bool _loading = true;
  BudgetPeriod _period = BudgetPeriod.mes;
  List<Budget> _budgets = const [];
  List<Category> _cats = const [];
  List<Transaction> _txns = const [];
  int _grossBps = 0;
  int _otherBps = 0;
  int _deductionsBps = 0;
  int _netBps = 0;
  int _savingsBps = 0;
  final Map<int, int> _actualBps = {};
  final Map<int, TextEditingController> _amounts = {};
  final Map<int, String> _buckets = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _amounts.values) {
      c.dispose();
    }
    super.dispose();
  }

  (DateTime, DateTime) get _range {
    final now = DateTime.now();
    return _period == BudgetPeriod.quincena
        ? (QuincenaUtils.quincenaStart(now), QuincenaUtils.quincenaEnd(now))
        : (QuincenaUtils.monthStart(now), QuincenaUtils.monthEnd(now));
  }

  Future<void> _load() async {
    final budgetRepo = await ref.read(budgetRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final txnRepo = await ref.read(transactionRepoProvider.future);
    final budgets = await budgetRepo.getActive();
    final allCats = await catRepo.getAll();
    final cats = <int, Category>{
      for (final c in allCats)
        if (c.type == TransactionType.expense && !c.isGroup && c.isActive)
          c.id: c,
    }.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    final txns = await txnRepo.getAll();
    final range = _range;
    final byExpense = SaldoCalculator.gastosPorCategoria(
      txns,
      range.$1,
      range.$2,
    );
    final breakdown = _buildIncomeBreakdown(txns, allCats, range.$1, range.$2);
    final byCat = {for (final b in budgets) b.categoryId: b};
    for (final c in cats) {
      final b = byCat[c.id];
      final actual = DecimalUtils.toBps(byExpense[c.id] ?? Decimal.zero);
      _actualBps[c.id] = actual;
      final budgetText = b == null
          ? DecimalUtils.fromBps(actual).toStringAsFixed(2)
          : _periodAmountOf(b).toStringAsFixed(2);
      _amounts.putIfAbsent(c.id, () => TextEditingController()).text =
          budgetText;
      _buckets[c.id] = c.budgetBucket ?? 'none';
    }
    if (!mounted) return;
    setState(() {
      _budgets = budgets;
      _cats = cats;
      _txns = txns;
      _grossBps = breakdown.grossBps;
      _otherBps = breakdown.otherBps;
      _deductionsBps = breakdown.deductionsBps;
      _netBps = breakdown.netBps;
      _savingsBps = 0;
      _loading = false;
    });
  }

  double _periodAmountOf(Budget b) {
    final stored = b.amountPerQuincena.toDouble();
    if (b.period == _period) return stored;
    if (b.period == BudgetPeriod.quincena && _period == BudgetPeriod.mes) {
      return stored * 2;
    }
    if (b.period == BudgetPeriod.mes && _period == BudgetPeriod.quincena) {
      return stored / 2;
    }
    return stored;
  }

  _IncomeBreakdown _buildIncomeBreakdown(
    List<Transaction> txns,
    List<Category> cats,
    DateTime start,
    DateTime end,
  ) {
    final incomeByCat = SaldoCalculator.ingresosPorCategoria(txns, start, end);
    final expenseByCat = SaldoCalculator.gastosPorCategoria(txns, start, end);
    var gross = 0;
    var other = 0;
    for (final c in cats) {
      if (c.type != TransactionType.income) continue;
      final amount = DecimalUtils.toBps(incomeByCat[c.id] ?? Decimal.zero);
      if (amount <= 0) continue;
      if (_isGrossIncome(c.name)) {
        gross += amount;
      } else {
        other += amount;
      }
    }
    if (gross == 0 && other > 0) {
      gross = other;
      other = 0;
    }
    var deductions = 0;
    for (final c in cats) {
      if (c.type != TransactionType.expense) continue;
      if (!_isDeduction(c.name)) continue;
      var amount = DecimalUtils.toBps(expenseByCat[c.id] ?? Decimal.zero);
      for (final child in cats.where((x) => x.parentId == c.id)) {
        amount += DecimalUtils.toBps(expenseByCat[child.id] ?? Decimal.zero);
      }
      deductions += amount;
    }
    var net = gross + other - deductions;
    if (net < 0) net = 0;
    return _IncomeBreakdown(gross, other, deductions, net);
  }

  bool _isGrossIncome(String name) {
    final n = name.toLowerCase();
    return const [
      'salario',
      'sueldo',
      'bruto',
      'nomina',
      'nómina',
      'planilla',
    ].any(n.contains);
  }

  bool _isDeduction(String name) {
    final n = name.toLowerCase();
    return const [
      'impuesto',
      'deducci',
      'descuento',
      'seguridad social',
      'seguro social',
      'css',
      'isr',
    ].any(n.contains);
  }

  double _amt(int id) {
    final t = _amounts[id]?.text.trim() ?? '';
    if (t.isEmpty) return 0;
    return DecimalUtils.tryParse(t)?.toDouble() ?? 0;
  }

  double _totalAllocated() => _cats.fold(0.0, (a, c) => a + _amt(c.id));

  double _bucketTotal(String key) => _cats
      .where((c) => _buckets[c.id] == key)
      .fold(0.0, (a, c) => a + _amt(c.id));

  String _money(double v) =>
      MoneyFormat.format(Decimal.parse(v.toStringAsFixed(2)));

  String _moneyBps(int bps) => MoneyFormat.format(DecimalUtils.fromBps(bps));

  String _suggestionLabel(String id) => switch (id) {
    BudgetSuggestionEngine.realist => _t(
      'Realista (consumo actual)',
      'Realistic (current spending)',
    ),
    BudgetSuggestionEngine.rule503020 => _t('Regla 50/30/20', '50/30/20 rule'),
    _ => _t('Conservadora 60/25/15', 'Conservative 60/25/15'),
  };

  String _suggestionSummary(BudgetSuggestion s) {
    final totals = <String, int>{'nec': 0, 'gust': 0, 'ahorro': 0};
    s.monthlyAmountBps.forEach((id, bps) {
      final b = s.bucketByCategory[id] ?? 'none';
      totals[b] = (totals[b] ?? 0) + bps;
    });
    final base =
        '${_t('Nec', 'Needs')} ${_moneyBps(totals['nec']!)} · '
        '${_t('Gust', 'Wants')} ${_moneyBps(totals['gust']!)} · '
        '${_t('Ahorro', 'Savings')} ${_moneyBps(totals['ahorro']!)}';
    if (s.savingsTargetBps > 0) {
      return '$base · ${_t('Meta', 'Goal')} ${_moneyBps(s.savingsTargetBps)}';
    }
    return base;
  }

  Future<void> _openSuggestions() async {
    final range = _range;
    final suggestions = BudgetSuggestionEngine.suggest(
      categories: _cats,
      transactions: _txns,
      monthlyIncomeBps: _netBps,
      periodStart: range.$1,
      periodEnd: range.$2,
    );
    final chosen = await showModalBottomSheet<BudgetSuggestion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _t(
                'Estrategias automáticas sugeridas',
                'Suggested automatic strategies',
              ),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              _t(
                'Calculadas con tus categorías y el consumo registrado del período. Elige una y ajusta antes de guardar.',
                'Calculated from your categories and the period spending. Pick one and adjust before saving.',
              ),
              style: TextStyle(
                fontSize: 12,
                color: context.app.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            for (final s in suggestions)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  key: ValueKey('budgetSuggestion_${s.id}'),
                  title: Text(
                    _suggestionLabel(s.id),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    _suggestionSummary(s),
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: FilledButton(
                    onPressed: () => Navigator.pop(ctx, s),
                    child: Text(_t('Aplicar', 'Apply')),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _savingsBps = chosen.savingsTargetBps;
      for (final c in _cats) {
        _buckets[c.id] = chosen.bucketByCategory[c.id] ?? 'none';
        final bps = chosen.monthlyAmountBps[c.id] ?? 0;
        _amounts[c.id]?.text = bps > 0
            ? DecimalUtils.fromBps(bps).toStringAsFixed(2)
            : '';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _t(
            'Sugerencia aplicada. Ajusta los montos si lo necesitas.',
            'Suggestion applied. Adjust amounts if needed.',
          ),
        ),
      ),
    );
  }

  Future<void> _createSavingsGoal() async {
    if (_savingsBps <= 0) return;
    final nameCtrl = TextEditingController(
      text: _t('Ahorro sugerido', 'Suggested savings'),
    );
    final monthsCtrl = TextEditingController(text: '12');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t('Crear Meta de Ahorro', 'Create savings goal')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: _t('Nombre', 'Name')),
            ),
            const SizedBox(height: 8),
            Text(
              _t(
                'Aporte ${_period == BudgetPeriod.quincena ? 'quincenal' : 'mensual'}: ${_moneyBps(_savingsBps)}',
                '${_period == BudgetPeriod.quincena ? 'Fortnightly' : 'Monthly'} contribution: ${_moneyBps(_savingsBps)}',
              ),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: monthsCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _t('Períodos para la meta', 'Periods for the goal'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t('Cancelar', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t('Crear', 'Create')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final months = int.tryParse(monthsCtrl.text.trim()) ?? 12;
    final repo = await ref.read(savingsGoalRepoProvider.future);
    await repo.insert(
      SavingsGoal(
        name: nameCtrl.text.trim().isEmpty
            ? _t('Ahorro sugerido', 'Suggested savings')
            : nameCtrl.text.trim(),
        targetBps: _savingsBps * (months <= 0 ? 12 : months),
        periodMonths: months <= 0 ? 12 : months,
        isRecurring: true,
        period: _period == BudgetPeriod.quincena
            ? GoalPeriod.quincena
            : GoalPeriod.mes,
      ),
    );
    ref.invalidate(savingsGoalsProvider);
    ref.invalidate(dashboardProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t('Meta de Ahorro creada ✓', 'Savings goal created ✓'),
          ),
        ),
      );
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final total = _totalAllocated();
    final net = _netBps / 10000;
    if (net > 0 && total > net + 0.005) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Base cero: asignaste ${_money(total)} pero tu ingreso neto es ${_money(net)}. Reduce montos para no sobre-asignar.',
              'Zero-based: you allocated ${_money(total)} but your net income is ${_money(net)}. Reduce amounts to avoid over-allocation.',
            ),
          ),
        ),
      );
      return;
    }
    final catRepo = await ref.read(categoryRepoProvider.future);
    final budgetRepo = await ref.read(budgetRepoProvider.future);
    final existing = {for (final b in _budgets) b.categoryId: b};
    for (final c in _cats) {
      final bkt = _buckets[c.id];
      c.budgetBucket = (bkt == null || bkt == 'none') ? null : bkt;
      await catRepo.update(c);
      final amount = _amt(c.id);
      final b = existing[c.id];
      if (amount > 0) {
        if (b == null) {
          await budgetRepo.insert(
            Budget(
              categoryId: c.id,
              amountPerQuincenaBps: DecimalUtils.toBps(
                Decimal.parse(amount.toStringAsFixed(2)),
              ),
              period: _period,
              alertThreshold: 80,
            ),
          );
        } else {
          b
            ..amountPerQuincenaBps = DecimalUtils.toBps(
              Decimal.parse(amount.toStringAsFixed(2)),
            )
            ..period = _period
            ..isActive = true;
          await budgetRepo.update(b);
        }
      } else if (b != null) {
        await budgetRepo.deactivate(b);
      }
    }
    ref.invalidate(categoryRepoProvider);
    ref.invalidate(budgetRepoProvider);
    ref.invalidate(dashboardProvider);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(_t('Estrategia guardada ✓', 'Strategy saved ✓'))),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('Estrategia de presupuesto', 'Budget strategy')),
      ),
      bottomNavigationBar: const MainNavBar(location: '/budgets'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              children: [
                _periodSelector(context),
                const SizedBox(height: 8),
                _incomeCard(context),
                const SizedBox(height: 8),
                _summaryCard(context),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('budgetStrategySuggest'),
                  onPressed: _openSuggestions,
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: Text(
                    _t('Sugerir automáticamente', 'Suggest automatically'),
                  ),
                ),
                if (_savingsBps > 0) ...[
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.savings_outlined),
                      title: Text(
                        _t(
                          'Ahorro sugerido: ${_moneyBps(_savingsBps)} / ${_period == BudgetPeriod.quincena ? 'quincena' : 'mes'}',
                          'Suggested savings: ${_moneyBps(_savingsBps)} / ${_period == BudgetPeriod.quincena ? 'fortnight' : 'month'}',
                        ),
                      ),
                      subtitle: Text(
                        _t(
                          'Sin categoría de ahorro: conviértelo en Meta de Ahorro.',
                          'No savings category: turn it into a Savings Goal.',
                        ),
                      ),
                      trailing: FilledButton(
                        key: const ValueKey('budgetStrategyCreateGoal'),
                        onPressed: _createSavingsGoal,
                        child: Text(_t('Crear Meta', 'Create goal')),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  _t('Categorías del período', 'Period categories'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  _t(
                    'Cada categoría aparece una sola vez. Consumo es lo registrado; Presupuesto es el monto que guardarás para el período.',
                    'Each category appears once. Spending is what was recorded; Budget is the amount you will save for the period.',
                  ),
                  style: TextStyle(fontSize: 11, color: c.textSecondary),
                ),
                const SizedBox(height: 8),
                for (final cat in _cats) _catRow(context, cat),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('budgetStrategySave'),
                  onPressed: _save,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(_t('Guardar estrategia', 'Save strategy')),
                ),
              ],
            ),
    );
  }

  Widget _periodSelector(BuildContext context) {
    return SegmentedButton<BudgetPeriod>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: BudgetPeriod.quincena,
          label: Text(_t('Quincena actual', 'Current fortnight')),
        ),
        ButtonSegment(
          value: BudgetPeriod.mes,
          label: Text(_t('Mes actual', 'Current month')),
        ),
      ],
      selected: {_period},
      onSelectionChanged: (v) {
        setState(() {
          _period = v.first;
          _savingsBps = 0;
          _loading = true;
        });
        _load();
      },
    );
  }

  Widget _incomeCard(BuildContext context) {
    final c = context.app.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t(
                'Ingreso base neto (automático)',
                'Net base income (automatic)',
              ),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            _incomeRow(_t('Ingreso bruto', 'Gross income'), _grossBps, c),
            _incomeRow(_t('Otros ingresos', 'Other income'), _otherBps, c),
            _incomeRow(
              _t('Impuestos y deducciones', 'Taxes and deductions'),
              -_deductionsBps,
              c,
            ),
            const Divider(height: 14),
            _incomeRow(
              _t('Ingreso neto', 'Net income'),
              _netBps,
              c,
              bold: true,
            ),
            const SizedBox(height: 4),
            Text(
              _t(
                'Se calcula desde los ingresos y deducciones registrados en Consumo para este período.',
                'Calculated from income and deductions recorded in Spending for this period.',
              ),
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _incomeRow(String label, int bps, AppColors c, {bool bold = false}) {
    final negative = bps < 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          ),
          Text(
            '${negative ? '-' : ''}${_moneyBps(bps.abs())}',
            style: TextStyle(
              fontSize: bold ? 14 : 12,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: negative ? c.expense : c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(BuildContext context) {
    final c = context.app.colors;
    final total = _totalAllocated();
    final net = _netBps / 10000;
    final diff = net - total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t(
                'Distribución actual vs recomendada',
                'Current vs recommended distribution',
              ),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            _bar(
              _t('Necesidades', 'Needs'),
              0.5,
              _bucketTotal('nec'),
              c.primary,
            ),
            _bar(_t('Gustos', 'Wants'), 0.3, _bucketTotal('gust'), c.warning),
            _bar(
              _t('Ahorro', 'Savings'),
              0.2,
              _bucketTotal('ahorro'),
              c.success,
            ),
            const SizedBox(height: 4),
            Text(
              net <= 0
                  ? _t(
                      'Registra ingresos y deducciones del período para calcular la base.',
                      'Record period income and deductions to compute the base.',
                    )
                  : diff >= 0
                  ? '${_t('Asignado', 'Allocated')} ${_money(total)} / ${_money(net)} · ${_t('Sin asignar', 'Unassigned')} ${_money(diff)}'
                  : '${_t('Excedido en', 'Over by')} ${_money(-diff)}',
              style: TextStyle(
                fontSize: 12,
                color: diff < 0 ? c.danger : c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(String label, double pct, double assigned, Color color) {
    final c = context.app.colors;
    final net = _netBps / 10000;
    final target = net * pct;
    final ratio = target <= 0 ? 0.0 : (assigned / target).clamp(0.0, 1.0);
    final over = target > 0 && assigned > target + 0.005;
    final actualPct = net <= 0 ? 0 : assigned / net * 100;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$label ${(pct * 100).round()}% · ${_t('actual', 'actual')} ${actualPct.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
              ),
              Text(
                '${_money(assigned)} / ${_money(target)}',
                style: TextStyle(
                  fontSize: 12,
                  color: over ? c.danger : c.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: context.app.radii.brXs,
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: c.border,
              valueColor: AlwaysStoppedAnimation(over ? c.danger : color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _catRow(BuildContext context, Category cat) {
    final c = context.app.colors;
    final actual = _actualBps[cat.id] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cat.name,
                  style: const TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${_t('Consumo', 'Spending')}: ${_moneyBps(actual)}',
                  style: TextStyle(fontSize: 10, color: c.textSecondary),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: _buckets[cat.id] ?? 'none',
            isDense: true,
            underline: const SizedBox.shrink(),
            items: [
              DropdownMenuItem(
                value: 'nec',
                child: Text(
                  _t('Nec', 'Nec'),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              DropdownMenuItem(
                value: 'gust',
                child: Text(
                  _t('Gust', 'Wan'),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              DropdownMenuItem(
                value: 'ahorro',
                child: Text(
                  _t('Aho', 'Sav'),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const DropdownMenuItem(
                value: 'none',
                child: Text('—', style: TextStyle(fontSize: 12)),
              ),
            ],
            onChanged: (v) => setState(() => _buckets[cat.id] = v ?? 'none'),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 96,
            child: TextField(
              key: ValueKey('budgetStrategyAmount_${cat.id}'),
              controller: _amounts[cat.id],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                isDense: true,
                labelText: _t('Presupuesto', 'Budget'),
                hintText: '0.00',
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomeBreakdown {
  final int grossBps;
  final int otherBps;
  final int deductionsBps;
  final int netBps;
  const _IncomeBreakdown(
    this.grossBps,
    this.otherBps,
    this.deductionsBps,
    this.netBps,
  );
}
