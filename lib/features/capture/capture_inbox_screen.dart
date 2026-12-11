import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../data/models/category.dart';
import '../../data/models/pending_capture.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../shared/ui/skeleton.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'capture_providers.dart';
import 'widgets/pending_capture_tile.dart';
import '../../core/utils/i18n_lite.dart';

class CaptureInboxScreen extends ConsumerStatefulWidget {
  const CaptureInboxScreen({super.key});

  @override
  ConsumerState<CaptureInboxScreen> createState() => _CaptureInboxScreenState();
}

class _CaptureInboxScreenState extends ConsumerState<CaptureInboxScreen> {
  bool _loading = true;
  List<PendingCapture> _items = const [];
  List<Category> _cats = const [];
  int _capturedNow = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    final added = await svc.drain();
    final repo = await ref.read(pendingCaptureRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final items = await repo.getPending();
    final cats = (await catRepo.getAll())
        .where((c) => c.type == TransactionType.expense)
        .toList();
    if (!mounted) return;
    setState(() {
      _items = items;
      _cats = cats;
      _capturedNow = added;
      _loading = false;
    });
    ref.invalidate(pendingCaptureCountProvider);
  }

  Future<void> _approve(PendingCapture item,
      {required int amountBps,
      required int categoryId,
      String? description}) async {
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    await svc.approve(item,
        amountBps: amountBps, categoryId: categoryId, description: description);
    ref.invalidate(dashboardProvider);
    ref.invalidate(pendingCapturesProvider);
    ref.invalidate(pendingCaptureCountProvider);
    await _load();
  }

  Future<void> _discard(PendingCapture item) async {
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    await svc.discard(item);
    ref.invalidate(pendingCapturesProvider);
    ref.invalidate(pendingCaptureCountProvider);
    await _load();
  }

  Future<void> _approveAll() async {
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    var n = 0;
    for (final it in List<PendingCapture>.from(_items)) {
      if (it.amountBps == null || it.suggestedCategoryId == null) continue;
      await svc.approve(it,
          amountBps: it.amountBps!, categoryId: it.suggestedCategoryId!);
      n++;
    }
    ref.invalidate(dashboardProvider);
    ref.invalidate(pendingCapturesProvider);
    ref.invalidate(pendingCaptureCountProvider);
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$n capturas aprobadas')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capturas pendientes'),
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              key: const ValueKey('captureApproveAll'),
              onPressed: _approveAll,
              child: const Text('Aprobar todo'),
            ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
      body: _loading
          ? const ListSkeleton()
          : RefreshIndicator(
              onRefresh: _load,
              child: _items.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 80),
                        Icon(Icons.inbox_outlined,
                            size: 56, color: c.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          tr(
                              context,
                              'Sin capturas pendientes.\nActiva “Captura automática” en Ajustes → General y realiza un pago con Google Wallet.',
                              'No pending captures.\nEnable "Automatic capture" in Settings → General and make a payment with Google Wallet.'),
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(fontSize: 13, color: c.textSecondary),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                      children: [
                        if (_capturedNow > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text('$_capturedNow nuevas capturas',
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary)),
                          ),
                        for (final it in _items)
                          PendingCaptureTile(
                            item: it,
                            categories: _cats,
                            onApprove: _approve,
                            onDiscard: _discard,
                          ),
                      ],
                    ),
            ),
    );
  }
}
