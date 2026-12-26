import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

import '../../shared/ui/error_state.dart';
import '../../shared/ui/skeleton.dart';
import '../../shared/widgets/noova_logo.dart';
import '../../shared/widgets/profile_greeting.dart';
import '../../core/utils/decimal_utils.dart';
import '../goals/goals_providers.dart';
import 'insights.dart';
import '../../core/utils/money_format.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../../shared/widgets/noova_fab.dart';
import '../transaction/quick_add_modal.dart';
import 'providers/dashboard_provider.dart';
import '../retirement/retirement_providers.dart';
import '../capture/capture_providers.dart';
import '../../data/providers.dart';
import 'widgets/saldo_card.dart';
import 'widgets/utilidad_card.dart';
import 'widgets/wealth_cards.dart';
import '../loans/loans_providers.dart';
import '../../shared/widgets/animated_progress_bar.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_radii.dart';
import '../../core/utils/i18n_lite.dart';

/// Home: dynamic finance dashboard — saldo, monthly summary, global budget,
/// and per-category dashboards (bars sorted by spending).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 14,
        title: const NoovaLogoImage(),
        actions: [
          IconButton(
            tooltip: l10n.dashViewAnalysisTooltip,
            icon: const Icon(Icons.insights_outlined),
            onPressed: () => context.push('/charts'),
          ),
          const ProfileGreeting(),
          const SizedBox(width: 12),
        ],
      ),
      floatingActionButton: NoovaFab(
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => const QuickAddModal(),
        ),
      ),
      body: AnimatedSwitcher(
        duration: AppMotion.medium,
        switchInCurve: AppMotion.standardDecelerate,
        switchOutCurve: AppMotion.standardAccelerate,
        child: dashboardAsync.when(
          loading: () => const DashboardSkeleton(),
          error: (e, _) => ErrorState(
            message: l10n.dashLoadError,
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (d) {
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(dashboardProvider),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  SaldoCard(
                    disponibleFormatted: MoneyFormat.format(d.disponible),
                    disponibleValue: d.disponible,
                    saldoFormatted: MoneyFormat.format(d.saldo),
                    pendingFormatted: MoneyFormat.format(d.pendingQuincena),
                    deltaFormatted: MoneyFormat.format(d.saldoDelta.abs()),
                    deltaPositive: d.saldoDelta >= Decimal.zero,
                  ),
                  UtilidadCard(
                    ingresos: MoneyFormat.compact(d.ingresosAnio),
                    gastos: MoneyFormat.compact(d.gastosAnio),
                    utilidad: MoneyFormat.compact(d.utilidadTotalAnio),
                    utilidadPositiva: d.utilidadTotalAnio >= Decimal.zero,
                  ),
                  _InvestmentsCards(cash: d.saldo),
                  const _CaptureInboxCard(),
                  const _RetirementCard(),
                  _InsightsSection(insights: buildInsights(d, l10n)),
                  _UpcomingPaymentsCard(upcoming: d.upcoming7),
                  if (d.globalBudget > Decimal.zero) _GlobalBudgetCard(data: d),
                  const _GoalsSummary(),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/dashboard'),
    );
  }
}

class _GlobalBudgetCard extends StatelessWidget {
  final DashboardData data;
  const _GlobalBudgetCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final pct = data.globalBudget == Decimal.zero
        ? 0
        : (data.globalSpent.shift(4).toBigInt().toInt() * 100) ~/
              data.globalBudget.shift(4).toBigInt().toInt();
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.dashGlobalBudget,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${MoneyFormat.format(data.globalSpent)} / ${MoneyFormat.format(data.globalBudget)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedProgressBar(
              value: (pct / 100).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: AppRadii.standard.brXs,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
              color: pct >= 100
                  ? context.app.colors.expense
                  : pct >= 80
                  ? context.app.colors.warning
                  : context.app.colors.primary,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.dashGlobalBudgetUsed(pct),
              style: TextStyle(
                fontSize: 11,
                color: context.app.colors.textSecondary,
              ),
            ),
            if (data.budgetAlerts.isNotEmpty) ...[
              const SizedBox(height: 6),
              for (final a in data.budgetAlerts)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 15,
                        color: a.exceeded
                            ? context.app.colors.expense
                            : context.app.colors.warning,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.dashBudgetAlert(a.name, a.percent, a.threshold),
                          style: TextStyle(
                            fontSize: 11,
                            color: a.exceeded
                                ? context.app.colors.expense
                                : context.app.colors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Horizontal-free list of insight cards shown under the budget card.
class _InsightsSection extends StatelessWidget {
  final List<Insight> insights;
  const _InsightsSection({required this.insights});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (insights.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l10n.dashSectionInsights,
              style: TextStyle(
                color: context.app.colors.textSecondary,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
          ),
          for (final i in insights) _InsightCard(insight: i),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final Insight insight;
  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final color = switch (insight.tone) {
      InsightTone.positive => c.income,
      InsightTone.negative => c.expense,
      InsightTone.warning => c.warning,
      InsightTone.neutral => c.primary,
    };
    final icon = switch (insight.tone) {
      InsightTone.positive => Icons.trending_up,
      InsightTone.negative => Icons.trending_down,
      InsightTone.warning => Icons.warning_amber_rounded,
      InsightTone.neutral => Icons.insights,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    insight.subtitle,
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact savings-goals summary shown on the dashboard when goals exist.
class _GoalsSummary extends ConsumerWidget {
  const _GoalsSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(savingsGoalsProvider);
    final l10n = AppLocalizations.of(context);
    return async.maybeWhen(
      data: (goals) {
        if (goals.isEmpty) return const SizedBox.shrink();
        final c = context.app.colors;
        final totalTarget = goals.fold<int>(0, (a, g) => a + g.targetBps);
        final totalSaved = goals.fold<int>(0, (a, g) => a + g.savedBps);
        final pct = totalTarget <= 0
            ? 0.0
            : (totalSaved / totalTarget).clamp(0.0, 1.0).toDouble();
        final msgs = <String>[];
        for (final g in goals) {
          final gp = g.targetBps <= 0 ? 0.0 : (g.savedBps / g.targetBps * 100);
          if (gp >= 100) {
            msgs.add(
              g.savedBps > g.targetBps
                  ? l10n.dashGoalExceeded(g.name, gp.round())
                  : l10n.dashGoalReached(g.name),
            );
          } else if (gp >= 75) {
            msgs.add(l10n.dashGoalAlmost(g.name, gp.round()));
          } else if (gp >= 50) {
            msgs.add(l10n.dashGoalProgress(g.name, gp.round()));
          }
        }
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.savings_outlined, size: 18, color: c.income),
                        const SizedBox(width: 6),
                        Text(
                          l10n.dashGoalsTitle,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Text(
                      '${(pct * 100).round()}%',
                      style: TextStyle(
                        color: c.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.dashGoalsOf(
                        MoneyFormat.format(DecimalUtils.fromBps(totalSaved)),
                        MoneyFormat.format(DecimalUtils.fromBps(totalTarget)),
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                    Text(
                      l10n.dashGoalsCount(goals.length),
                      style: TextStyle(fontSize: 11, color: c.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedProgressBar(
                  value: pct,
                  minHeight: 8,
                  borderRadius: AppRadii.standard.brXs,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  color: c.income,
                ),
                if (msgs.isNotEmpty) const SizedBox(height: 8),
                for (final m in msgs)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.emoji_events_outlined,
                          size: 15,
                          color: c.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            m,
                            style: TextStyle(
                              fontSize: 11,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _UpcomingPaymentsCard extends StatefulWidget {
  final List<UpcomingPayment> upcoming;
  const _UpcomingPaymentsCard({required this.upcoming});

  @override
  State<_UpcomingPaymentsCard> createState() => _UpcomingPaymentsCardState();
}

class _UpcomingPaymentsCardState extends State<_UpcomingPaymentsCard> {
  DateTime? _selected;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    final upcoming = widget.upcoming;
    if (upcoming.isEmpty) return const SizedBox.shrink();
    final filtered = _selected == null
        ? upcoming
        : upcoming.where((p) => _sameDay(p.date, _selected!)).toList();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Padding(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.dashSectionUpcoming,
                    style: TextStyle(
                      color: app.colors.textSecondary,
                      fontSize: 11,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (_selected != null)
                  TextButton(
                    key: const ValueKey('upcomingClearFilter'),
                    onPressed: () => setState(() => _selected = null),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      tr(context, 'Ver todo', 'Show all'),
                      style: TextStyle(fontSize: 11, color: app.colors.primary),
                    ),
                  ),
              ],
            ),
            SizedBox(height: app.spacing.xs),
            _UpcomingHeatmap(
              upcoming: upcoming,
              selected: _selected,
              onDayTap: (d) => setState(
                () => _selected = (_selected != null && _sameDay(_selected!, d))
                    ? null
                    : d,
              ),
            ),
            SizedBox(height: app.spacing.xs),
            if (filtered.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: app.spacing.xxs),
                child: Text(
                  tr(context, 'Sin pagos este día.', 'No payments this day.'),
                  style: TextStyle(
                    fontSize: 12,
                    color: app.colors.textSecondary,
                  ),
                ),
              )
            else
              for (final p in filtered)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: app.spacing.xxs),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 46,
                        child: Text(
                          '${p.date.day}/${p.date.month}',
                          style: TextStyle(
                            fontSize: 11,
                            color: app.colors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          p.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${p.isIncome ? '+' : '-'}${MoneyFormat.format(p.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: p.isIncome
                              ? app.colors.income
                              : app.colors.expense,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingHeatmap extends StatelessWidget {
  final List<UpcomingPayment> upcoming;
  final DateTime? selected;
  final ValueChanged<DateTime> onDayTap;
  const _UpcomingHeatmap({
    required this.upcoming,
    required this.selected,
    required this.onDayTap,
  });

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';
  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final perDay = <String, double>{};
    for (final p in upcoming) {
      final d = DateTime(p.date.year, p.date.month, p.date.day);
      perDay[_key(d)] = (perDay[_key(d)] ?? 0) + p.amount.toDouble();
    }
    final maxV = perDay.values.fold<double>(0, (a, b) => a > b ? a : b);
    const wd = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final day = start.add(Duration(days: i));
                final has = perDay.containsKey(_key(day));
                final isSel = selected != null && _sameDay(selected!, day);
                return GestureDetector(
                  onTap: has ? () => onDayTap(day) : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: app.spacing.xxs),
                    child: Column(
                      children: [
                        Container(
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: app.radii.brXs,
                            border: isSel
                                ? Border.all(
                                    color: app.colors.primary,
                                    width: 2,
                                  )
                                : null,
                            color: has
                                ? app.colors.expense.withValues(
                                    alpha:
                                        0.25 +
                                        0.75 *
                                            ((perDay[_key(day)] ?? 0) /
                                                (maxV <= 0 ? 1 : maxV)),
                                  )
                                : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                          ),
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 9,
                              color: has
                                  ? Colors.white
                                  : app.colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          wd[day.weekday - 1],
                          style: TextStyle(
                            fontSize: 9,
                            color: app.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _LoansEntryCard extends StatelessWidget {
  const _LoansEntryCard();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.account_balance_outlined,
          color: app.colors.primary,
        ),
        title: Text(tr(context, 'Préstamos', 'Loans')),
        subtitle: Text(
          tr(
            context,
            'Agrega y controla tus préstamos',
            'Add and manage your loans',
          ),
          style: TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/loans'),
      ),
    );
  }
}

class _InvestmentsCards extends ConsumerWidget {
  final Decimal cash;
  const _InvestmentsCards({required this.cash});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    final invOn = ref.watch(investmentsEnabledProvider);
    final loansOn = ref.watch(loansEnabledProvider);
    final debt = ref
        .watch(loansDebtProvider)
        .maybeWhen(data: (v) => v, orElse: () => Decimal.zero);

    final widgets = <Widget>[];

    if (invOn) {
      final async = ref.watch(portfolioProvider);
      final invValue = async.maybeWhen(
        data: (p) => DecimalUtils.fromBps(p.marketValueBps),
        orElse: () => Decimal.zero,
      );
      async.maybeWhen(
        data: (p) {
          final dayPositive = p.dayChangeBps >= 0;
          final dayTxt =
              '${dayPositive ? '+' : ''}${MoneyFormat.format(DecimalUtils.fromBps(p.dayChangeBps))} '
              '(${dayPositive ? '+' : ''}${p.dayChangePct.toStringAsFixed(2)}%)';
          widgets.add(
            Card(
              child: ListTile(
                leading: Icon(Icons.trending_up, color: app.colors.primary),
                title: Text(l10n.dashInvestments),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dashInvestmentValue(MoneyFormat.format(invValue)),
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      l10n.dashInvestmentToday(dayTxt),
                      style: TextStyle(
                        fontSize: 12,
                        color: dayPositive
                            ? app.colors.income
                            : app.colors.expense,
                      ),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/investments'),
              ),
            ),
          );
        },
        orElse: () {},
      );
      widgets.add(
        NetWorthCard(
          cash: cash,
          invValue: invValue,
          debt: loansOn ? debt : Decimal.zero,
        ),
      );
    }

    if (loansOn) {
      if (debt > Decimal.zero) {
        widgets.add(DebtCard(debt: debt, onTap: () => context.push('/loans')));
      } else {
        widgets.add(const _LoansEntryCard());
      }
    }

    if (widgets.isEmpty) return const SizedBox.shrink();
    return Column(children: widgets);
  }
}

class _CaptureInboxCard extends ConsumerWidget {
  const _CaptureInboxCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref
        .watch(pendingCaptureCountProvider)
        .maybeWhen(data: (v) => v, orElse: () => 0);
    if (pending <= 0) return const SizedBox.shrink();
    final app = context.app;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: ListTile(
        key: const ValueKey('dashboardCaptureInbox'),
        dense: true,
        leading: Icon(
          Icons.account_balance_wallet_outlined,
          color: app.colors.primary,
          size: 22,
        ),
        title: Text(
          tr(context, 'Pagos por confirmar', 'Payments to confirm'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          tr(
            context,
            '$pending captura(s) de Google Wallet',
            '$pending Google Wallet capture(s)',
          ),
          style: TextStyle(fontSize: 11, color: app.colors.textSecondary),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/capture/inbox'),
      ),
    );
  }
}

class _RetirementCard extends ConsumerWidget {
  const _RetirementCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(retirementEnabledProvider)) return const SizedBox.shrink();
    final app = context.app;
    final async = ref.watch(retirementResultProvider);
    return async.maybeWhen(
      data: (r) {
        if (r == null || !r.valid) {
          return Card(
            child: ListTile(
              leading: Icon(
                Icons.beach_access_outlined,
                color: app.colors.primary,
              ),
              title: const Text('Mi Retiro'),
              subtitle: Text(
                tr(
                  context,
                  'Simula y compara productos privados de retiro',
                  'Simulate and compare private retirement products',
                ),
                style: TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/retirement'),
            ),
          );
        }
        return Card(
          child: ListTile(
            leading: Icon(
              Icons.beach_access_outlined,
              color: app.colors.primary,
            ),
            title: const Text('Mi Retiro'),
            subtitle: Text(
              tr(
                context,
                'Preparación ${r.readiness}/100 · Capital proyectado ${MoneyFormat.format(r.capitalProyectado)}',
                'Readiness ${r.readiness}/100 · Projected capital ${MoneyFormat.format(r.capitalProyectado)}',
              ),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/retirement'),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
