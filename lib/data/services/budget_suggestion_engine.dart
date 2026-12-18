import '../models/category.dart';
import '../models/transaction.dart';

/// A suggested budget strategy: bucket per category + monthly amount in BPS.
class BudgetSuggestion {
  final String id;
  final Map<int, String> bucketByCategory;
  final Map<int, int> monthlyAmountBps;

  /// Savings portion that has no category (because the user saves through
  /// Metas, not expense categories). Can be converted into a SavingsGoal.
  final int savingsTargetBps;

  const BudgetSuggestion({
    required this.id,
    required this.bucketByCategory,
    required this.monthlyAmountBps,
    this.savingsTargetBps = 0,
  });

  int totalBps() =>
      monthlyAmountBps.values.fold(0, (sum, amount) => sum + amount);
}

/// Builds automatic 50/30/20-style budget suggestions from the user's own
/// categories and their last 3 months of spending. Pure and deterministic:
/// all money is handled as `int` BPS (never double).
class BudgetSuggestionEngine {
  static const String realist = 'historial';
  static const String rule503020 = 'regla503020';
  static const String conservative = 'conservadora';

  static const _savingsKeys = [
    'ahorro',
    'inversión',
    'inversion',
    'fondo',
    'retiro',
    'emergencia',
    'meta',
  ];
  static const _needsKeys = [
    'hipoteca',
    'alquiler',
    'renta',
    'casa',
    'hogar',
    'servicio',
    'agua',
    'luz',
    'electricidad',
    'gas',
    'internet',
    'teléfono',
    'telefono',
    'celular',
    'supermercado',
    'mercado',
    'comida',
    'salud',
    'farmacia',
    'médico',
    'medico',
    'seguro',
    'transporte',
    'gasolina',
    'combustible',
    'auto',
    'escuela',
    'colegio',
    'universidad',
    'educación',
    'educacion',
    'guardería',
    'guarderia',
    'préstamo',
    'prestamo',
    'cuota',
    'banco',
  ];
  static const _wantsKeys = [
    'restaurante',
    'café',
    'cafe',
    'cine',
    'entretenimiento',
    'viaje',
    'vacacion',
    'compra',
    'ropa',
    'moda',
    'juego',
    'suscripción',
    'suscripcion',
    'streaming',
    'gimnasio',
    'bar',
    'delivery',
    'ocio',
    'regalo',
    'mascota',
  ];

  /// Respects an explicit user bucket; otherwise infers from the category name.
  static String classify(Category c) {
    final preset = c.budgetBucket;
    if (preset == 'nec' || preset == 'gust' || preset == 'ahorro') {
      return preset!;
    }
    final name = c.name.toLowerCase();
    for (final k in _savingsKeys) {
      if (name.contains(k)) return 'ahorro';
    }
    for (final k in _needsKeys) {
      if (name.contains(k)) return 'nec';
    }
    for (final k in _wantsKeys) {
      if (name.contains(k)) return 'gust';
    }
    return 'gust';
  }

  /// Three ready-to-apply strategies. [monthlyIncomeBps] = current month's
  /// income; when 0, only the realistic (history) variant has amounts.
  static List<BudgetSuggestion> suggest({
    required List<Category> categories,
    required List<Transaction> transactions,
    required int monthlyIncomeBps,
    DateTime? now,
    DateTime? periodStart,
    DateTime? periodEnd,
  }) {
    final today = now ?? DateTime.now();
    final start = periodStart ?? DateTime(today.year, today.month - 2, 1);
    final end = periodEnd ?? today;
    final divisor = periodStart != null ? 1 : 3;
    final cats = categories
        .where(
          (c) => c.type == TransactionType.expense && !c.isGroup && c.isActive,
        )
        .toList();
    final avgByCat = <int, int>{};
    for (final cat in cats) {
      var sum = 0;
      for (final t in transactions) {
        if (t.categoryId != cat.id ||
            t.type != TransactionType.expense ||
            t.isTransfer) {
          continue;
        }
        if (t.date.isBefore(start) || t.date.isAfter(end)) continue;
        sum += t.amountBps;
      }
      avgByCat[cat.id] = sum ~/ divisor;
    }
    final buckets = {for (final c in cats) c.id: classify(c)};
    final realistic = BudgetSuggestion(
      id: realist,
      bucketByCategory: Map.of(buckets),
      monthlyAmountBps: Map.of(avgByCat)..removeWhere((_, v) => v <= 0),
    );
    final rule = _allocate(
      id: rule503020,
      categories: cats,
      buckets: buckets,
      avgByCat: avgByCat,
      incomeBps: monthlyIncomeBps,
      shares: const {'nec': 5000, 'gust': 3000, 'ahorro': 2000},
    );
    final conservativeSuggestion = _allocate(
      id: conservative,
      categories: cats,
      buckets: buckets,
      avgByCat: avgByCat,
      incomeBps: monthlyIncomeBps,
      shares: const {'nec': 6000, 'gust': 2500, 'ahorro': 1500},
    );
    return [realistic, rule, conservativeSuggestion];
  }

  static BudgetSuggestion _allocate({
    required String id,
    required List<Category> categories,
    required Map<int, String> buckets,
    required Map<int, int> avgByCat,
    required int incomeBps,
    required Map<String, int> shares,
  }) {
    final amounts = <int, int>{};
    var unassignedSavings = 0;
    if (incomeBps <= 0) {
      return BudgetSuggestion(
        id: id,
        bucketByCategory: Map.of(buckets),
        monthlyAmountBps: amounts,
      );
    }
    for (final entry in shares.entries) {
      final bucket = entry.key;
      final members = categories.where((c) => buckets[c.id] == bucket).toList();
      final target = incomeBps * entry.value ~/ 10000;
      if (members.isEmpty) {
        if (bucket == 'ahorro') unassignedSavings = target;
        continue;
      }
      final weightSum = members.fold<int>(
        0,
        (sum, c) => sum + (avgByCat[c.id] ?? 0),
      );
      for (final c in members) {
        final weight = avgByCat[c.id] ?? 0;
        final share = weightSum > 0
            ? target * weight ~/ weightSum
            : target ~/ members.length;
        if (share > 0) amounts[c.id] = share;
      }
    }
    return BudgetSuggestion(
      id: id,
      bucketByCategory: Map.of(buckets),
      monthlyAmountBps: amounts,
      savingsTargetBps: unassignedSavings,
    );
  }
}
