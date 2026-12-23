import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/budget.dart';
import 'package:noova_finance/data/models/card_account.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/merchant_rule.dart';
import 'package:noova_finance/data/models/pending_capture.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/category_repo.dart';
import 'package:noova_finance/data/repositories/merchant_rule_repo.dart';
import 'package:noova_finance/data/repositories/pending_capture_repo.dart';
import 'package:noova_finance/data/repositories/transaction_repo.dart';
import 'package:noova_finance/data/services/merchant_categorizer.dart';
import 'package:noova_finance/data/services/notification_capture_service.dart';
import 'package:noova_finance/features/transaction/providers/transaction_provider.dart';

void main() {
  late Isar isar;
  late ProviderContainer container;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    isar = await Isar.open(
      [
        PendingCaptureSchema,
        MerchantRuleSchema,
        CardAccountSchema,
        TransactionSchema,
        BudgetSchema,
        CategorySchema,
      ],
      directory: Directory.systemTemp.path,
      name: 'test_capture_flow_${DateTime.now().microsecondsSinceEpoch}',
    );
    container = ProviderContainer(
      overrides: [isarProvider.overrideWith((ref) async => isar)],
    );
  });

  tearDown(() async {
    try {
      container.dispose();
    } catch (_) {}
    await isar.close(deleteFromDisk: true);
  });

  test(
    'approve creates one transaction and removes pending; idempotent',
    () async {
      final pendingRepo = PendingCaptureRepository(isar);
      final ruleRepo = MerchantRuleRepository(isar);
      final catRepo = CategoryRepository(isar);
      final txnRepo = TransactionRepository(isar);
      final svc = NotificationCaptureService(
        pendingRepo,
        ruleRepo,
        catRepo,
        txnRepo,
        container.read(transactionServiceProvider),
        MerchantCategorizer(ruleRepo, txnRepo),
      );
      final pending = PendingCapture(
        merchant: 'Starbucks',
        amountBps: 123400,
        dedupeHash: 'hash_123',
        confidence: 1,
      );
      pending.capturedAt = DateTime(2026, 1, 2, 10, 0);
      await pendingRepo.insert(pending);
      final first = await svc.approve(
        pending,
        amountBps: 123400,
        categoryId: 5,
        description: 'Starbucks',
      );
      expect(first, isTrue);
      final txns = await txnRepo.getAll();
      expect(txns.length, 1);
      expect(txns.first.amountBps, 123400);
      expect(txns.first.type, TransactionType.expense);
      expect(txns.first.categoryId, 5);
      // importHash is the stable CONTENT hash (not the row's dedupeHash).
      expect(
        txns.first.importHash,
        NotificationCaptureService.walletContentHash(
          packageName: 'com.google.android.apps.walletnfcrel',
          merchant: 'Starbucks',
          amountBps: 123400,
          cardLast4: null,
        ),
      );
      expect(await pendingRepo.countPending(), 0);

      // A merchant → category rule is learned from the manual assignment.
      final rules = await ruleRepo.getAll();
      expect(
        rules.any(
          (r) =>
              r.categoryId == 5 && normalizeMerchant(r.pattern) == 'starbucks',
        ),
        isTrue,
      );

      // Second time should not duplicate.
      final second = await svc.approve(
        pending,
        amountBps: 123400,
        categoryId: 5,
        description: 'Starbucks',
      );
      expect(second, isFalse);
      expect((await txnRepo.getAll()).length, 1);
    },
  );
}
