import '../models/merchant_rule.dart';
import '../models/transaction.dart';
import '../repositories/merchant_rule_repo.dart';
import '../repositories/transaction_repo.dart';

class CategorizeResult {
  final int? categoryId;
  final int? ruleId;
  CategorizeResult(this.categoryId, this.ruleId);
}

String normalizeMerchant(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[áàä]'), 'a')
    .replaceAll(RegExp(r'[éèë]'), 'e')
    .replaceAll(RegExp(r'[íìï]'), 'i')
    .replaceAll(RegExp(r'[óòö]'), 'o')
    .replaceAll(RegExp(r'[úùü]'), 'u')
    .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Rules-first, history-second categorizer. Returns null when unsure.
class MerchantCategorizer {
  final MerchantRuleRepository _rules;
  final TransactionRepository _txns;
  MerchantCategorizer(this._rules, this._txns);

  Future<CategorizeResult> categorize(String? merchant) async {
    if (merchant == null || merchant.trim().isEmpty) {
      return CategorizeResult(null, null);
    }
    final norm = normalizeMerchant(merchant);
    final rules = await _rules.getAll();
    for (final MerchantRule r in rules) {
      final p = normalizeMerchant(r.pattern);
      if (p.isNotEmpty && (norm.contains(p) || p.contains(norm))) {
        return CategorizeResult(r.categoryId, r.id);
      }
    }
    // History fuzzy: descriptions containing the merchant token.
    final all = await _txns.getAll();
    final counts = <int, int>{};
    for (final t in all) {
      if (t.type != TransactionType.expense) continue;
      final d = normalizeMerchant(t.description ?? '');
      if (d.isEmpty) continue;
      if (d.contains(norm) || norm.contains(d)) {
        counts[t.categoryId] = (counts[t.categoryId] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return CategorizeResult(null, null);
    final best = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return CategorizeResult(best.key, null);
  }
}
