import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/services/loan_payment_mirror.dart';

void main() {
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [CategorySchema, TransactionSchema, LoanSchema, LoanPaymentSchema],
      directory: Directory.systemTemp.path,
      name: 'test_loan_mirror_${DateTime.now().microsecondsSinceEpoch}',
    );
  });

  setUp(() async => isar.writeTxn(() => isar.clear()));
  tearDownAll(() async => isar.close());

  test(
    'sync uses the loan subcategory under the existing loan group',
    () async {
      final group = Category(name: 'Prestamos', type: TransactionType.expense)
        ..isGroup = true;
      final groupId = await isar.writeTxn(() => isar.categorys.put(group));
      final loanId = await isar.writeTxn(
        () => isar.loans.put(
          Loan(nombre: 'Hipoteca Casa', principalBps: 10000000),
        ),
      );
      final pay = LoanPayment(
        loanId: loanId,
        fecha: DateTime(2026, 1, 5),
        cuotaBps: 85000,
        origen: OrigenPago.manual,
      );
      final payId = await isar.writeTxn(() => isar.loanPayments.put(pay));
      pay.id = payId;

      await LoanPaymentMirror.sync(isar, pay);
      var txns = await isar.transactions.where().findAll();
      expect(txns.length, 1);
      expect(txns.single.type, TransactionType.expense);
      expect(txns.single.amountBps, 85000);

      final sub = await isar.categorys
          .filter()
          .nameEqualTo('Hipoteca Casa')
          .findFirst();
      expect(sub, isNotNull);
      expect(sub!.isGroup, isFalse);
      expect(sub.parentId, groupId);
      expect(txns.single.categoryId, sub.id);

      // Re-saving the same payment updates the single linked transaction.
      pay.cuotaBps = 90000;
      await LoanPaymentMirror.sync(isar, pay);
      txns = await isar.transactions.where().findAll();
      expect(txns.length, 1);
      expect(txns.single.amountBps, 90000);

      // Deleting the payment deletes its mirrored expense.
      await LoanPaymentMirror.deleteForPayments(isar, [payId]);
      expect(await isar.transactions.where().findAll(), isEmpty);
    },
  );

  test(
    'sync creates the Prestamo group + loan subcategory when missing',
    () async {
      final loanId = await isar.writeTxn(
        () => isar.loans.put(Loan(nombre: 'Auto Nuevo', principalBps: 5000000)),
      );
      final pay = LoanPayment(
        loanId: loanId,
        fecha: DateTime(2026, 2, 5),
        cuotaBps: 50000,
        origen: OrigenPago.manual,
      );
      final payId = await isar.writeTxn(() => isar.loanPayments.put(pay));
      pay.id = payId;

      await LoanPaymentMirror.sync(isar, pay);

      final group = await isar.categorys
          .filter()
          .isGroupEqualTo(true)
          .and()
          .nameEqualTo('Prestamo')
          .findFirst();
      expect(group, isNotNull);
      final sub = await isar.categorys
          .filter()
          .nameEqualTo('Auto Nuevo')
          .findFirst();
      expect(sub, isNotNull);
      expect(sub!.parentId, group!.id);
    },
  );
}
