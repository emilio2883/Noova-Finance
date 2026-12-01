import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/savings_goal.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../recurring/recurring_editor_sheet.dart';
import 'voice_parser.dart';

String _norm(String s) {
  var o = s.toLowerCase();
  const m = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ñ': 'n'};
  m.forEach((k, v) => o = o.replaceAll(k, v));
  return o.trim();
}

/// Routes a parsed VoiceCommand to the right creation flow.
Future<void> showVoiceCreate(
    BuildContext context, WidgetRef ref, VoiceCommand cmd) async {
  switch (cmd.intent) {
    case VoiceIntent.category:
      return _createCategory(context, ref, cmd, false);
    case VoiceIntent.subcategory:
      return _createCategory(context, ref, cmd, true);
    case VoiceIntent.budget:
      return _createBudget(context, ref, cmd);
    case VoiceIntent.goal:
      return _createGoal(context, ref, cmd);
    case VoiceIntent.subscription:
      return _createSubscription(context, ref, cmd);
    case VoiceIntent.transaction:
      return;
  }
}

Future<void> _createCategory(
    BuildContext context, WidgetRef ref, VoiceCommand cmd, bool sub) async {
  final repo = await ref.read(categoryRepoProvider.future);
  final all = await repo.getAll();
  var type = cmd.type ?? TransactionType.expense;
  final nameCtrl = TextEditingController(text: cmd.name ?? '');
  int? parentId;
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        final principals = all
            .where((c) => c.isGroup && c.type == type && c.parentId == null)
            .toList();
        if (parentId == null && principals.isNotEmpty) parentId = principals.first.id;
        return AlertDialog(
          title: Text(sub ? 'Nueva subcategoría' : 'Nueva categoría'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: 8),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(value: TransactionType.expense, label: Text('Gasto')),
                  ButtonSegment(value: TransactionType.income, label: Text('Ingreso')),
                ],
                selected: {type},
                onSelectionChanged: (s) => setSt(() => type = s.first),
              ),
              if (sub) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: principals.any((p) => p.id == parentId) ? parentId : null,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Categoría principal'),
                  items: [
                    for (final p in principals)
                      DropdownMenuItem(value: p.id, child: Text(p.name)),
                  ],
                  onChanged: (v) => setSt(() => parentId = v),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Crear')),
          ],
        );
      },
    ),
  );
  if (ok != true) return;
  final name = nameCtrl.text.trim();
  if (name.isEmpty) return;
  if (sub && parentId == null) return;
  final cat = Category(name: name, type: type, parentId: sub ? parentId : null);
  cat
    ..isGroup = false
    ..isVariable = true
    ..isActive = true;
  await repo.insert(cat);
  ref.invalidate(categoryRepoProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(sub ? 'Subcategoría creada' : 'Categoría creada')));
  }
}

BudgetPeriod _budgetPeriod(String p) {
  if (p == 'quincena') return BudgetPeriod.quincena;
  if (p == 'mensual') return BudgetPeriod.mes;
  return BudgetPeriod.recurrente;
}

Future<void> _createBudget(
    BuildContext context, WidgetRef ref, VoiceCommand cmd) async {
  final catRepo = await ref.read(categoryRepoProvider.future);
  final budgetRepo = await ref.read(budgetRepoProvider.future);
  final leaves = await catRepo.getLeaves(TransactionType.expense);
  if (leaves.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Primero crea una categoría de gasto.')));
    }
    return;
  }
  int? catId;
  final want = _norm(cmd.name ?? '');
  if (want.isNotEmpty) {
    for (final c in leaves) {
      if (_norm(c.name).contains(want) || want.contains(_norm(c.name))) {
        catId = c.id;
        break;
      }
    }
  }
  catId ??= leaves.first.id;
  var period = _budgetPeriod(cmd.period);
  final amtCtrl = TextEditingController(
      text: cmd.amountBps != null
          ? DecimalUtils.fromBps(cmd.amountBps!).toStringAsFixed(2)
          : '');
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: const Text('Nuevo presupuesto'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<int>(
            value: catId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Subcategoría'),
            items: [
              for (final c in leaves) DropdownMenuItem(value: c.id, child: Text(c.name)),
            ],
            onChanged: (v) => setSt(() => catId = v),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 6, children: [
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
          ]),
          const SizedBox(height: 8),
          TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Monto', prefixText: r'$ ')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Crear')),
        ],
      ),
    ),
  );
  if (ok != true) return;
  final amt = DecimalUtils.tryParse(amtCtrl.text);
  if (amt == null || amt <= Decimal.zero) return;
  final existing = await budgetRepo.getByCategory(catId!);
  if (existing != null) {
    existing
      ..amountPerQuincenaBps = amt.shift(4).toBigInt().toInt()
      ..period = period
      ..isActive = true;
    await budgetRepo.update(existing);
  } else {
    await budgetRepo.insert(Budget(
        categoryId: catId!,
        amountPerQuincenaBps: amt.shift(4).toBigInt().toInt(),
        period: period));
  }
  ref.invalidate(dashboardProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Presupuesto guardado')));
  }
}

GoalPeriod _goalPeriod(String p) {
  if (p == 'quincena') return GoalPeriod.quincena;
  if (p == 'mensual') return GoalPeriod.mes;
  return GoalPeriod.recurrente;
}

Future<void> _createGoal(
    BuildContext context, WidgetRef ref, VoiceCommand cmd) async {
  final repo = await ref.read(savingsGoalRepoProvider.future);
  final nameCtrl = TextEditingController(text: cmd.name ?? '');
  final amtCtrl = TextEditingController(
      text: cmd.amountBps != null
          ? DecimalUtils.fromBps(cmd.amountBps!).toStringAsFixed(2)
          : '');
  var period = _goalPeriod(cmd.period);
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: const Text('Nueva meta'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre de la meta')),
          const SizedBox(height: 8),
          TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Objetivo', prefixText: r'$ ')),
          const SizedBox(height: 8),
          Wrap(spacing: 6, children: [
            for (final p in const [
              (GoalPeriod.manual, 'Manual'),
              (GoalPeriod.quincena, 'Por quincena'),
              (GoalPeriod.mes, 'Mensual'),
              (GoalPeriod.recurrente, 'Recurrente'),
            ])
              ChoiceChip(
                label: Text(p.$2),
                selected: period == p.$1,
                onSelected: (_) => setSt(() => period = p.$1),
              ),
          ]),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Crear')),
        ],
      ),
    ),
  );
  if (ok != true) return;
  final name = nameCtrl.text.trim();
  final amt = DecimalUtils.tryParse(amtCtrl.text);
  if (name.isEmpty || amt == null || amt <= Decimal.zero) return;
  await repo.insert(SavingsGoal(
    name: name,
    targetBps: amt.shift(4).toBigInt().toInt(),
    period: period,
    isRecurring: period != GoalPeriod.manual,
  ));
  ref.invalidate(dashboardProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Meta creada')));
  }
}

Future<void> _createSubscription(
    BuildContext context, WidgetRef ref, VoiceCommand cmd) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => RecurringEditorSheet(
      isSubscription: true,
      initialName: cmd.name,
      initialAmountBps: cmd.amountBps,
      initialPeriod: cmd.period == 'quincena' ? 'quincena' : 'mensual',
    ),
  );
}
