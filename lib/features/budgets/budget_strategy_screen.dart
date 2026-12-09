import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/services/saldo_calculator.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../dashboard/providers/dashboard_provider.dart';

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
  double _income = 0;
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

  double _monthlyOf(Budget b) => b.amountPerQuincena.toDouble() *
      (b.period == BudgetPeriod.quincena ? 2 : 1);

  Future<void> _load() async {
    final budgetRepo = await ref.read(budgetRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final txnRepo = await ref.read(transactionRepoProvider.future);
    final budgets = await budgetRepo.getActive();
    final cats = (await catRepo.getAll())
        .where((c) =>
            c.type == TransactionType.expense && !c.isGroup && c.isActive)
        .toList();
    final txns = await txnRepo.getAll();
    final now = DateTime.now();
    final income = SaldoCalculator.ingresos(
            txns, QuincenaUtils.monthStart(now), QuincenaUtils.monthEnd(now))
        .toDouble();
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
      _income = income;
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

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final total = _totalAllocated();
    if (_income > 0 && total > _income + 0.005) {
      messenger.showSnackBar(SnackBar(
          content: Text(_t(
              'Base cero: asignaste ${_money(total)} pero tu ingreso es '
                  '${_money(_income)}. Reduce montos para no sobre-asignar.',
              'Zero-based: you allocated ${_money(total)} but your income is '
                  '${_money(_income)}. Reduce amounts to avoid over-allocation.'))));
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
          await budgetRepo.insert(Budget(
            categoryId: c.id,
            amountPerQuincenaBps: DecimalUtils.toBps(Decimal.parse(
                amount.toStringAsFixed(2))),
            period: BudgetPeriod.mes,
            alertThreshold: 80,
          ));
        } else {
          b
            ..amountPerQuincenaBps = DecimalUtils.toBps(
                Decimal.parse(amount.toStringAsFixed(2)))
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
        SnackBar(content: Text(_t('Estrategia guardada ✓', 'Strategy saved ✓'))));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: Text(_t('Estrategia 50/30/20', '50/30/20 strategy'))),
      bottomNavigationBar: const MainNavBar(location: '/budgets'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              children: [
                _summaryCard(context),
                const SizedBox(height: 12),
                Text(_t('Asignar por categoría', 'Assign by category'),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary)),
                Text(
                    _t(
                        'Clasifica cada categoría y define su monto mensual. '
                        'La suma no puede superar tu ingreso (base cero).',
                        'Classify each category and set a monthly amount. The '
                        'total cannot exceed your income (zero-based).'),
                    style: TextStyle(fontSize: 11, color: c.textSecondary)),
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
            Text("${_t('Ingreso del mes', 'Monthly income')}: ${_money(_income)}",
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _bar(_t('Necesidades', 'Needs'), 0.5, _bucketTotal('nec'), c.primary),
            _bar(_t('Gustos', 'Wants'), 0.3, _bucketTotal('gust'), c.warning),
            _bar(_t('Ahorro', 'Savings'), 0.2, _bucketTotal('ahorro'), c.success),
            const SizedBox(height: 8),
            Text(
              _income <= 0
                  ? _t('Registra ingresos este mes para calcular los objetivos 50/30/20.',
                      'Record income this month to compute 50/30/20 goals.')
                  : diff >= 0
                      ? "${_t('Base cero', 'Zero-based')} · ${_t('Asignado', 'Allocated')} ${_money(total)} / ${_money(_income)} · "
                          "${_t('Sin asignar', 'Unassigned')} ${_money(diff)}"
                      : "${_t('Base cero', 'Zero-based')} · ${_t('Excedido en', 'Over by')} ${_money(-diff)}",
              style: TextStyle(
                  fontSize: 12,
                  color: diff < 0 ? c.danger : c.textSecondary),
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
                  child: Text('$label ${(pct * 100).round()}%',
                      style: TextStyle(fontSize: 12, color: c.textSecondary))),
              Text('${_money(assigned)} / ${_money(target)}',
                  style: TextStyle(
                      fontSize: 12,
                      color: over ? c.danger : c.textSecondary)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: context.app.radii.brXs,
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: c.border,
              valueColor:
                  AlwaysStoppedAnimation(over ? c.danger : color),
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
                  child: Text('$title · ${_money(_bucketTotal(key))}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary))),
            ],
          ),
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text('—',
                style: TextStyle(fontSize: 12, color: c.textSecondary)),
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
            child: Text(cat.name,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
          DropdownButton<String>(
            value: _buckets[cat.id] ?? 'none',
            isDense: true,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(value: 'nec', child: Text('Nec', style: TextStyle(fontSize: 12))),
              DropdownMenuItem(value: 'gust', child: Text('Gust', style: TextStyle(fontSize: 12))),
              DropdownMenuItem(value: 'ahorro', child: Text('Aho', style: TextStyle(fontSize: 12))),
              DropdownMenuItem(value: 'none', child: Text('—', style: TextStyle(fontSize: 12))),
            ],
            onChanged: (v) => setState(() => _buckets[cat.id] = v ?? 'none'),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 96,
            child: TextField(
              key: ValueKey('budgetStrategyAmount_${cat.id}'),
              controller: _amounts[cat.id],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  isDense: true,
                  hintText: '0.00',
                  border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}
