import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/budget.dart';
import '../../../data/models/category.dart';
import '../../charts/comparatives.dart';
import '../../../shared/widgets/period_selector.dart';
import '../../../data/models/recurring_rule.dart';
import '../../../data/models/savings_contribution.dart';
import '../../../data/models/transaction.dart';
import '../../../data/providers.dart';
import '../../../core/utils/decimal_utils.dart';
import '../../../data/services/saldo_calculator.dart';

/// Spending + budget for a subcategory.
class ChildSpend {
  final Category category;
  final Decimal spent; // month spend (display)
  final Decimal budget; // amount set for its period; 0 if none
  final Decimal spentForBudget; // spend in the budget's own period
  ChildSpend({
    required this.category,
    required this.spent,
    required this.budget,
    required this.spentForBudget,
  });

  int get percentUsed {
    if (budget == Decimal.zero) return 0;
    return (spentForBudget.shift(4).toBigInt().toInt() * 100) ~/
        budget.shift(4).toBigInt().toInt();
  }
}

/// Spending + budget rollup for a principal category.
class CategorySpend {
  final Category parent;
  final Decimal total;
  final Decimal budget;
  final List<ChildSpend> children;

  CategorySpend({
    required this.parent,
    required this.total,
    required this.budget,
    required this.children,
  });

  int get percentUsed {
    if (budget == Decimal.zero) return 0;
    return (total.shift(4).toBigInt().toInt() * 100) ~/
        budget.shift(4).toBigInt().toInt();
  }

  bool get hasBudget => budget > Decimal.zero;
}

/// A scheduled recurring/subscription payment in the next days.
class UpcomingPayment {
  final DateTime date;
  final String label;
  final Decimal amount;
  final bool isIncome;
  UpcomingPayment(this.date, this.label, this.amount, this.isIncome);
}

/// A budget whose threshold was reached this quincena.
class BudgetAlert {
  final String name;
  final int percent;
  final int threshold;
  final bool exceeded;
  BudgetAlert({
    required this.name,
    required this.percent,
    required this.threshold,
    required this.exceeded,
  });
}

/// Aggregated dashboard state.
class DashboardData {
  final Decimal saldo;
  final Decimal ingresosMes;
  final Decimal gastosMes;
  final Decimal utilidadMes;
  final Decimal ingresosAnio;
  final Decimal gastosAnio;
  final Decimal utilidadAnio;
  final List<BudgetAlert> budgetAlerts;
  final Decimal ahorroMetasAnio;
  final Decimal utilidadTotalAnio;
  final List<CategorySpend> categorySpending; // sorted desc by total
  final Decimal globalBudget;
  final Decimal globalSpent; // spent within budgeted categories this quincena
  final List<Transaction> recent;
  final Decimal disponible;
  final Decimal pendingQuincena;
  final Decimal saldoDelta;
  final List<UpcomingPayment> upcoming7;
  final ComparativesResult comparatives;

  /// Whether the app has any transactions (Home hides empty-only sections).
  final bool hasTransactions;

  DashboardData({
    required this.saldo,
    required this.ingresosMes,
    required this.gastosMes,
    required this.utilidadMes,
    required this.ingresosAnio,
    required this.gastosAnio,
    required this.utilidadAnio,
    required this.budgetAlerts,
    required this.ahorroMetasAnio,
    required this.utilidadTotalAnio,
    required this.categorySpending,
    required this.globalBudget,
    required this.globalSpent,
    required this.recent,
    required this.disponible,
    required this.pendingQuincena,
    required this.saldoDelta,
    required this.upcoming7,
    required this.comparatives,
    required this.hasTransactions,
  });
}

