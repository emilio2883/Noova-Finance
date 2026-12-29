import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/migrations/loan_categories_migration.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/transaction.dart';

void main() {
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [CategorySchema, TransactionSchema, LoanSchema, LoanPaymentSchema],
      directory: Directory.systemTemp.path,
      name: 'test_loan_cat_migration_${DateTime.now().microsecondsSinceEpoch}',
    );
  });

  setUp(() async => isar.writeTxn(() => isar.clear()));
  tearDownAll(() async => isar.close());

  test(
    'moves legacy loan-payment transactions to the loan subcategory',
    () async {
      final group = Category(name: 'Prestamo', type: TransactionType.expense)
        ..isGroup = true;
      final groupId = await isar.writeTxn(() => isar.categorys.put(group));
      final legacy = Category(
        name: 'Pago de Préstamo',
        type: TransactionType.expense,
      )..importKey = LoanCategoriesMigration.legacyImportKey;
      final legacyId = await isar.writeTxn(() => isar.categorys.put(legacy));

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

      final tx = Transaction(
        date: DateTime(2026, 1, 5),
        amountBps: 85000,
        type: TransactionType.expense,
        categoryId: legacyId,
        description: 'Pago préstamo: Hipoteca Casa',
        importHash: 'LOANPAY|$payId',
      );
      await isar.writeTxn(() => isar.transactions.put(tx));

      await LoanCategoriesMigration.upgrade(isar);

      final moved = (await isar.transactions.where().findAll()).single;
      final sub = await isar.categorys
          .filter()
          .nameEqualTo('Hipoteca Casa')
          .findFirst();
      expect(sub, isNotNull);
      expect(sub!.isGroup, isFalse);
      expect(sub.parentId, groupId);
      expect(moved.categoryId, sub.id);

      final legacyAfter = await isar.categorys.get(legacyId);
      expect(legacyAfter, isNotNull);
      expect(legacyAfter!.isActive, isFalse);
    },
  );
}
