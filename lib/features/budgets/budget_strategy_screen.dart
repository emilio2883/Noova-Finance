import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';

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
/// Permite clasificar cada categoría de gasto en Necesidades/Gustos/Ahorro,
/// asignarle un monto mensual y **bloquear** que la suma supere el ingreso
/// del mes (base cero).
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
  List<Budget> _budgets = const [];
  List<Category> _cats = const [];
  List<Transaction> _txns = const [];
  double _income = 0;
  int _incomeBps = 0;
  int _savingsBps = 0;
  final TextEditingController _incomeCtrl = TextEditingController();
  final Map<int, TextEditingController> _amounts = {};
  final Map<int, String> _buckets = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _incomeCtrl.dispose();
    for (final c in _amounts.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _monthlyOf(Budget b) =>
      b.amountPerQuincena.toDouble() *
      (b.period == BudgetPeriod.quincena ? 2 : 1);

  Future<void> _load() async {
    final budgetRepo = await ref.read(budgetRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final txnRepo = await ref.read(transactionRepoProvider.future);
    final budgets = await budgetRepo.getActive();
    final cats = (await catRepo.getAll())
        .where(
          (c) => c.type == TransactionType.expense && !c.isGroup && c.isActive,
        )
        .toList();
    final txns = await txnRepo.getAll();
    final now = DateTime.now();
    final incomeDecimal = SaldoCalculator.ingresos(
      txns,
      QuincenaUtils.monthStart(now),
      QuincenaUtils.monthEnd(now),
    );
    final income = incomeDecimal.toDouble();
    _incomeCtrl.text = income.toStringAsFixed(2);
    final byCat = {for (final b in budgets) b.categoryId: b};
    for (final c in cats) {
      final b = byCat[c.id];
      final text = b == null ? '' : _monthlyOf(b).toStringAsFixed(2);
      _amounts[c.id] = TextEditingController(text: text);
      _buckets[c.id] = c.budgetBucket ?? 'none';
    }
    if (!mounted) return;
    setState(() {
      _budgets = budgets;
      _cats = cats;
      _txns = txns;
      _income = income;
      _incomeBps = DecimalUtils.toBps(incomeDecimal);
      _loading = false;
    });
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
      'Realista (tu historial)',
      'Realistic (your history)',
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
    final suggestions = BudgetSuggestionEngine.suggest(
      categories: _cats,
      transactions: _txns,
      monthlyIncomeBps: _incomeBps,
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
                'Calculadas con tus categorías y tus gastos de los últimos 3 meses. Elige una y ajusta antes de guardar.',
                'Calculated from your categories and last 3 months of spending. Pick one and adjust before saving.',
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
                'Aporte mensual: ${_moneyBps(_savingsBps)}',
                'Monthly contribution: ${_moneyBps(_savingsBps)}',
              ),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: monthsCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _t('Meses para la meta', 'Months for the goal'),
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
        period: GoalPeriod.mes,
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
    if (_income > 0 && total > _income + 0.005) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Base cero: asignaste ${_money(total)} pero tu ingreso es '
                  '${_money(_income)}. Reduce montos para no sobre-asignar.',
              'Zero-based: you allocated ${_money(total)} but your income is '
                  '${_money(_income)}. Reduce amounts to avoid over-allocation.',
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
              period: BudgetPeriod.mes,
              alertThreshold: 80,
            ),
          );
        } else {
          b
            ..amountPerQuincenaBps = DecimalUtils.toBps(
              Decimal.parse(amount.toStringAsFixed(2)),
            )
            ..period = BudgetPeriod.mes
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
        title: Text(_t('Estrategia 50/30/20', '50/30/20 strategy')),
      ),
      bottomNavigationBar: const MainNavBar(location: '/budgets'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              children: [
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
                          'Ahorro sugerido: ${_moneyBps(_savingsBps)}/mes',
                          'Suggested savings: ${_moneyBps(_savingsBps)}/month',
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
                  _t('Asignar por categoría', 'Assign by category'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  _t(
                    'Clasifica cada categoría y define su monto mensual. '
                        'La suma no puede superar tu ingreso (base cero).',
                    'Classify each category and set a monthly amount. The '
                        'total cannot exceed your income (zero-based).',
                  ),
                  style: TextStyle(fontSize: 11, color: c.textSecondary),
                ),
                const SizedBox(height: 8),
                for (final key in ['nec', 'gust', 'ahorro', 'none'])
                  _bucketSection(context, key),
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

  Widget _summaryCard(BuildContext context) {
    final c = context.app.colors;
    final total = _totalAllocated();
    final diff = _income - total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _t('Ingreso base (neto)', 'Base income (net)'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            TextField(
              key: const ValueKey('budgetStrategyIncome'),
              controller: _incomeCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                isDense: true,
                prefixText: r'$ ',
                hintText: '0.00',
                helperText: _t(
                  'Se distribuye sobre el ingreso neto que realmente recibes.',
                  'Distributed over the net income you actually receive.',
                ),
              ),
              onChanged: (v) {
                final d = DecimalUtils.tryParse(v);
                setState(() {
                  _income = d?.toDouble() ?? 0;
                  _incomeBps = d == null ? 0 : DecimalUtils.toBps(d);
                });
              },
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
            const SizedBox(height: 8),
            Text(
              _income <= 0
                  ? _t(
                      'Registra ingresos este mes para calcular los objetivos 50/30/20.',
                      'Record income this month to compute 50/30/20 goals.',
                    )
                  : diff >= 0
                  ? "${_t('Base cero', 'Zero-based')} · ${_t('Asignado', 'Allocated')} ${_money(total)} / ${_money(_income)} · "
                        "${_t('Sin asignar', 'Unassigned')} ${_money(diff)}"
                  : "${_t('Base cero', 'Zero-based')} · ${_t('Excedido en', 'Over by')} ${_money(-diff)}",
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
    final target = _income * pct;
    final ratio = target <= 0 ? 0.0 : (assigned / target).clamp(0.0, 1.0);
    final over = target > 0 && assigned > target + 0.005;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$label ${(pct * 100).round()}%',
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

  Widget _bucketSection(BuildContext context, String key) {
    final c = context.app.colors;
    final items = _cats.where((x) => _buckets[x.id] == key).toList();
    final title = key == 'none'
        ? _t('Sin grupo', 'Ungrouped')
        : (key == 'nec'
              ? _t('Necesidades', 'Needs')
              : key == 'gust'
              ? _t('Gustos', 'Wants')
              : _t('Ahorro', 'Savings'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$title · ${_money(_bucketTotal(key))}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              '—',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          )
        else
          for (final cat in items) _catRow(context, cat),
      ],
    );
  }

  Widget _catRow(BuildContext context, Category cat) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              cat.name,
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          DropdownButton<String>(
            value: _buckets[cat.id] ?? 'none',
            isDense: true,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(
                value: 'nec',
                child: Text('Nec', style: TextStyle(fontSize: 12)),
              ),
              DropdownMenuItem(
                value: 'gust',
                child: Text('Gust', style: TextStyle(fontSize: 12)),
              ),
              DropdownMenuItem(
                value: 'ahorro',
                child: Text('Aho', style: TextStyle(fontSize: 12)),
              ),
              DropdownMenuItem(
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
              decoration: const InputDecoration(
                isDense: true,
                hintText: '0.00',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}