/// Recomputes on every mutation.
final dashboardProvider = FutureProvider.autoDispose<DashboardData>((
  ref,
) async {
  final txnRepo = await ref.watch(transactionRepoProvider.future);
  final catRepo = await ref.watch(categoryRepoProvider.future);
  final allCats = await catRepo.getAll();
  final budgetRepo = await ref.watch(budgetRepoProvider.future);

  final now = DateTime.now();
  final all = await txnRepo.getAll();
  final saldoNow = SaldoCalculator.saldo(all, now);
  final monthStart = QuincenaUtils.monthStart(now);
  final monthEnd = QuincenaUtils.monthEnd(now);
  final yStart = QuincenaUtils.yearStart(now);
  final yEnd = QuincenaUtils.yearEnd(now);

  final budgets = await budgetRepo.getActive();
  final budgetById = <int, Budget>{for (final b in budgets) b.categoryId: b};

  // Expense totals per category: month (Inicio) and current quincena (budgets).
  final spentByCat = SaldoCalculator.gastosPorCategoria(
    all,
    monthStart,
    monthEnd,
  );
  final spentQuinByCat = SaldoCalculator.gastosPorCategoria(
    all,
    QuincenaUtils.quincenaStart(now),
    QuincenaUtils.quincenaEnd(now),
  );

  Decimal spentFor(Budget b) => b.period == BudgetPeriod.quincena
      ? (spentQuinByCat[b.categoryId] ?? Decimal.zero)
      : (spentByCat[b.categoryId] ?? Decimal.zero);

  // Build principal rollups.
  final principals = await catRepo.getTopLevel(TransactionType.expense);
  final nameById = <int, String>{};
  for (final c in allCats) {
    nameById[c.id] = c.name;
  }
  final categorySpending = <CategorySpend>[];
  Decimal globalBudget = Decimal.zero;
  Decimal globalSpent = Decimal.zero;

  for (final p in principals) {
    nameById[p.id] = p.name;
    final children = await catRepo.getChildren(p.id);
    for (final ch in children) {
      nameById[ch.id] = ch.name;
    }
    final childSpends = <ChildSpend>[];
    var total = spentByCat[p.id] ?? Decimal.zero;
    var budgetTotal = Decimal.zero;

    for (final child in children) {
      final spent = spentByCat[child.id] ?? Decimal.zero;
      final b = budgetById[child.id];
      final budget = b?.amountPerQuincena ?? Decimal.zero;
      final spentForBudget = b == null ? Decimal.zero : spentFor(b);
      childSpends.add(
        ChildSpend(
          category: child,
          spent: spent,
          budget: budget,
          spentForBudget: spentForBudget,
        ),
      );
      total += spent;
      budgetTotal += budget;
      if (b != null && budget > Decimal.zero) {
        globalBudget += b.period == BudgetPeriod.quincena
            ? budget * Decimal.fromInt(2)
            : budget;
        globalSpent += spent;
      }
    }
    final parentBudget = budgetById[p.id];
    if (parentBudget != null && parentBudget.amountPerQuincena > Decimal.zero) {
      budgetTotal += parentBudget.amountPerQuincena;
      globalBudget += parentBudget.period == BudgetPeriod.quincena
          ? parentBudget.amountPerQuincena * Decimal.fromInt(2)
          : parentBudget.amountPerQuincena;
      globalSpent += spentByCat[p.id] ?? Decimal.zero;
    }

    categorySpending.add(
      CategorySpend(
        parent: p,
        total: total,
        budget: budgetTotal,
        children: childSpends,
      ),
    );
  }

  // Dynamic ordering: highest spending first.
  categorySpending.sort((a, b) => b.total.compareTo(a.total));

  // Savings goals contributions in the current year (added to utilidad).
  final isar = await ref.watch(isarProvider.future);
  final allContribs = await isar.savingsContributions.where().findAll();
  final yearContribs = allContribs.where(
    (c) => !c.date.isBefore(yStart) && !c.date.isAfter(yEnd),
  );
  final ahorroMetasAnio = DecimalUtils.fromBps(
    yearContribs.fold<int>(0, (a, c) => a + c.amountBps),
  );

  // Pending commitments for current quincena + next-7-days agenda.
  final activeRules = await isar.recurringRules
      .filter()
      .isActiveEqualTo(true)
      .findAll();
  final today = DateTime(now.year, now.month, now.day);
  final qEndDay = QuincenaUtils.quincenaEnd(now);
  var pending = Decimal.zero;
  for (final r in activeRules) {
    if (r.type != TransactionType.expense) continue;
    pending +=
        r.amount * Decimal.fromInt(_ruleOccurrences(r, today, qEndDay).length);
  }
  final disponible = saldoNow - pending;
  final prevQEnd = QuincenaUtils.quincenaStart(now)
      .subtract(const Duration(days: 1));
  final saldoDelta = saldoNow - SaldoCalculator.saldo(all, prevQEnd);
  final in7 = today.add(
    const Duration(days: 30),
  ); // 30-day horizon so monthly loan cuotas/recurring show
  final upcoming = <UpcomingPayment>[];
  for (final r in activeRules) {
    for (final d in _ruleOccurrences(r, today, in7)) {
      upcoming.add(
        UpcomingPayment(
          d,
          r.label ?? nameById[r.categoryId] ?? '—',
          r.amount,
          r.type == TransactionType.income,
        ),
      );
    }
  }
  upcoming.sort((a, b) => a.date.compareTo(b.date));

  final comparatives = buildComparatives(
    all,
    {for (final c in allCats) c.id: c},
    PeriodView.mes,
    now,
  );

  // Budget threshold alerts — compare spend for the budget's own period.
  final budgetAlerts = <BudgetAlert>[];
  for (final b in budgets) {
    if (b.amountPerQuincenaBps == 0) continue;
    final spent = spentFor(b);
    final pct =
        (spent.shift(4).toBigInt().toInt() * 100) ~/ b.amountPerQuincenaBps;
    if (pct >= b.alertThreshold && b.alertThreshold > 0) {
      budgetAlerts.add(
        BudgetAlert(
          name: nameById[b.categoryId] ?? '—',
          percent: pct,
          threshold: b.alertThreshold,
          exceeded: pct >= 100,
        ),
      );
    }
  }

  final recent = await txnRepo.getRecent(limit: 15);

  return DashboardData(
    saldo: saldoNow,
    ingresosMes: SaldoCalculator.ingresos(all, monthStart, monthEnd),
    gastosMes: SaldoCalculator.gastos(all, monthStart, monthEnd),
    utilidadMes: SaldoCalculator.utilidad(all, monthStart, monthEnd),
    ingresosAnio: SaldoCalculator.ingresos(all, yStart, yEnd),
    gastosAnio: SaldoCalculator.gastos(all, yStart, yEnd),
    utilidadAnio: SaldoCalculator.utilidad(all, yStart, yEnd),
    budgetAlerts: budgetAlerts,
    ahorroMetasAnio: ahorroMetasAnio,
    utilidadTotalAnio:
        SaldoCalculator.utilidad(all, yStart, yEnd) + ahorroMetasAnio,
    categorySpending: categorySpending,
    globalBudget: globalBudget,
    globalSpent: globalSpent,
    recent: recent,
    disponible: disponible,
    pendingQuincena: pending,
    saldoDelta: saldoDelta,
    upcoming7: upcoming,
    comparatives: comparatives,
    hasTransactions: all.isNotEmpty,
  );
});

/// Invalidate the dashboard after any mutation.
void refreshDashboard(Ref ref) {
  ref.invalidate(dashboardProvider);
}

/// Occurrences of [r] within [from, to] (day granularity).
List<DateTime> _ruleOccurrences(RecurringRule r, DateTime from, DateTime to) {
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
