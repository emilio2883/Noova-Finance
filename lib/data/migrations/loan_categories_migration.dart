import 'package:isar_community/isar.dart';

import '../models/category.dart';
import '../models/loan.dart';
import '../models/loan_payment.dart';
import '../models/transaction.dart';
import '../repositories/category_repo.dart';

/// One-time migration: moves legacy "Pago de Préstamo" mirrored transactions
/// into the loan's own subcategory (Prestamo → `loanName`) so that reports
/// ("Gastos por Categorías" / "Consumo") group every payment under its loan.
///
/// Only transactions still attached to the legacy `__loan_payment__` category
/// are touched; user-reclassified transactions are left intact. The legacy
/// category is hidden when it has no remaining transactions.
class LoanCategoriesMigration {
  const LoanCategoriesMigration._();

  static const int targetVersion = 6;
  static const String legacyImportKey = '__loan_payment__';

  static Future<void> upgrade(Isar isar) async {
    final legacy = await isar.categorys
        .filter()
        .importKeyEqualTo(legacyImportKey)
        .findFirst();
    if (legacy == null) return;

    final repo = CategoryRepository(isar);
    final txns = await isar.transactions
        .filter()
        .categoryIdEqualTo(legacy.id)
        .findAll();
    for (final t in txns) {
      final hash = t.importHash;
      if (hash == null || !hash.startsWith('LOANPAY|')) continue;
      final pid = int.tryParse(hash.substring('LOANPAY|'.length));
      if (pid == null) continue;
      final payment = await isar.loanPayments.get(pid);
      if (payment == null) continue;
      final loan = await isar.loans.get(payment.loanId);
      final cat = await repo.ensureLoanSubcategory(loan?.nombre ?? '');
      if (t.categoryId == cat.id) continue;
      t.categoryId = cat.id;
      await isar.writeTxn(() => isar.transactions.put(t));
    }

    final remaining = await isar.transactions
        .filter()
        .categoryIdEqualTo(legacy.id)
        .count();
    if (remaining == 0) {
      legacy.isActive = false;
      await isar.writeTxn(() => isar.categorys.put(legacy));
    }
  }
}
