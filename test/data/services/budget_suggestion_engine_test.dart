import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/services/budget_suggestion_engine.dart';

Category _cat(int id, String name, {String? bucket}) =>
    Category(name: name, type: TransactionType.expense)
      ..id = id
      ..budgetBucket = bucket;

void main() {
  final now = DateTime(2026, 6, 15);
  final cats = [
    _cat(1, 'Supermercado'),
    _cat(2, 'Restaurantes'),
    _cat(3, 'Ahorro Emergencia'),
  ];
  final txns = [
    for (final cat in cats)
      for (var m = 4; m <= 6; m++)
        Transaction(
          date: DateTime(2026, m, 10),
          amountBps: 10000,
          type: TransactionType.expense,
          categoryId: cat.id,
        ),
  ];

  test('clasifica por nombre y respeta bucket explícito', () {
    expect(BudgetSuggestionEngine.classify(cats[0]), 'nec');
    expect(BudgetSuggestionEngine.classify(cats[1]), 'gust');
    expect(BudgetSuggestionEngine.classify(cats[2]), 'ahorro');
    expect(
      BudgetSuggestionEngine.classify(_cat(9, 'Supermercado', bucket: 'gust')),
      'gust',
    );
  });

  test('realista usa promedio mensual de los últimos 3 meses', () {
    final s = BudgetSuggestionEngine.suggest(
      categories: cats,
      transactions: txns,
      monthlyIncomeBps: 0,
      now: now,
    ).firstWhere((x) => x.id == BudgetSuggestionEngine.realist);
    expect(s.monthlyAmountBps[1], 10000); // 30000 / 3
    expect(s.monthlyAmountBps[2], 10000);
    expect(s.monthlyAmountBps[3], 10000);
  });

  test('regla 50/30/20 reparte el ingreso por bucket', () {
    final s = BudgetSuggestionEngine.suggest(
      categories: cats,
      transactions: txns,
      monthlyIncomeBps: 10000000, // $1,000.00
      now: now,
    ).firstWhere((x) => x.id == BudgetSuggestionEngine.rule503020);
    expect(s.monthlyAmountBps[1], 5000000); // 50%
    expect(s.monthlyAmountBps[2], 3000000); // 30%
    expect(s.monthlyAmountBps[3], 2000000); // 20%
    expect(s.totalBps(), 10000000);
  });

  test('conservadora usa 60/25/15', () {
    final s = BudgetSuggestionEngine.suggest(
      categories: cats,
      transactions: txns,
      monthlyIncomeBps: 10000000,
      now: now,
    ).firstWhere((x) => x.id == BudgetSuggestionEngine.conservative);
    expect(s.monthlyAmountBps[1], 6000000);
    expect(s.monthlyAmountBps[2], 2500000);
    expect(s.monthlyAmountBps[3], 1500000);
  });

  test('sin categorías de ahorro, la porción va a savingsTargetBps', () {
    final noSavings = [_cat(1, 'Supermercado'), _cat(2, 'Restaurantes')];
    final s = BudgetSuggestionEngine.suggest(
      categories: noSavings,
      transactions: txns.where((t) => t.categoryId != 3).toList(),
      monthlyIncomeBps: 10000000,
      now: now,
    ).firstWhere((x) => x.id == BudgetSuggestionEngine.rule503020);
    expect(s.savingsTargetBps, 2000000); // 20% sin categoría de ahorro
    expect(s.totalBps(), 8000000); // solo necesidades + gustos asignados

    final c = BudgetSuggestionEngine.suggest(
      categories: noSavings,
      transactions: txns.where((t) => t.categoryId != 3).toList(),
      monthlyIncomeBps: 10000000,
      now: now,
    ).firstWhere((x) => x.id == BudgetSuggestionEngine.conservative);
    expect(c.savingsTargetBps, 1500000); // 15%
  });
}
