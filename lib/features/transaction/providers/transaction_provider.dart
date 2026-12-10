import 'package:decimal/decimal.dart';
import 'package:flutter/widgets.dart' show Locale, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/models/recurring_rule.dart';
import '../../../data/models/transaction.dart';
import '../../../data/providers.dart';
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
      ruleId = await recRepo.insert(RecurringRule(
        categoryId: categoryId,
        amountBps: amountBps,
        frequency: frequency,
        type: type,
        activationDay: activationDay ?? date.day,
        startDate: date,
        endDate: endDate ?? DateTime(date.year, 12, 31),
        lastGenerated: date,
      ));
    }
    await repo.insert(Transaction(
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
    ));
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

  /// Check budgets and fire a notification if the inserted expense
  /// crossed a threshold (spec FR-016/FR-017).
  Future<void> _checkBudgets(int categoryId) async {
    try {
      final checker = await _ref.read(budgetCheckerProvider.future);
      final alerts = await checker.checkQuincena();
      final categoryAlerts =
          alerts.where((a) => a.categoryId == categoryId).toList();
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
