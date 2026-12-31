import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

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
  BuildContext context,
  WidgetRef ref,
  VoiceCommand cmd,
) async {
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
  BuildContext context,
  WidgetRef ref,
  VoiceCommand cmd,
  bool sub,
) async {
  final l10n = AppLocalizations.of(context);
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
        if (parentId == null && principals.isNotEmpty) {
          parentId = principals.first.id;
        }
        return AlertDialog(
          title: Text(sub ? l10n.voiceNewSubcategory : l10n.voiceNewCategory),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.commonName),
              ),
              const SizedBox(height: 8),
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text(l10n.commonExpense),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text(l10n.commonIncome),
                  ),
                ],
                selected: {type},
                onSelectionChanged: (s) => setSt(() => type = s.first),
              ),
              if (sub) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: principals.any((p) => p.id == parentId)
                      ? parentId
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.voiceParentCategory,
                  ),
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
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonCreate),
            ),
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sub ? l10n.voiceSubcategoryCreated : l10n.voiceCategoryCreated,
        ),
      ),
    );
  }
}

BudgetPeriod _budgetPeriod(String p) {
  if (p == 'quincena') return BudgetPeriod.quincena;
  if (p == 'mensual') return BudgetPeriod.mes;
  return BudgetPeriod.recurrente;
}

Future<void> _createBudget(
  BuildContext context,
  WidgetRef ref,
  VoiceCommand cmd,
) async {
  final l10n = AppLocalizations.of(context);
  final catRepo = await ref.read(categoryRepoProvider.future);
  final budgetRepo = await ref.read(budgetRepoProvider.future);
  final leaves = await catRepo.getLeaves(TransactionType.expense);
  if (leaves.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.voiceFirstCreateExpenseCategory)),
      );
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
  final periodOptions = <(BudgetPeriod, String)>[
    (BudgetPeriod.quincena, l10n.voicePeriodBiweekly),
    (BudgetPeriod.mes, l10n.commonMonthly),
    (BudgetPeriod.recurrente, l10n.voicePeriodRecurring),
  ];
  final amtCtrl = TextEditingController(
    text: cmd.amountBps != null
        ? DecimalUtils.fromBps(cmd.amountBps!).toStringAsFixed(2)
        : '',
  );
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: Text(l10n.voiceNewBudget),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              value: catId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.commonSubcategory),
              items: [
                for (final c in leaves)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setSt(() => catId = v),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final p in periodOptions)
                  ChoiceChip(
                    label: Text(p.$2),
                    selected: period == p.$1,
                    onSelected: (_) => setSt(() => period = p.$1),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.commonAmount,
                prefixText: r'$ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonCreate),
          ),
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
    await budgetRepo.insert(
      Budget(
        categoryId: catId!,
        amountPerQuincenaBps: amt.shift(4).toBigInt().toInt(),
        period: period,
      ),
    );
  }
  ref.invalidate(dashboardProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.voiceBudgetSaved)));
  }
}

GoalPeriod _goalPeriod(String p) {
  if (p == 'quincena') return GoalPeriod.quincena;
  if (p == 'mensual') return GoalPeriod.mes;
  return GoalPeriod.recurrente;
}

Future<void> _createGoal(
  BuildContext context,
  WidgetRef ref,
  VoiceCommand cmd,
) async {
  final l10n = AppLocalizations.of(context);
  final repo = await ref.read(savingsGoalRepoProvider.future);
  final nameCtrl = TextEditingController(text: cmd.name ?? '');
  final amtCtrl = TextEditingController(
    text: cmd.amountBps != null
        ? DecimalUtils.fromBps(cmd.amountBps!).toStringAsFixed(2)
        : '',
  );
  var period = _goalPeriod(cmd.period);
  final periodOptions = <(GoalPeriod, String)>[
    (GoalPeriod.manual, l10n.voicePeriodManual),
    (GoalPeriod.quincena, l10n.voicePeriodBiweekly),
    (GoalPeriod.mes, l10n.commonMonthly),
    (GoalPeriod.recurrente, l10n.voicePeriodRecurring),
  ];
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: Text(l10n.voiceNewGoal),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: l10n.voiceGoalName),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.voiceGoalTarget,
                prefixText: r'$ ',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final p in periodOptions)
                  ChoiceChip(
                    label: Text(p.$2),
                    selected: period == p.$1,
                    onSelected: (_) => setSt(() => period = p.$1),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonCreate),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return;
  final name = nameCtrl.text.trim();
  final amt = DecimalUtils.tryParse(amtCtrl.text);
  if (name.isEmpty || amt == null || amt <= Decimal.zero) return;
  await repo.insert(
    SavingsGoal(
      name: name,
      targetBps: amt.shift(4).toBigInt().toInt(),
      period: period,
      isRecurring: period != GoalPeriod.manual,
    ),
  );
  ref.invalidate(dashboardProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.voiceGoalCreated)));
  }
}

Future<void> _createSubscription(
  BuildContext context,
  WidgetRef ref,
  VoiceCommand cmd,
) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => SizedBox(
      height: MediaQuery.sizeOf(ctx).height * 0.92,
      child: RecurringEditorSheet(
        isSubscription: true,
        initialName: cmd.name,
        initialAmountBps: cmd.amountBps,
        initialPeriod: cmd.period == 'quincena' ? 'quincena' : 'mensual',
      ),
    ),
  );
}
