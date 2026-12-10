import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/retirement_holding.dart';
import '../../data/models/retirement_product.dart';
import 'retirement_providers.dart';

class HoldingsScreen extends ConsumerStatefulWidget {
  const HoldingsScreen({super.key});

  @override
  ConsumerState<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends ConsumerState<HoldingsScreen> {
  bool _loading = true;
  List<RetirementHolding> _holdings = const [];
  Map<int, RetirementProduct> _products = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hRepo = await ref.read(retirementHoldingRepoProvider.future);
    final pRepo = await ref.read(retirementProductRepoProvider.future);
    final profile = await ref.read(retirementProfileProvider.future);
    final holdings = await hRepo.byProfile(profile?.id ?? 0);
    final products = await pRepo.getAll();
    if (!mounted) return;
    setState(() {
      _holdings = holdings;
      _products = {for (final p in products) p.id: p};
      _loading = false;
    });
  }

  String _productName(int id) => _products[id]?.nombre ?? 'Producto #$id';

  Future<void> _edit(RetirementHolding h) async {
    final saldo = TextEditingController(
        text: DecimalUtils.fromBps(h.saldoBps).toDouble().toStringAsFixed(2));
    final aporte = TextEditingController(
        text: h.aporteRecurrenteBps == null
            ? ''
            : DecimalUtils.fromBps(h.aporteRecurrenteBps!)
                .toDouble()
                .toStringAsFixed(2));
    final notas = TextEditingController(text: h.notas ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_productName(h.productId)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('holding_saldo'),
                controller: saldo,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Saldo actual (USD)', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('holding_aporte'),
                controller: aporte,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Aporte mensual (USD, opcional)', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('holding_notas'),
                controller: notas,
                decoration: const InputDecoration(
                    labelText: 'Notas (opcional)', isDense: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              key: const ValueKey('holding_save'),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true) return;
    final saldoD = DecimalUtils.tryParse(saldo.text) ?? Decimal.zero;
    final aporteD = DecimalUtils.tryParse(aporte.text);
    h
      ..saldoBps = DecimalUtils.toBps(saldoD)
      ..aporteRecurrenteBps =
          aporteD == null ? null : DecimalUtils.toBps(aporteD)
      ..notas = notas.text.trim().isEmpty ? null : notas.text.trim();
    final repo = await ref.read(retirementHoldingRepoProvider.future);
    await repo.insert(h);
    await _load();
    ref.invalidate(retirementHoldingsProvider);
  }

  Future<void> _delete(RetirementHolding h) async {
    final repo = await ref.read(retirementHoldingRepoProvider.future);
    await repo.delete(h.id);
    await _load();
    ref.invalidate(retirementHoldingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Productos contratados')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _holdings.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 80),
                    Icon(Icons.inventory_2_outlined,
                        size: 56, color: c.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      'Aún no has marcado productos. En el comparador toca un producto y usa “Marcar como contratado” para seguirlo aquí.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final h in _holdings)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: c.primary.withValues(alpha: 0.14),
                            child: Icon(Icons.inventory_2_outlined,
                                size: 18, color: c.primary),
                          ),
                          title: Text(_productName(h.productId),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  'Saldo: ${MoneyFormat.format(DecimalUtils.fromBps(h.saldoBps))}'
                                  '${h.aporteRecurrenteBps == null ? '' : ' · Aporte mensual: ${MoneyFormat.format(DecimalUtils.fromBps(h.aporteRecurrenteBps!))}'}',
                                  style: const TextStyle(fontSize: 12)),
                              Text(
                                  'Desde ${h.fechaInicio.toIso8601String().substring(0, 10)}'
                                  '${h.notas == null || h.notas!.isEmpty ? '' : ' · ${h.notas}'}',
                                  style: TextStyle(
                                      fontSize: 11, color: c.textSecondary)),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () => _edit(h),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline,
                                    size: 18, color: c.danger),
                                onPressed: () => _delete(h),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
