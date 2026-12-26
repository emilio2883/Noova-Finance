import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/money_format.dart';
import '../../data/models/recurring_rule.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../shared/ui/empty_state.dart';
import '../../shared/ui/error_state.dart';
import '../../shared/ui/skeleton.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'recurring_editor_sheet.dart';

class _Data {
  final List<RecurringRule> rules;
  final Map<int, String> catName;
  _Data(this.rules, this.catName);
}

/// Occurrences of [r] within [from, to] (inclusive, day-granularity).
List<DateTime> upcomingOccurrences(
  RecurringRule r,
  DateTime from,
  DateTime to,
) {
  if (!r.isActive) return const [];
  final res = <DateTime>[];
  final fromDay = DateTime(from.year, from.month, from.day);
  var cursor = DateTime(from.year, from.month, 1);
  while (!cursor.isAfter(to)) {
    final lastDay = DateTime(cursor.year, cursor.month + 1, 0).day;
    final day = r.activationDay > lastDay ? lastDay : r.activationDay;
    final d = DateTime(cursor.year, cursor.month, day);
    final okStart = !d.isBefore(r.startDate) && !d.isBefore(fromDay);
    final okEnd =
        !d.isAfter(to) && (r.endDate == null || !d.isAfter(r.endDate!));
    if (okStart && okEnd) res.add(d);
    cursor = DateTime(cursor.year, cursor.month + 1, 1);
  }
  return res;
}

class RecurringScreen extends ConsumerStatefulWidget {
  const RecurringScreen({super.key});

  @override
  ConsumerState<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends ConsumerState<RecurringScreen> {
  late Future<_Data> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final recRepo = await ref.read(recurringRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final rules = await recRepo.getAll();
    final cats = await catRepo.getAll();
    return _Data(rules, {for (final c in cats) c.id: c.name});
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _editOrCreate(RecurringRule? rule) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => RecurringEditorSheet(rule: rule),
    );
    if (ok == true) {
      ref.invalidate(dashboardProvider);
      _reload();
    }
  }

  Future<void> _toggle(RecurringRule r, bool v) async {
    final recRepo = await ref.read(recurringRepoProvider.future);
    r.isActive = v;
    await recRepo.update(r);
    ref.invalidate(dashboardProvider);
    _reload();
  }

