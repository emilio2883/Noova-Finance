import 'package:decimal/decimal.dart';
import 'package:flutter/widgets.dart' show Locale, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../../core/services/notification_service.dart';
import '../../../data/models/category.dart';
import '../../../data/models/recurring_rule.dart';
import '../../../data/models/transaction.dart';
import '../../../data/providers.dart';
import '../../../data/repositories/category_repo.dart';
import '../../dashboard/providers/dashboard_provider.dart';

/// Mutation handlers for transactions.
class TransactionService {
  final Ref _ref;
  TransactionService(this._ref);

  Future<void> insert({
    required DateTime date,
    required Decimal amount,
    required TransactionType type,
    required int categoryId,
    String? description,
    bool isRecurring = false,
    bool isTaxDeductible = false,
    String? cufe,
    String? taxDocumentType,
    RecurringFrequency frequency = RecurringFrequency.monthly,
    int? activationDay,
    DateTime? endDate,
    String? importHash,
  }) async {
    final repo = await _ref.read(transactionRepoProvider.future);
    final amountBps = amount.shift(4).toBigInt().toInt();
    int? ruleId;
    if (isRecurring) {
      final recRepo = await _ref.read(recurringRepoProvider.future);
      ruleId = await recRepo.insert(
        RecurringRule(
          categoryId: categoryId,
          amountBps: amountBps,
          frequency: frequency,
          type: type,
          activationDay: activationDay ?? date.day,
          startDate: date,
          endDate: endDate ?? DateTime(date.year, 12, 31),
          lastGenerated: date,
        ),
      );
    }
    await repo.insert(
      Transaction(
        date: date,
        amountBps: amountBps,
        type: type,
        categoryId: categoryId,
        description: description,
        isRecurring: isRecurring,
        recurringRuleId: ruleId,
        importHash: importHash,
        isTaxDeductible: isTaxDeductible,
        cufe: cufe,
        taxDocumentType: taxDocumentType,
      ),
    );
    refreshDashboard(_ref);

    // Budget alert hook (T050): check thresholds after each expense.
    if (type == TransactionType.expense) {
      await _checkBudgets(categoryId);
    }
  }

  Future<void> update(Transaction t) async {
    final repo = await _ref.read(transactionRepoProvider.future);
    await repo.update(t);
    if (t.recurringRuleId != null) {
      final recRepo = await _ref.read(recurringRepoProvider.future);
      final rule = await recRepo.getById(t.recurringRuleId!);
      if (rule != null) {
        rule.amountBps = t.amountBps;
        rule.type = t.type;
        rule.categoryId = t.categoryId;
        await recRepo.update(rule);
      }
    }
    refreshDashboard(_ref);
  }

  Future<void> delete(int id) async {
    final repo = await _ref.read(transactionRepoProvider.future);
    await repo.delete(id);
    refreshDashboard(_ref);
  }

  Future<void> deleteMany(Iterable<int> ids) async {
    final uniqueIds = ids.toSet();
    if (uniqueIds.isEmpty) return;
    final repo = await _ref.read(transactionRepoProvider.future);
    await repo.deleteMany(uniqueIds);
    refreshDashboard(_ref);
  }

  static const Map<String, List<String>> _deductionNames = {
    'isr': ['ISR', 'Impuesto Sobre la Renta'],
    'social': ['Seguro Social'],
    'education': ['Seguro Educativo'],
  };

  String? _deductionKey(Category? category) {
    if (category == null) return null;
    final importKey = category.importKey?.toLowerCase();
    for (final entry in _deductionNames.entries) {
      if (importKey == 'ded_${entry.key}' ||
          entry.value.any((name) => category.name == name)) {
        return entry.key;
      }
    }
    return null;
  }

  String? _deductionKeyFromDescription(String? description) {
    final text = description?.toLowerCase() ?? '';
    if (text.isEmpty) return null;
    for (final entry in _deductionNames.entries) {
      if (entry.key == 'isr' && text.contains('isr')) return 'isr';
      if (entry.value.any((name) => text.contains(name.toLowerCase()))) {
        return entry.key;
      }
    }
    return null;
  }

  String? _transactionDeductionKey(
    Transaction transaction,
    Map<int, Category> categories,
  ) =>
      _deductionKey(categories[transaction.categoryId]) ??
      _deductionKeyFromDescription(transaction.description);

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Deductions recorded as expense movements on the salary date.
  Future<Map<String, Decimal>> getSalaryDeductions(Transaction salary) async {
    final repo = await _ref.read(transactionRepoProvider.future);
    final catRepo = await _ref.read(categoryRepoProvider.future);
    final cats = {for (final c in await catRepo.getAll()) c.id: c};
    final values = <String, Decimal>{
      'isr': Decimal.zero,
      'social': Decimal.zero,
      'education': Decimal.zero,
    };
    for (final t in await repo.getAll()) {
      if (t.type != TransactionType.expense || !_sameDay(t.date, salary.date)) {
        continue;
      }
      final key = _transactionDeductionKey(t, cats);
      if (key != null) values[key] = values[key]! + t.amount;
    }
    return values;
  }

