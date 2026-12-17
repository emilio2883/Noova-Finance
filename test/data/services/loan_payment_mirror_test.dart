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

  test('sync creates one linked expense and updates it without duplicating',
      () async {
    final group = Category(name: 'Prestamos', type: TransactionType.expense)
      ..isGroup = true;
    final groupId = await isar.writeTxn(() => isar.categorys.put(group));
    final loanId = await isar.writeTxn(() =>
        isar.loans.put(Loan(nombre: 'Hipoteca Casa', principalBps: 10000000)));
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
    expect(txns.single.categoryId, isPositive);
    final cat = await isar.categorys
        .filter()
        .importKeyEqualTo(LoanPaymentMirror.categoryImportKey)
        .findFirst();
    expect(cat, isNotNull);
    expect(cat!.parentId, groupId);

    // Re-saving the same payment updates the single linked transaction.
    pay.cuotaBps = 90000;
    await LoanPaymentMirror.sync(isar, pay);
    txns = await isar.transactions.where().findAll();
    expect(txns.length, 1);
    expect(txns.single.amountBps, 90000);

    // Deleting the payment deletes its mirrored expense.
    await LoanPaymentMirror.deleteForPayments(isar, [payId]);
    expect(await isar.transactions.where().findAll(), isEmpty);
  });
}
