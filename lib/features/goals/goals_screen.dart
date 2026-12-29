import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/savings_contribution.dart';
import '../../data/models/savings_goal.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../shared/ui/empty_state.dart';
import '../../shared/ui/error_state.dart';
import '../../shared/ui/skeleton.dart';
import '../../shared/widgets/animated_progress_bar.dart';
import '../../shared/widgets/date_picker_field.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../../theme/app_radii.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'goals_providers.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  Future<SavingsGoal?> _dialog(
    BuildContext context, {
    SavingsGoal? goal,
  }) async {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController(text: goal?.name ?? '');
    final targetCtrl = TextEditingController(
      text: goal != null ? DecimalUtils.fromBps(goal.targetBps).toString() : '',
    );
    final monthsCtrl = TextEditingController(
      text: (goal?.periodMonths ?? 0) > 0 ? goal!.periodMonths.toString() : '',
    );
    var period =
        goal?.period ??
        ((goal?.isRecurring ?? false) ? GoalPeriod.mes : GoalPeriod.manual);
    var deadline = goal?.deadline;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          scrollable: true,
          title: Text(goal == null ? l10n.goalsNewGoal : l10n.goalsEditGoal),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: l10n.goalsNameLabel),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.goalsTargetAmountLabel,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: monthsCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.goalsPeriodMonthsLabel,
                ),
              ),
              DatePickerField(
                value: deadline ?? DateTime(DateTime.now().year + 1, 12, 31),
                onChanged: (d) => setSt(() => deadline = d),
              ),
              Text(
                l10n.goalsContributionPeriod,
                style: TextStyle(
                  fontSize: 12,
                  color: context.app.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in [
                    (GoalPeriod.manual, l10n.goalsPeriodManual),
                    (GoalPeriod.quincena, l10n.goalsPeriodBiweekly),
                    (GoalPeriod.mes, l10n.commonMonthly),
                    (GoalPeriod.recurrente, l10n.goalsPeriodRecurring),
                  ])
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
              child: Text(goal == null ? l10n.commonCreate : l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return null;
    final target = DecimalUtils.tryParse(targetCtrl.text);
    final name = nameCtrl.text.trim();
    if (target == null || target <= Decimal.zero || name.isEmpty) return null;
    final months = int.tryParse(monthsCtrl.text.trim()) ?? 0;
    return SavingsGoal(
      name: name,
      targetBps: DecimalUtils.toBps(target),
      savedBps: goal?.savedBps ?? 0,
      periodMonths: months,
      isRecurring: period != GoalPeriod.manual && months > 0,
      period: period,
      lastAutoMonth: goal?.lastAutoMonth ?? 0,
      deadline: deadline,
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final g = await _dialog(context);
    if (g == null) return;
    final repo = await ref.read(savingsGoalRepoProvider.future);
    await repo.insert(g);
    ref.invalidate(savingsGoalsProvider);
    ref.invalidate(dashboardProvider);
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final updated = await _dialog(context, goal: goal);
    if (updated == null) return;
    final repo = await ref.read(savingsGoalRepoProvider.future);
    goal
      ..name = updated.name
      ..targetBps = updated.targetBps
      ..periodMonths = updated.periodMonths
      ..isRecurring = updated.isRecurring
      ..period = updated.period
      ..deadline = updated.deadline;
    await repo.update(goal);
    ref.invalidate(savingsGoalsProvider);
    ref.invalidate(dashboardProvider);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.goalsDeleteTitle),
        content: Text(l10n.goalsDeleteConfirm(goal.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: context.app.colors.expense,
            ),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final repo = await ref.read(savingsGoalRepoProvider.future);
    await repo.delete(goal.id);
    ref.invalidate(savingsGoalsProvider);
    ref.invalidate(dashboardProvider);
  }

  Future<void> _contribute(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal g,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.goalsContributeTo(g.name)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.goalsContributeAmountLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.goalsContribute),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final amount = DecimalUtils.tryParse(ctrl.text);
    if (amount == null || amount <= Decimal.zero) return;
    final repo = await ref.read(savingsGoalRepoProvider.future);
    await repo.addContribution(g.id, DecimalUtils.toBps(amount));
    ref.invalidate(savingsGoalsProvider);
    ref.invalidate(dashboardProvider);
  }

  Future<void> _use(BuildContext context, WidgetRef ref, SavingsGoal g) async {
    final l10n = AppLocalizations.of(context);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final leaves = await catRepo.getLeaves(TransactionType.expense);
    if (!context.mounted) return;
    final amountCtrl = TextEditingController();
    int? catId;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(l10n.goalsUseSavingsOf(g.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.goalsUseAmountLabel,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: catId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.goalsExpenseCategoryLabel,
                ),
                items: [
                  for (final cat in leaves)
                    DropdownMenuItem(value: cat.id, child: Text(cat.name)),
                ],
                onChanged: (v) => setSt(() => catId = v),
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
              child: Text(l10n.goalsRegisterExpense),
            ),
          ],
        ),
      ),
    );
    if (ok != true || catId == null) return;
    final amount = DecimalUtils.tryParse(amountCtrl.text);
    if (amount == null || amount <= Decimal.zero) return;
    final txnRepo = await ref.read(transactionRepoProvider.future);
    await txnRepo.insert(
      Transaction(
        date: DateTime.now(),
        amountBps: DecimalUtils.toBps(amount),
        type: TransactionType.expense,
        categoryId: catId!,
        description: l10n.goalsUseDescription(g.name),
      ),
    );
    final repo = await ref.read(savingsGoalRepoProvider.future);
    g.savedBps -= DecimalUtils.toBps(amount);
    if (g.savedBps < 0) g.savedBps = 0;
    await repo.update(g);
    ref.invalidate(savingsGoalsProvider);
    ref.invalidate(dashboardProvider);
  }

  Future<void> _showContributions(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal g,
  ) async {
    final l10n = AppLocalizations.of(context);
    final repo = await ref.read(savingsGoalRepoProvider.future);
    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => FutureBuilder<List<SavingsContribution>>(
        future: repo.getContributions(g.id),
        builder: (ctx, snap) {
          final list = snap.data ?? [];
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.5,
            maxChildSize: 0.9,
            builder: (ctx, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  l10n.goalsContributionsTo(g.name),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text(l10n.goalsNoContributions)),
                  )
                else
                  for (final c in list)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.savings_outlined,
                        color: context.app.colors.income,
                      ),
                      title: Text(
                        MoneyFormat.format(DecimalUtils.fromBps(c.amountBps)),
                        style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      subtitle: Text(
                        '${c.date.day}/${c.date.month}/${c.date.year}',
                      ),
                      trailing: IconButton(
                        tooltip: l10n.goalsDeleteContributionTooltip,
                        icon: Icon(
                          Icons.delete_outline,
                          color: context.app.colors.expense,
                        ),
                        onPressed: () async {
                          await repo.deleteContribution(g.id, c);
                          ref.invalidate(savingsGoalsProvider);
                          ref.invalidate(dashboardProvider);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(savingsGoalsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.goalsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.goalsCreateGoal),
      ),
      bottomNavigationBar: const MainNavBar(location: '/goals'),
      body: async.when(
        loading: () => const ListSkeleton(),
        error: (e, _) => ErrorState(
          message: l10n.goalsLoadError,
          onRetry: () => ref.invalidate(savingsGoalsProvider),
        ),
        data: (goals) {
          final active = goals
              .where((g) => !(g.targetBps > 0 && g.savedBps >= g.targetBps))
              .toList();
          final completed = goals
              .where((g) => g.targetBps > 0 && g.savedBps >= g.targetBps)
              .toList();
          var sumTargetBps = 0, sumSavedBps = 0;
          for (final g in goals) {
            sumTargetBps += g.targetBps;
            sumSavedBps += g.savedBps;
          }
          final pctTotal = sumTargetBps <= 0
              ? 0.0
              : (sumSavedBps / sumTargetBps).clamp(0.0, 1.0).toDouble();
          Widget card(SavingsGoal g) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _GoalCard(
              goal: g,
              onContribute: () => _contribute(context, ref, g),
              onShowContributions: () => _showContributions(context, ref, g),
              onEdit: () => _edit(context, ref, g),
              onDelete: () => _delete(context, ref, g),
              onUse: () => _use(context, ref, g),
            ),
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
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
                          Text(
                            l10n.goalsSummaryTitle,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            l10n.goalsGlobalPercent((pctTotal * 100).round()),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: context.app.colors.income,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.goalsSavedOf(
                          MoneyFormat.format(DecimalUtils.fromBps(sumSavedBps)),
                          MoneyFormat.format(
                            DecimalUtils.fromBps(sumTargetBps),
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.app.colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedProgressBar(
                        value: pctTotal,
                        minHeight: 8,
                        borderRadius: AppRadii.standard.brXs,
                        color: context.app.colors.income,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.goalsCountSummary(goals.length, completed.length),
                        style: TextStyle(
                          fontSize: 11,
                          color: context.app.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (goals.isEmpty)
                EmptyState(
                  icon: Icons.savings_outlined,
                  title: l10n.goalsEmptyTitle,
                  message: l10n.goalsEmptyMessage,
                ),
              if (goals.isNotEmpty && active.isNotEmpty) ...[
                Text(
                  l10n.goalsInProgressSection,
                  style: TextStyle(
                    color: context.app.colors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                for (final g in active) card(g),
              ],
              if (goals.isNotEmpty && completed.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.goalsCompletedSection(completed.length),
                  style: TextStyle(
                    color: context.app.colors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                for (final g in completed) card(g),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final VoidCallback onContribute;
  final VoidCallback onShowContributions;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onUse;

  const _GoalCard({
    required this.goal,
    required this.onContribute,
    required this.onShowContributions,
    required this.onEdit,
    required this.onDelete,
    required this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    final target = DecimalUtils.fromBps(goal.targetBps);
    final saved = DecimalUtils.fromBps(goal.savedBps);
    final pct = goal.targetBps <= 0
        ? 0.0
        : (goal.savedBps / goal.targetBps).clamp(0.0, 1.0).toDouble();
    final done = goal.targetBps > 0 && goal.savedBps >= goal.targetBps;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  done ? Icons.check_circle : Icons.savings_outlined,
                  color: done ? c.income : c.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    goal.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${(pct * 100).round()}%',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'usar') onUse();
                    if (v == 'edit') onEdit();
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'usar',
                      child: Text(l10n.goalsUseSavings),
                    ),
                    PopupMenuItem(value: 'edit', child: Text(l10n.commonEdit)),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(l10n.commonDelete),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedProgressBar(
              value: pct,
              minHeight: 8,
              borderRadius: AppRadii.standard.brXs,
              color: done ? c.income : c.primary,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.dashGoalsOf(
                MoneyFormat.format(saved),
                MoneyFormat.format(target),
              ),
              style: TextStyle(
                fontSize: 12,
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (goal.periodMonths > 0)
              Text(
                l10n.goalsMonthlyPlan(
                  goal.isRecurring ? l10n.goalsModeAuto : l10n.goalsModeManual,
                  MoneyFormat.format(
                    DecimalUtils.fromBps(goal.targetBps ~/ goal.periodMonths),
                  ),
                  goal.periodMonths,
                ),
                style: TextStyle(
                  fontSize: 11,
                  color: c.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            if (!done)
              Builder(
                builder: (_) {
                  final remaining = target - saved;
                  int monthsLeft = 0;
                  if (goal.deadline != null) {
                    monthsLeft =
                        (goal.deadline!.year - DateTime.now().year) * 12 +
                        (goal.deadline!.month - DateTime.now().month);
                    if (monthsLeft < 0) monthsLeft = 0;
                  } else if (goal.periodMonths > 0) {
                    monthsLeft = goal.periodMonths;
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (remaining > Decimal.zero && monthsLeft > 0)
                        Text(
                          l10n.goalsNeededPerPeriod(
                            MoneyFormat.format(
                              Decimal.parse(
                                (remaining.toDouble() / (monthsLeft * 2))
                                    .toStringAsFixed(2),
                              ),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: c.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      if (goal.deadline != null)
                        Text(
                          l10n.goalsTargetDate(
                            '${goal.deadline!.day}/${goal.deadline!.month}/${goal.deadline!.year}',
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  );
                },
              ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: onShowContributions,
                  icon: const Icon(Icons.receipt_long, size: 16),
                  label: Text(l10n.goalsContributions),
                ),
                TextButton.icon(
                  onPressed: onContribute,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.goalsContribute),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
