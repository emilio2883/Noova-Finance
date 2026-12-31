import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/services/notification_service.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/recurring_rule.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../shared/ui/empty_state.dart';
import '../../shared/ui/loading_state.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../recurring/recurring_editor_sheet.dart';
import '../recurring/recurring_screen.dart' show upcomingOccurrences;
import 'subscriptions_logic.dart';

class _Data {
  final List<RecurringRule> subs;
  final Map<int, String> catName;
  _Data(this.subs, this.catName);
}

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  late Future<_Data> _future;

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
    return _Data(rules.where((r) => r.isSubscription).toList(), {
      for (final c in cats) c.id: c.name,
    });
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _scheduleFor(RecurringRule r) async {
    if (!r.isActive) return;
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final occ = upcomingOccurrences(r, now, now.add(const Duration(days: 366)));
    if (occ.isEmpty) return;
    final when = occ.first.subtract(Duration(days: r.reminderDaysBefore));
    try {
      await NotificationService.scheduleBillReminder(
        id: 2000 + r.id,
        when: when,
        title: l10n.subsPaymentScheduled,
        body:
            '${r.label ?? l10n.subsFallbackLabel} · ${r.type == TransactionType.expense ? l10n.subsCharge : l10n.commonIncome}',
        l10n: l10n,
      );
    } catch (_) {}
  }

  Future<void> _editOrCreate(RecurringRule? rule) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.92,
        child: RecurringEditorSheet(rule: rule, isSubscription: true),
      ),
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
    if (v) await _scheduleFor(r);
    ref.invalidate(dashboardProvider);
    _reload();
  }

  Future<void> _delete(RecurringRule r) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.subsDeleteTitle),
        content: Text(l10n.subsDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.subsDeleteButton),
          ),
        ],
      ),
    );
    if (ok == true) {
      final recRepo = await ref.read(recurringRepoProvider.future);
      final txnRepo = await ref.read(transactionRepoProvider.future);
      final all = await txnRepo.getAll();
      for (final t in all.where((t) => t.recurringRuleId == r.id)) {
        await txnRepo.delete(t.id);
      }
      await recRepo.delete(r.id);
      ref.invalidate(dashboardProvider);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.subsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editOrCreate(null),
        icon: const Icon(Icons.add),
        label: Text(l10n.subsNew),
      ),
      bottomNavigationBar: const MainNavBar(location: '/subscriptions'),
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const LoadingState();
          }
          final data = snap.data!;
          final monthly = subscriptionsMonthlyTotal(data.subs);
          final annual = subscriptionsAnnualTotal(data.subs);
          final counts = <String, int>{};
          for (final s in data.subs) {
            final k = (s.label ?? '').toLowerCase().trim();
            if (k.isNotEmpty) counts[k] = (counts[k] ?? 0) + 1;
          }
          final dupNames = counts.entries
              .where((e) => e.value > 1)
              .map((e) => e.key)
              .toList();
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
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat(
                        app,
                        l10n.subsTotalMonthly,
                        MoneyFormat.format(monthly),
                      ),
                      _stat(
                        app,
                        l10n.subsAnnualProjection,
                        MoneyFormat.format(annual),
                      ),
                    ],
                  ),
                ),
              ),
              if (dupNames.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: app.spacing.sm),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(app.spacing.md),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: app.colors.warning,
                            size: 18,
                          ),
                          SizedBox(width: app.spacing.sm),
                          Expanded(
                            child: Text(
                              l10n.subsPossibleDuplicates(dupNames.join(', ')),
                              style: TextStyle(
                                fontSize: 12,
                                color: app.colors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              SizedBox(height: app.spacing.md),
              Text(
                l10n.subsListHeader(data.subs.length),
                style: TextStyle(
                  color: app.colors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: app.spacing.sm),
              if (data.subs.isEmpty)
                EmptyState(
                  icon: Icons.subscriptions_outlined,
                  title: l10n.subsEmptyTitle,
                  message: l10n.subsEmptyMessage,
                )
              else
                for (final r in data.subs)
                  _SubCard(
                    rule: r,
                    categoryName:
                        data.catName[r.categoryId] ?? l10n.commonCategory,
                    onToggle: (v) => _toggle(r, v),
                    onEdit: () => _editOrCreate(r),
                    onDelete: () => _delete(r),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(AppTheme app, String label, String value) => Column(
    children: [
      Text(
        label.toUpperCase(),
        style: TextStyle(color: app.colors.textSecondary, fontSize: 10),
      ),
      SizedBox(height: app.spacing.xxs),
      Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ],
  );
}

class _SubCard extends StatelessWidget {
  final RecurringRule rule;
  final String categoryName;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SubCard({
    required this.rule,
    required this.categoryName,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final next = upcomingOccurrences(
      rule,
      now,
      now.add(const Duration(days: 366)),
    );
    final freq = rule.frequency == RecurringFrequency.monthly
        ? l10n.commonMonthly
        : l10n.commonBiweekly;
    final nextLabel = next.isEmpty
        ? l10n.subsNoNext
        : '${next.first.day}/${next.first.month}/${next.first.year}';
    return Card(
      child: ListTile(
        onTap: onEdit,
        leading: Icon(Icons.subscriptions_outlined, color: app.colors.primary),
        title: Text(
          rule.label ?? categoryName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${l10n.subsSubtitle(categoryName, freq, nextLabel)}'
          '${rule.reminderDaysBefore > 0 ? l10n.subsReminderSuffix(rule.reminderDaysBefore) : ''}'
          '${rule.isActive ? '' : l10n.subsPausedSuffix}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              MoneyFormat.format(rule.amount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Switch(value: rule.isActive, onChanged: onToggle),
            IconButton(
              icon: Icon(Icons.delete_outline, color: app.colors.expense),
              onPressed: onDelete,
              tooltip: l10n.subsDeleteButton,
            ),
          ],
        ),
      ),
    );
  }
}
