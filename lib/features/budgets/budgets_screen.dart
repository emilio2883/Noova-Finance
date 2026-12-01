import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../theme/app_radii.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/services/saldo_calculator.dart';
import '../../shared/ui/empty_state.dart';
import '../../shared/widgets/animated_progress_bar.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../dashboard/providers/dashboard_provider.dart';

/// Presupuestos creados desde cero (elegir subcategoría + valor + límite).
class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});
  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  Future<String?> _promptName(BuildContext ctx, String title) async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: ctx,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nombre')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(c, ctrl.text.trim()),
              child: const Text('Crear')),
        ],
      ),
    );
  }

  Widget _catLabel(Category c) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (c.isFavorite)
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: Icon(Icons.star, color: Colors.amber, size: 16),
            ),
          Flexible(child: Text(c.name)),
        ],
      );

  Future<void> _edit(BuildContext context, {Budget? budget}) async {
    final budgetRepo = await ref.read(budgetRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    var allCats = await catRepo.getAll();
    if (!context.mounted) return;

    List<Category> principals() => allCats
        .where((c) =>
            c.isGroup && c.type == TransactionType.expense && c.parentId == null)
        .toList();
    if (principals().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Primero crea una categoría principal en Ajustes > Categorías.')));
      return;
    }

    int? principalId;
    int? selCat = budget?.categoryId;
    if (selCat != null) {
      principalId = allCats
          .where((x) => x.id == selCat)
          .map((x) => x.parentId)
          .firstOrNull;
    }
    var period = budget?.period ?? BudgetPeriod.quincena;
    final amountCtrl = TextEditingController(
        text: budget != null
            ? DecimalUtils.fromBps(budget.amountPerQuincenaBps).toStringAsFixed(2)
            : '');
    final limitCtrl =
        TextEditingController(text: (budget?.alertThreshold ?? 80).toString());

    Future<int?> createCat(String name, int? parent, bool group) async {
      final cat = Category(name: name, type: TransactionType.expense, parentId: parent);
      cat
        ..isGroup = group
        ..isVariable = !group
        ..isActive = true;
      final id = await catRepo.insert(cat);
      allCats = await catRepo.getAll();
      return id;
    }

    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          final prins = principals();
          final children = principalId == null
              ? <Category>[]
              : allCats.where((c) => c.parentId == principalId).toList();
          return AlertDialog(
            title: Text(budget == null ? 'Nuevo presupuesto' : 'Editar presupuesto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: prins.any((p) => p.id == principalId) ? principalId : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Categoría (principal)'),
                    hint: const Text('Selecciona la categoría'),
                    items: [
                      for (final p in prins)
                        DropdownMenuItem(value: p.id, child: _catLabel(p)),
                      const DropdownMenuItem(value: -1, child: Text('＋ Nueva categoría…')),
                    ],
                    onChanged: (v) async {
                      if (v == -1) {
                        final name = await _promptName(ctx, 'Nueva categoría principal');
                        if (name != null && name.isNotEmpty) {
                          final id = await createCat(name, null, true);
                          setSt(() {
                            principalId = id;
                            selCat = null;
                          });
                        }
                      } else {
                        setSt(() {
                          principalId = v;
                          selCat = null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: children.any((c) => c.id == selCat) ? selCat : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Subcategoría'),
                    hint: const Text('Selecciona la subcategoría'),
                    items: [
                      for (final c in children)
                        DropdownMenuItem(value: c.id, child: _catLabel(c)),
                      const DropdownMenuItem(value: -2, child: Text('＋ Nueva subcategoría…')),
                    ],
                    onChanged: (v) async {
                      if (v == -2) {
                        if (principalId == null) return;
                        final name = await _promptName(ctx, 'Nueva subcategoría');
                        if (name != null && name.isNotEmpty) {
                          final id = await createCat(name, principalId, false);
                          setSt(() => selCat = id);
                        }
                      } else {
                        setSt(() => selCat = v);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Periodo',
                        style: TextStyle(
                            fontSize: 12, color: context.app.colors.textSecondary)),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final p in const [
                        (BudgetPeriod.quincena, 'Por quincena'),
                        (BudgetPeriod.mes, 'Mensual'),
                        (BudgetPeriod.recurrente, 'Recurrente'),
                      ])
                        ChoiceChip(
                          label: Text(p.$2),
                          selected: period == p.$1,
                          onSelected: (_) => setSt(() => period = p.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                      controller: amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                          labelText: 'Monto del presupuesto', prefixText: r'$ ')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: limitCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Límite de alerta (%)')),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, children: [
                    for (final p in [50, 75, 90, 100])
                      ActionChip(
                        label: Text('$p%'),
                        onPressed: () => setSt(() => limitCtrl.text = '$p'),
                      ),
                  ]),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancelar')),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Guardar')),
            ],
          );
        },
      ),
    );
    if (ok != true || selCat == null) return;
    final amount = DecimalUtils.tryParse(amountCtrl.text);
    final bps = amount == null ? 0 : amount.shift(4).toBigInt().toInt();
    final limit = (int.tryParse(limitCtrl.text.trim()) ?? 80).clamp(1, 100);
    if (bps <= 0) return;
    if (budget != null) {
      budget
        ..amountPerQuincenaBps = bps
        ..alertThreshold = limit
        ..categoryId = selCat!
        ..period = period;
      await budgetRepo.update(budget);
    } else {
      final existing = await budgetRepo.getByCategory(selCat!);
      if (existing != null) {
        existing
          ..amountPerQuincenaBps = bps
          ..alertThreshold = limit
          ..isActive = true
          ..period = period;
        await budgetRepo.update(existing);
      } else {
        await budgetRepo.insert(Budget(
            categoryId: selCat!,
            amountPerQuincenaBps: bps,
            alertThreshold: limit,
            period: period));
      }
    }
    ref.invalidate(dashboardProvider);
    if (mounted) setState(() {});
  }

  Future<void> _delete(Budget b) async {
    final repo = await ref.read(budgetRepoProvider.future);
    await repo.delete(b.id);
    ref.invalidate(dashboardProvider);
    if (mounted) setState(() {});
  }

  Future<({List<Budget> budgets, List<Category> cats, List<Transaction> txns})>
      _loadAll() async {
    final budgetRepo = await ref.read(budgetRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final txnRepo = await ref.read(transactionRepoProvider.future);
    return (
      budgets: await budgetRepo.getActive(),
      cats: await catRepo.getAll(),
      txns: await txnRepo.getAll(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    String money(double v) => MoneyFormat.format(Decimal.parse(v.toStringAsFixed(2)));
    return Scaffold(
      appBar: AppBar(title: const Text('Presupuestos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Crear presupuesto'),
      ),
      bottomNavigationBar: const MainNavBar(location: '/budgets'),
      body: FutureBuilder(
        future: _loadAll(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final d = snap.data!;
          final budgets = d.budgets;
          final now = DateTime.now();
          final m = {for (final x in d.cats) x.id: x};
          String nameOf(int id) => m[id]?.name ?? 'Categoría';

          final qS = SaldoCalculator.gastosPorCategoria(
              d.txns, QuincenaUtils.quincenaStart(now), QuincenaUtils.quincenaEnd(now));
          final mS = SaldoCalculator.gastosPorCategoria(
              d.txns, QuincenaUtils.monthStart(now), QuincenaUtils.monthEnd(now));

          double spentOf(Budget b) => (b.period == BudgetPeriod.quincena
                  ? (qS[b.categoryId] ?? Decimal.zero)
                  : (mS[b.categoryId] ?? Decimal.zero))
              .toDouble();
          double elapsedFrac(Budget b) {
            final start = b.period == BudgetPeriod.quincena
                ? QuincenaUtils.quincenaStart(now)
                : QuincenaUtils.monthStart(now);
            final end = b.period == BudgetPeriod.quincena
                ? QuincenaUtils.quincenaEnd(now)
                : QuincenaUtils.monthEnd(now);
            final total = end.difference(start).inDays + 1;
            final el = now.isBefore(start)
                ? 0
                : (now.isAfter(end) ? total : now.difference(start).inDays + 1);
            return total <= 0 ? 0 : el / total;
          }

          var gSpent = 0.0, gLimit = 0.0;
          var risk = 0;
          for (final b in budgets) {
            final sp = spentOf(b);
            final lim = b.amountPerQuincena.toDouble();
            gSpent += sp;
            gLimit += lim;
            final pct = lim <= 0 ? 0.0 : sp / lim * 100;
            if (pct >= b.alertThreshold) risk++;
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Resumen de presupuestos',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('$risk en riesgo',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: risk > 0 ? c.expense : c.income)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Gastado ${money(gSpent)} de ${money(gLimit)}',
                          style: TextStyle(fontSize: 12, color: c.textSecondary)),
                      const SizedBox(height: 6),
                      AnimatedProgressBar(
                        value: gLimit <= 0 ? 0 : (gSpent / gLimit).clamp(0.0, 1.0),
                        minHeight: 8,
                        borderRadius: AppRadii.standard.brXs,
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceContainerHighest,
                        color: gSpent >= gLimit ? c.expense : c.primary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (budgets.isEmpty)
                const EmptyState(
                  icon: Icons.pie_chart_outline,
                  title: 'Crea tu primer presupuesto',
                  message:
                      'Elige una subcategoría y define el monto y el límite de alerta.',
                )
              else
                for (final b in budgets)
                  Builder(builder: (context) {
                    final sp = spentOf(b);
                    final lim = b.amountPerQuincena.toDouble();
                    final left = lim - sp;
                    final pct = lim <= 0 ? 0.0 : sp / lim * 100;
                    final expPct = elapsedFrac(b) * 100;
                    final Color sem = pct >= 100
                        ? c.expense
                        : (pct > expPct + 10 ? c.warning : c.income);
                    final periodLabel = b.period == BudgetPeriod.quincena
                        ? 'quincena'
                        : 'mes';
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(nameOf(b.categoryId),
                                      style: const TextStyle(
                                          fontSize: 15, fontWeight: FontWeight.w600)),
                                ),
                                Icon(Icons.circle, size: 12, color: sem),
                                const SizedBox(width: 6),
                                Text('${pct.toStringAsFixed(0)}%',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: sem)),
                                IconButton(
                                    icon: Icon(Icons.edit_outlined, color: c.primary),
                                    onPressed: () => _edit(context, budget: b)),
                                IconButton(
                                    icon: Icon(Icons.delete_outline, color: c.expense),
                                    onPressed: () => _delete(b)),
                              ],
                            ),
                            Text(
                                'Gastado ${money(sp)} · Límite ${money(lim)} / $periodLabel',
                                style: TextStyle(fontSize: 12, color: c.textSecondary)),
                            const SizedBox(height: 6),
                            AnimatedProgressBar(
                              value: (pct / 100).clamp(0.0, 1.0),
                              minHeight: 7,
                              borderRadius: AppRadii.standard.brXs,
                              backgroundColor:
                                  Theme.of(context).colorScheme.surfaceContainerHighest,
                              color: sem,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              left >= 0
                                  ? 'Queda ${money(left)}'
                                  : 'Excedido ${money(-left)}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: left >= 0 ? c.textSecondary : c.expense),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
            ],
          );
        },
      ),
    );
  }
}
