import 'package:isar_community/isar.dart';

import '../models/savings_contribution.dart';
import '../models/savings_goal.dart';

/// CRUD + contributions for savings goals.
class SavingsGoalRepository {
  final Isar _isar;
  SavingsGoalRepository(this._isar);

  Future<int> insert(SavingsGoal g) =>
      _isar.writeTxn(() => _isar.savingsGoals.put(g));

  Future<void> update(SavingsGoal g) =>
      _isar.writeTxn(() => _isar.savingsGoals.put(g));

  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.savingsContributions.filter().goalIdEqualTo(id).deleteAll();
      await _isar.savingsGoals.delete(id);
    });
  }

  Future<SavingsGoal?> getById(int id) => _isar.savingsGoals.get(id);

  Future<List<SavingsGoal>> getAll() => _isar.savingsGoals.where().findAll();

  Future<List<SavingsGoal>> getActive() =>
      _isar.savingsGoals.filter().isActiveEqualTo(true).findAll();

  Future<void> addContribution(int id, int amountBps, {DateTime? date}) async {
    final g = await getById(id);
    if (g == null) return;
    await _isar.writeTxn(() async {
      await _isar.savingsContributions.put(SavingsContribution(
        goalId: id,
        amountBps: amountBps,
        date: date ?? DateTime.now(),
      ));
      g.savedBps += amountBps;
      await _isar.savingsGoals.put(g);
    });
  }

  Future<List<SavingsContribution>> getContributions(int goalId) =>
      _isar.savingsContributions
          .filter()
          .goalIdEqualTo(goalId)
          .sortByDateDesc()
          .findAll();

  /// Auto-generate contributions for recurring goals up to [now], honoring
  /// the goal period (per quincena = 2/month, monthly/recurring = 1/month).
  Future<int> generateRecurring({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final nowKey = today.year * 100 + today.month;
    final goals = await getActive();
    var count = 0;
    for (final g in goals) {
      if (!g.isRecurring || g.periodMonths <= 0) continue;
      final monthlyBps = g.targetBps ~/ g.periodMonths;
      if (monthlyBps <= 0) continue;
      final isQuin = g.period == GoalPeriod.quincena;
      final perBps = isQuin ? (monthlyBps ~/ 2) : monthlyBps;
      if (perBps <= 0) continue;

      final existing = await _isar.savingsContributions
          .filter()
          .goalIdEqualTo(g.id)
          .findAll();
      int mkey(DateTime d, int half) => d.year * 10000 + d.month * 10 + half;
      final have = <int>{};
      for (final c in existing) {
        final half = c.date.day <= 15 ? 1 : 2;
        have.add(
            isQuin ? mkey(c.date, half) : c.date.year * 100 + c.date.month);
      }

      var y = 0, m = 0;
      if (g.lastAutoMonth == 0) {
        y = today.year;
        m = today.month;
      } else {
        y = g.lastAutoMonth ~/ 100;
        m = g.lastAutoMonth % 100;
        m++;
        if (m > 12) {
          m = 1;
          y++;
        }
      }
      while (y * 100 + m <= nowKey) {
        if (isQuin) {
          for (final slot in [1, 2]) {
            final d = DateTime(y, m, slot == 1 ? 1 : 16);
            if (d.isAfter(today)) continue;
            if (!have.contains(mkey(d, slot))) {
              await addContribution(g.id, perBps, date: d);
              have.add(mkey(d, slot));
              count++;
            }
          }
        } else {
          if (!have.contains(y * 100 + m)) {
            await addContribution(g.id, perBps, date: DateTime(y, m, 1));
            have.add(y * 100 + m);
            count++;
          }
        }
        m++;
        if (m > 12) {
          m = 1;
          y++;
        }
      }
      final fresh = await getById(g.id);
      if (fresh != null) {
        fresh.lastAutoMonth = nowKey;
        await update(fresh);
      }
    }
    return count;
  }

  Future<void> deleteContribution(int goalId, SavingsContribution c) async {
    final g = await getById(goalId);
    await _isar.writeTxn(() async {
      await _isar.savingsContributions.delete(c.id);
      if (g != null) {
        g.savedBps -= c.amountBps;
        if (g.savedBps < 0) g.savedBps = 0;
        await _isar.savingsGoals.put(g);
      }
    });
  }
}
