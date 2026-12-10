import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/pending_capture.dart';
import '../../data/providers.dart';
import '../../data/repositories/merchant_rule_repo.dart';
import '../../data/repositories/pending_capture_repo.dart';
import '../../data/services/merchant_categorizer.dart';
import '../../data/services/notification_capture_service.dart';
import '../transaction/providers/transaction_provider.dart';

final pendingCaptureRepoProvider =
    FutureProvider<PendingCaptureRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return PendingCaptureRepository(isar);
});

final merchantRuleRepoProvider =
    FutureProvider<MerchantRuleRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return MerchantRuleRepository(isar);
});

final merchantCategorizerProvider =
    FutureProvider<MerchantCategorizer>((ref) async {
  final rules = await ref.watch(merchantRuleRepoProvider.future);
  final txns = await ref.watch(transactionRepoProvider.future);
  return MerchantCategorizer(rules, txns);
});

final notificationCaptureServiceProvider =
    FutureProvider<NotificationCaptureService>((ref) async {
  final pending = await ref.watch(pendingCaptureRepoProvider.future);
  final rules = await ref.watch(merchantRuleRepoProvider.future);
  final cats = await ref.watch(categoryRepoProvider.future);
  final txns = await ref.watch(transactionRepoProvider.future);
  final txnSvc = ref.watch(transactionServiceProvider);
  final cat = await ref.watch(merchantCategorizerProvider.future);
  return NotificationCaptureService(pending, rules, cats, txns, txnSvc, cat);
});

final pendingCapturesProvider =
    FutureProvider<List<PendingCapture>>((ref) async {
  final repo = await ref.watch(pendingCaptureRepoProvider.future);
  return repo.getPending();
});

final pendingCaptureCountProvider = FutureProvider<int>((ref) async {
  final repo = await ref.watch(pendingCaptureRepoProvider.future);
  return repo.countPending();
});

final walletPermissionProvider = FutureProvider<bool>((ref) async {
  final svc = await ref.watch(notificationCaptureServiceProvider.future);
  return svc.isPermissionGranted();
});