  /// Reconcile the three salary deductions for [salary]. Existing expense
  /// movements are updated in place; zero values remove them; missing
  /// categories are created under "Impuestos y Deducciones".
  Future<void> saveSalaryDeductions({
    required Transaction salary,
    required Decimal isr,
    required Decimal social,
    required Decimal education,
  }) async {
    final repo = await _ref.read(transactionRepoProvider.future);
    final catRepo = await _ref.read(categoryRepoProvider.future);
    final cats = {for (final c in await catRepo.getAll()) c.id: c};
    final values = {'isr': isr, 'social': social, 'education': education};
    final existing = <String, List<Transaction>>{};
    for (final t in await repo.getAll()) {
      if (t.type != TransactionType.expense || !_sameDay(t.date, salary.date)) {
        continue;
      }
      final key = _transactionDeductionKey(t, cats);
      if (key != null) existing.putIfAbsent(key, () => []).add(t);
    }

    for (final entry in values.entries) {
      final amount = entry.value;
      final matches = existing[entry.key] ?? const <Transaction>[];
      if (amount <= Decimal.zero) {
        for (final t in matches) {
          await repo.delete(t.id);
        }
        continue;
      }
      final amountBps = amount.shift(4).toBigInt().toInt();
      if (matches.isNotEmpty) {
        final primary = matches.first
          ..amountBps = amountBps
          ..date = salary.date
          ..description = _deductionNames[entry.key]!.first;
        await repo.update(primary);
        for (final duplicate in matches.skip(1)) {
          await repo.delete(duplicate.id);
        }
      } else {
        final categoryId = await _ensureDeductionCategory(catRepo, entry.key);
        await repo.insert(
          Transaction(
            date: salary.date,
            amountBps: amountBps,
            type: TransactionType.expense,
            categoryId: categoryId,
            description: _deductionNames[entry.key]!.first,
          ),
        );
      }
    }
    refreshDashboard(_ref);
  }

  Future<int> _ensureDeductionCategory(
    CategoryRepository repo,
    String key,
  ) async {
    final names = _deductionNames[key]!;
    for (final name in names) {
      final existing = await repo.getByImportKey(name);
      if (existing != null) return existing.id;
    }
    final all = await repo.getAll();
    for (final category in all) {
      if (category.type == TransactionType.expense &&
          names.contains(category.name)) {
        return category.id;
      }
    }

    Category? group = await repo.getByImportKey('ded_group_pa');
    if (group == null) {
      group = all
          .where(
            (c) =>
                c.type == TransactionType.expense &&
                c.name == 'Impuestos y Deducciones',
          )
          .firstOrNull;
      group ??= Category(
        name: 'Impuestos y Deducciones',
        type: TransactionType.expense,
        importKey: 'ded_group_pa',
        isGroup: true,
      );
      if (group.id == 0) group.id = await repo.insert(group);
    }
    final display = key == 'isr' ? 'ISR' : names.first;
    return repo.insert(
      Category(
        name: display,
        type: TransactionType.expense,
        importKey: 'ded_$key',
        parentId: group.id,
      ),
    );
  }

  /// Check budgets and fire a notification if the inserted expense
  /// crossed a threshold (spec FR-016/FR-017).
  Future<void> _checkBudgets(int categoryId) async {
    try {
      final checker = await _ref.read(budgetCheckerProvider.future);
      final alerts = await checker.checkQuincena();
      final categoryAlerts = alerts
          .where((a) => a.categoryId == categoryId)
          .toList();
      for (final alert in categoryAlerts) {
        final catRepo = await _ref.read(categoryRepoProvider.future);
        final cat = await catRepo.getById(alert.categoryId);
        final l10n = lookupAppLocalizations(_appLocale());
        final name = cat?.name ?? l10n.commonCategory;
        final body = l10n.notifBudgetBody(name, alert.percentUsed);
        await NotificationService.show(
          id: 100 + alert.categoryId,
          title: alert.exceeded
              ? l10n.notifBudgetExceededTitle
              : l10n.notifBudgetAlertTitle,
          body: body,
          l10n: l10n,
        );
      }
    } catch (_) {
      // Budget check is best-effort: never block transaction saving.
    }
  }
}

final transactionServiceProvider = Provider<TransactionService>((ref) {
  return TransactionService(ref);
});

/// Effective UI locale for text generated outside a widget tree (notifications).
Locale _appLocale() {
  final l = WidgetsBinding.instance.platformDispatcher.locale;
  return Locale(l.languageCode == 'en' ? 'en' : 'es');
}