  Future<void> _delete(RecurringRule r) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.recurringDeleteTitle),
        content: Text(l10n.recurringDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.recurringDelete),
          ),
        ],
      ),
    );
    if (ok == true) {
      final recRepo = await ref.read(recurringRepoProvider.future);
      await recRepo.delete(r.id);
      ref.invalidate(dashboardProvider);
      _reload();
    }
  }

  Future<void> _duplicate(RecurringRule r) async {
    final l10n = AppLocalizations.of(context);
    final recRepo = await ref.read(recurringRepoProvider.future);
    await recRepo.insert(
      RecurringRule(
        categoryId: r.categoryId,
        amountBps: r.amountBps,
        frequency: r.frequency,
        type: r.type,
        activationDay: r.activationDay,
        isActive: r.isActive,
        startDate: r.startDate,
        endDate: r.endDate,
        label: l10n.recurringCopyLabel(r.label ?? l10n.recurringRule),
        isSubscription: r.isSubscription,
        reminderDaysBefore: r.reminderDaysBefore,
      ),
    );
    ref.invalidate(dashboardProvider);
    _reload();
  }

  Future<void> _skipNext(RecurringRule r) async {
    final now = DateTime.now();
    final occ = upcomingOccurrences(r, now, now.add(const Duration(days: 366)));
    if (occ.isEmpty) return;
    final recRepo = await ref.read(recurringRepoProvider.future);
    r.lastGenerated = occ.first;
    await recRepo.update(r);
    ref.invalidate(dashboardProvider);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final app = context.app;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recurringTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editOrCreate(null),
        icon: const Icon(Icons.add),
        label: Text(l10n.recurringNewRule),
      ),
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const ListSkeleton();
          }
          if (snap.hasError) {
            return ErrorState(
              message: l10n.recurringLoadError,
              onRetry: _reload,
            );
          }
          final data = snap.data!;
          final now = DateTime.now();
          final horizon = now.add(const Duration(days: 90));
          final upcoming = <(DateTime, RecurringRule)>[];
          for (final r in data.rules) {
            for (final d in upcomingOccurrences(r, now, horizon)) {
              upcoming.add((d, r));
            }
          }
          upcoming.sort((a, b) => a.$1.compareTo(b.$1));
          final q = _query.toLowerCase();
          final filtered = data.rules.where((r) {
            if (q.isEmpty) return true;
            return (r.label ?? '').toLowerCase().contains(q) ||
                (data.catName[r.categoryId] ?? '').toLowerCase().contains(q);
          }).toList();

          var committed = Decimal.zero;
          for (final r in data.rules) {
            if (!r.isActive || r.type != TransactionType.expense) continue;
            committed += r.frequency == RecurringFrequency.monthly
                ? r.amount
                : r.amount * Decimal.fromInt(2);
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(
              app.spacing.md,
              app.spacing.sm,
              app.spacing.md,
              app.spacing.xxl,
            ),
            children: [
              Card(
                child: Padding(
                  padding: EdgeInsets.all(app.spacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.recurringCommittedPerMonth,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        MoneyFormat.format(committed),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: app.colors.expense,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: app.spacing.sm),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: l10n.recurringSearchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              SizedBox(height: app.spacing.sm),
              Text(
                l10n.recurringRulesCount(filtered.length),
                style: TextStyle(
                  color: app.colors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: app.spacing.sm),
              if (data.rules.isEmpty)
                EmptyState(
                  icon: Icons.autorenew,
                  title: l10n.recurringEmptyTitle,
                  message: l10n.recurringEmptyMessage,
                )
              else
                for (final r in filtered)
                  _RuleCard(
                    rule: r,
                    categoryName:
                        data.catName[r.categoryId] ?? l10n.commonCategory,
                    onToggle: (v) => _toggle(r, v),
                    onEdit: () => _editOrCreate(r),
                    onDelete: () => _delete(r),
                    onDuplicate: () => _duplicate(r),
                    onSkip: () => _skipNext(r),
                  ),
              SizedBox(height: app.spacing.lg),
              Text(
                l10n.recurringUpcomingSection,
                style: TextStyle(
                  color: app.colors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: app.spacing.sm),
              if (upcoming.isEmpty)
                Padding(
                  padding: EdgeInsets.all(app.spacing.md),
                  child: Text(
                    l10n.recurringNoUpcoming,
                    style: TextStyle(color: app.colors.textSecondary),
                  ),
                )
              else
                for (final entry in upcoming)
                  _UpcomingRow(
                    date: entry.$1,
                    rule: entry.$2,
                    categoryName:
                        data.catName[entry.$2.categoryId] ??
                        l10n.commonCategory,
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final RecurringRule rule;
  final String categoryName;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;
  final VoidCallback onSkip;

  const _RuleCard({
    required this.rule,
    required this.categoryName,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final app = context.app;
    final freq = rule.frequency == RecurringFrequency.monthly
        ? l10n.recurringFreqMonthly(rule.activationDay)
        : l10n.recurringFreqBiweekly(rule.activationDay);
    final isIncome = rule.type == TransactionType.income;
    final next = upcomingOccurrences(
      rule,
      DateTime.now(),
      DateTime.now().add(const Duration(days: 366)),
    );
    final nextLabel = next.isEmpty
        ? l10n.recurringNoNextDate
        : l10n.recurringNextDate(
            '${next.first.day}/${next.first.month}/${next.first.year}',
          );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: EdgeInsets.all(app.spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 18,
                    color: isIncome ? app.colors.income : app.colors.expense,
                  ),
                  SizedBox(width: app.spacing.sm),
                  Expanded(
                    child: Text(
                      rule.label ?? categoryName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    MoneyFormat.format(rule.amount),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isIncome ? app.colors.income : app.colors.expense,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              SizedBox(height: app.spacing.xs),
              Text(
                '$categoryName · $freq',
                style: TextStyle(fontSize: 12, color: app.colors.textSecondary),
              ),
              Text(
                nextLabel,
                style: TextStyle(fontSize: 12, color: app.colors.textSecondary),
              ),
              SizedBox(height: app.spacing.xs),
              Row(
                children: [
                  Switch(value: rule.isActive, onChanged: onToggle),
                  Text(
                    rule.isActive ? l10n.commonActive : l10n.recurringInactive,
                    style: TextStyle(
                      fontSize: 12,
                      color: app.colors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'dup') onDuplicate();
                      if (v == 'skip') onSkip();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'dup',
                        child: Text(l10n.recurringDuplicate),
                      ),
                      PopupMenuItem(
                        value: 'skip',
                        child: Text(l10n.recurringSkipNext),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.recurringDelete),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  final DateTime date;
  final RecurringRule rule;
  final String categoryName;

  const _UpcomingRow({
    required this.date,
    required this.rule,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final isIncome = rule.type == TransactionType.income;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: app.spacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              '${date.day}/${date.month}',
              style: TextStyle(fontSize: 12, color: app.colors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              rule.label ?? categoryName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'}${MoneyFormat.format(rule.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isIncome ? app.colors.income : app.colors.expense,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
