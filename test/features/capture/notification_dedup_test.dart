import 'dart:io';

import 'package:flutter/services.dart';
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

/// Regression: once a capture is approved, re-draining the SAME notification
/// (Wallet re-posts it when a new payment arrives) must NOT re-add it. Only a
/// genuinely new notification should appear.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('noova/wallet_capture');

  late Isar isar;
  late ProviderContainer container;
  var events = <Map<String, Object>>[];

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'drainQueue') return events;
          return null;
        });
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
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
      name: 'test_dedup_${DateTime.now().microsecondsSinceEpoch}',
    );
    container = ProviderContainer(
      overrides: [isarProvider.overrideWith((ref) async => isar)],
    );
    events = [];
  });

  tearDown(() async {
    try {
      container.dispose();
    } catch (_) {}
    await isar.close(deleteFromDisk: true);
  });

  Map<String, Object> walletEvent(String title, DateTime ts) => {
    'title': title,
    'text': 'Visa •• 1234',
    'timestamp': ts.millisecondsSinceEpoch,
  };

  test('re-draining an approved notification does not re-add it', () async {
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

    final tsA = DateTime(2026, 1, 2, 10, 0);
    final eventA = walletEvent('You paid \$5.00 at Starbucks', tsA);

    // 1) Notification A arrives → one pending capture.
    events = [eventA];
    expect(await svc.drain(), 1);
    final pend = await pendingRepo.getPending();
    expect(pend.length, 1);

    // 2) User approves it → capture removed, transaction recorded.
    final ok = await svc.approve(
      pend.first,
      amountBps: pend.first.amountBps!,
      categoryId: 1,
    );
    expect(ok, isTrue);
    expect(await pendingRepo.countPending(), 0);

    // 3) Wallet re-posts A when B arrives — with a DIFFERENT postTime (real
    //    behavior). Re-drain must still NOT re-add A (content-based dedup).
    final eventA2 = walletEvent(
      'You paid \$5.00 at Starbucks',
      DateTime(2026, 1, 2, 10, 7),
    );
    events = [eventA2];
    expect(await svc.drain(), 0);
    expect(await pendingRepo.countPending(), 0);

    // 4) A genuinely new notification B is captured.
    final eventB = walletEvent(
      'You paid \$3.20 at Uber',
      DateTime(2026, 1, 2, 10, 5),
    );
    events = [eventB];
    expect(await svc.drain(), 1);
    final after = await pendingRepo.getPending();
    expect(after.length, 1);
    expect(after.first.merchant, 'Uber');
  });

  test('discard keeps a tombstone so a re-post is not re-added', () async {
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

    final tsA = DateTime(2026, 1, 3, 9, 0);
    final eventA = walletEvent('You paid \$1.50 at Kiosk', tsA);
    events = [eventA];
    expect(await svc.drain(), 1);
    final pend = await pendingRepo.getPending();
    await svc.discard(pend.first);
    expect(await pendingRepo.countPending(), 0);

    // Re-drain the same event: tombstone keeps it out of the inbox.
    events = [eventA];
    expect(await svc.drain(), 0);
    expect(await pendingRepo.countPending(), 0);
  });

  test('re-post con distinto timestamp y distinto texto NO reaparece', () async {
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

    // A) Payment approved.
    events = [
      {
        'title': 'You paid \$5.00 at Starbucks',
        'text': 'Visa •• 1234',
        'timestamp': DateTime(2026, 1, 4, 10, 0).millisecondsSinceEpoch,
      },
    ];
    expect(await svc.drain(), 1);
    final p = await pendingRepo.getPending();
    await svc.approve(p.first, amountBps: p.first.amountBps!, categoryId: 1);
    expect(await pendingRepo.countPending(), 0);

    // B) Wallet re-posts A with a NEW timestamp and a different TITLE, but the
    //    same payment text (merchant + amount) → must NOT reappear.
    events = [
      {
        'title': 'Payment approved',
        'text': 'You paid \$5.00 at Starbucks',
        'timestamp': DateTime(2026, 1, 4, 10, 9).millisecondsSinceEpoch,
      },
    ];
    expect(await svc.drain(), 0);
    expect(await pendingRepo.countPending(), 0);
  });

  test(
    'pago idéntico en otra fecha SÍ se captura (sin bloqueo permanente)',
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

      // A) Same merchant+amount approved on Jan 4.
      events = [
        walletEvent(
          'You paid \$5.00 at Starbucks',
          DateTime(2026, 1, 4, 10, 0),
        ),
      ];
      expect(await svc.drain(), 1);
      final p = await pendingRepo.getPending();
      await svc.approve(p.first, amountBps: p.first.amountBps!, categoryId: 1);
      expect(await pendingRepo.countPending(), 0);

      // B) Same merchant+amount DAYS later → it's a new payment, must be captured.
      events = [
        walletEvent(
          'You paid \$5.00 at Starbucks',
          DateTime(2026, 1, 9, 18, 30),
        ),
      ];
      expect(await svc.drain(), 1);
      expect(await pendingRepo.countPending(), 1);
    },
  );
}
