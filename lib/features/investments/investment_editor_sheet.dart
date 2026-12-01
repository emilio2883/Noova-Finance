import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/decimal_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/holding.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';

/// Create/edit a holding. On create can register the aporte as a transfer
/// (cash -> investment) that lowers cash saldo but is NOT a gasto.
class InvestmentEditorSheet extends ConsumerStatefulWidget {
  final Holding? holding;
  const InvestmentEditorSheet({super.key, this.holding});

  @override
  ConsumerState<InvestmentEditorSheet> createState() => _InvestmentEditorSheetState();
}

class _InvestmentEditorSheetState extends ConsumerState<InvestmentEditorSheet> {
  static const _classes = ['Acciones', 'ETFs', 'Bonos', 'Cripto', 'Fondos', 'Otros'];
  late final TextEditingController _ticker;
  late final TextEditingController _name;
  late final TextEditingController _qty;
  late final TextEditingController _cost;
  late final TextEditingController _broker;
  String _assetClass = 'Acciones';
  String _currency = 'USD';
  bool _createAporte = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final h = widget.holding;
    _ticker = TextEditingController(text: h?.ticker ?? '');
    _name = TextEditingController(text: h?.name ?? '');
    _qty = TextEditingController(
        text: h != null ? (h.quantityBps / 10000).toStringAsFixed(4) : '');
    _cost = TextEditingController(
        text: h != null ? (h.avgCostBps / 10000).toStringAsFixed(4) : '');
    _broker = TextEditingController(text: h?.broker ?? '');
    _assetClass = h?.assetClass ?? 'Acciones';
    _currency = h?.currency ?? 'USD';
  }

  @override
  void dispose() {
    _ticker.dispose();
    _name.dispose();
    _qty.dispose();
    _cost.dispose();
    _broker.dispose();
    super.dispose();
  }

  bool get _valid {
    final t = _ticker.text.trim().toUpperCase();
    final q = DecimalUtils.tryParse(_qty.text);
    final c = DecimalUtils.tryParse(_cost.text);
    return t.isNotEmpty && q != null && q > Decimal.zero && c != null && c >= Decimal.zero;
  }

  Future<int> _ensureInvestCategory() async {
    final catRepo = await ref.read(categoryRepoProvider.future);
    final all = await catRepo.getAll();
    final found = all
        .where((c) => c.type == TransactionType.expense && c.name == 'Inversiones')
        .firstOrNull;
    if (found != null) return found.id;
    final c = Category(name: 'Inversiones', type: TransactionType.expense);
    c
      ..isGroup = false
      ..isVariable = false
      ..isActive = true;
    return catRepo.insert(c);
  }

  Future<void> _save() async {
    if (!_valid) return;
    setState(() => _saving = true);
    final repo = await ref.read(holdingRepoProvider.future);
    final t = _ticker.text.trim().toUpperCase();
    final qtyBps = DecimalUtils.tryParse(_qty.text)!.shift(4).toBigInt().toInt();
    final costBps = DecimalUtils.tryParse(_cost.text)!.shift(4).toBigInt().toInt();
    final existing = widget.holding;
    int holdingId;
    if (existing != null) {
      existing
        ..ticker = t
        ..name = _name.text.trim()
        ..assetClass = _assetClass
        ..quantityBps = qtyBps
        ..avgCostBps = costBps
        ..currency = _currency
        ..broker = _broker.text.trim().isEmpty ? null : _broker.text.trim();
      await repo.update(existing);
      holdingId = existing.id;
    } else {
      holdingId = await repo.insert(Holding(
        ticker: t,
        name: _name.text.trim(),
        assetClass: _assetClass,
        quantityBps: qtyBps,
        avgCostBps: costBps,
        currency: _currency,
        broker: _broker.text.trim().isEmpty ? null : _broker.text.trim(),
      ));
      if (_createAporte) {
        final catId = await _ensureInvestCategory();
        final txnRepo = await ref.read(transactionRepoProvider.future);
        await txnRepo.insert(Transaction(
          date: DateTime.now(),
          amountBps: qtyBps * costBps ~/ 10000,
          type: TransactionType.expense,
          categoryId: catId,
          description: 'Aporte a $t',
          isTransfer: true,
          holdingId: holdingId,
        ));
      }
    }
    ref.invalidate(holdingsProvider);
    ref.invalidate(latestPricesProvider);
    ref.invalidate(portfolioProvider);
    ref.invalidate(dashboardProvider);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final h = widget.holding;
    if (h == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar activo'),
        content: Text('¿Eliminar ${h.ticker}? No borra los aportes ya registrados.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: context.app.colors.expense),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;
    final repo = await ref.read(holdingRepoProvider.future);
    await repo.delete(h.id);
    ref.invalidate(holdingsProvider);
    ref.invalidate(portfolioProvider);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(app.spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.holding == null ? 'Agregar activo' : 'Editar activo',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: app.spacing.md),
              Row(children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _ticker,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Ticker'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                  ),
                ),
              ]),
              SizedBox(height: app.spacing.sm),
              DropdownButtonFormField<String>(
                value: _assetClass,
                decoration: const InputDecoration(labelText: 'Clase de activo'),
                items: [for (final c in _classes) DropdownMenuItem(value: c, child: Text(c))],
                onChanged: (v) => setState(() => _assetClass = v ?? 'Acciones'),
              ),
              SizedBox(height: app.spacing.sm),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _qty,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Cantidad'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _cost,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Costo prom./ud'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ]),
              SizedBox(height: app.spacing.sm),
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _currency,
                    decoration: const InputDecoration(labelText: 'Moneda'),
                    items: const [
                      DropdownMenuItem(value: 'USD', child: Text('USD')),
                      DropdownMenuItem(value: 'PAB', child: Text('PAB')),
                    ],
                    onChanged: (v) => setState(() => _currency = v ?? 'USD'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _broker,
                    decoration: const InputDecoration(labelText: 'Broker (opcional)'),
                  ),
                ),
              ]),
              if (widget.holding == null)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Descontar del efectivo (registrar aporte)'),
                  subtitle: const Text('Mueve saldo a inversión; no cuenta como gasto'),
                  value: _createAporte,
                  onChanged: (v) => setState(() => _createAporte = v ?? false),
                ),
              SizedBox(height: app.spacing.md),
              FilledButton(
                onPressed: _valid && !_saving ? _save : null,
                child: Text(_saving ? 'Guardando…' : 'Guardar'),
              ),
              if (widget.holding != null)
                TextButton(
                  onPressed: _delete,
                  child: Text('Eliminar activo',
                      style: TextStyle(color: app.colors.expense)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
