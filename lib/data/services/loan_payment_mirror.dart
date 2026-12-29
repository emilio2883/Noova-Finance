import 'package:isar_community/isar.dart';

import '../models/loan.dart';
import '../models/loan_payment.dart';
import '../models/transaction.dart';
import '../repositories/category_repo.dart';

/// Opt-in mirror of [LoanPayment]s into Consumo transactions.
///
/// When enabled (Ajustes → Préstamos → "Registrar pagos como gasto"), every
/// loan payment is also written as an expense transaction under the loan's
/// own subcategory (e.g. Prestamo → Hipoteca Casa), linked via
/// `importHash = LOANPAY|<paymentId>` so re-saving a payment updates the same
/// transaction (no duplicates).
class LoanPaymentMirror {
  static const String hashPrefix = 'LOANPAY|';

  static Future<void> sync(Isar isar, LoanPayment p) async {
    final amountBps = p.cuotaBps > 0
        ? p.cuotaBps + p.abonoCapitalBps
        : p.interesRealBps +
              p.feciBps +
              p.seguroBps +
              p.comisionBps +
              p.abonoCapitalBps;
    if (amountBps <= 0) return;

    final loan = await isar.loans.get(p.loanId);
    final cat = await CategoryRepository(isar)
        .ensureLoanSubcategory(loan?.nombre ?? '');

    final description =
        'Pago préstamo${loan?.nombre != null && loan!.nombre.isNotEmpty ? ': ${loan.nombre}' : ''}';
    final hash = '$hashPrefix${p.id}';
    final existing = await isar.transactions
        .filter()
        .importHashEqualTo(hash)
        .findFirst();
    final t =
        existing ??
        Transaction(
          date: p.fecha,
          amountBps: amountBps,
          type: TransactionType.expense,
          categoryId: cat.id,
          description: description,
          importHash: hash,
        );
    t.date = p.fecha;
    t.amountBps = amountBps;
    t.type = TransactionType.expense;
    t.categoryId = cat.id;
    t.description = description;
    t.importHash = hash;
    await isar.writeTxn(() => isar.transactions.put(t));
  }

  /// Removes mirrored transactions when their loan/payments are deleted.
  static Future<void> deleteForPayments(Isar isar, List<int> paymentIds) async {
    if (paymentIds.isEmpty) return;
    await isar.writeTxn(() async {
      for (final id in paymentIds) {
        final t = await isar.transactions
            .filter()
            .importHashEqualTo('$hashPrefix$id')
            .findFirst();
        if (t != null) await isar.transactions.delete(t.id);
      }
    });
  }
}
