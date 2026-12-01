import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/decimal_utils.dart';
import '../../data/models/holding.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'investment_actions.dart';

/// Create/edit a holding. Supports valuationMode: market | nav | manual.
class InvestmentEditorSheet extends ConsumerStatefulWidget {
  final Holding? holding;
  const InvestmentEditorSheet({super.key, this.holding});

  @override
  ConsumerState<InvestmentEditorSheet> createState() => _InvestmentEditorSheetState();
}

class _InvestmentEditorSheetState extends ConsumerState<InvestmentEditorSheet> {
  static const _classes = ['Acciones', 'ETFs', 'Bonos', 'Cripto', 'Fondos', 'Otros'];
  static const _modes = [
    ('market', 'Mercado (ticker)'),
    ('nav', 'Fondo (valor de cuota)'),
    ('manual', 'Manual (valor fijo)'),
  ];
  late final TextEditingController _ticker;
  late final TextEditingController _name;
  late final TextEditingController _qty;
  late final TextEditingController _avgCost;
  late final TextEditingController _navValue;
  late final TextEditingController _manualValue;
  late final TextEditingController _invested;
  late final TextEditingController _broker;
  String _assetClass = 'Acciones';
  String _currency = 'USD';
  String _mode = 'market';
  DateTime _navDate = DateTime.now();
  DateTime _manualDate = DateTime.now();
  bool _createAporte = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final h = widget.holding;
    _ticker = TextEditingController(text: h?.ticker ?? '');
    _name = TextEditingController(text: h?.name ?? '');
    _qty = TextEditingController(
        text: h != null && h.quantityBps != 0
            ? (h.quantityBps / 10000).toStringAsFixed(4)
            : '');
    _avgCost = TextEditingController(
        text: h != null && h.avgCostBps != 0
            ? (h.avgCostBps / 10000).toStringAsFixed(4)
            : '');
    _navValue = TextEditingController(
        text: h != null && h.navBps != 0 ? (h.navBps / 10000).toStringAsFixed(4) : '');
    _manualValue = TextEditingController(
        text: h != null && h.manualValueBps != 0
            ? (h.manualValueBps / 10000).toStringAsFixed(2)
            : '');
    _invested = TextEditingController(
        text: h != null && h.investedBps != 0
            ? (h.investedBps / 10000).toStringAsFixed(2)
            : '');
    _broker = TextEditingController(text: h?.broker ?? '');
    _assetClass = h?.assetClass ?? 'Acciones';
    _currency = h?.currency ?? 'USD';
    _mode = h?.valuationMode ?? 'market';
    _navDate = h?.navUpdatedAt ?? DateTime.now();
    _manualDate = h?.manualUpdatedAt ?? DateTime.now();
  }

  @override
  void dispose() {
    for (final c in [
      _ticker, _name, _qty, _avgCost, _navValue, _manualValue, _invested, _broker
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid {
    final q = DecimalUtils.tryParse(_qty.text);
    final a = DecimalUtils.tryParse(_avgCost.text);
    final nav = DecimalUtils.tryParse(_navValue.text);
    final man = DecimalUtils.tryParse(_manualValue.text);
    switch (_mode) {
      case 'nav':
        return q != null && q > Decimal.zero && nav != null && nav > Decimal.zero;
      case 'manual':
        return man != null && man >= Decimal.zero;
      default:
        return _ticker.text.trim().isNotEmpty &&
            q != null &&
            q > Decimal.zero &&
            a != null &&
            a >= Decimal.zero;
    }
  }

  int _bps(TextEditingController c) =>
      DecimalUtils.tryParse(c.text)?.shift(4).toBigInt().toInt() ?? 0;

  Future<void> _save() async {
    if (!_valid) return;
    setState(() => _saving = true);
    final repo = await ref.read(holdingRepoProvider.future);
    final existing = widget.holding;
    final h = existing ?? Holding();
    h
      ..name = _name.text.trim()
      ..assetClass = _assetClass
      ..currency = _currency
      ..valuationMode = _mode
      ..broker = _broker.text.trim().isEmpty ? null : _broker.text.trim();
    if (_mode == 'market') {
      h
        ..ticker = _ticker.text.trim().toUpperCase()
        ..quantityBps = _bps(_qty)
        ..avgCostBps = _bps(_avgCost);
    } else if (_mode == 'nav') {
      h
        ..quantityBps = _bps(_qty)
        ..navBps = _bps(_navValue)
        ..navUpdatedAt = _navDate
        ..investedBps = _bps(_invested);
    } else {
      h
        ..manualValueBps = _bps(_manualValue)
        ..manualUpdatedAt = _manualDate
        ..investedBps = _bps(_invested);
    }
    int holdingId;
    if (existing != null) {
      await repo.update(h);
      holdingId = existing.id;
    } else {
      holdingId = await repo.insert(h);
      if (_mode == 'market' && _createAporte) {
        final catId = await ensureCategory(ref, 'Inversiones', TransactionType.expense);
        final txnRepo = await ref.read(transactionRepoProvider.future);
        await txnRepo.insert(Transaction(
          date: DateTime.now(),
          amountBps: h.quantityBps * h.avgCostBps ~/ 10000,
          type: TransactionType.expense,
          categoryId: catId,
          description: 'Aporte a ${h.ticker}',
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
        content: Text('¿Eliminar ${h.name}? No borra los aportes ya registrados.'),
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

  Future<void> _pickDate(DateTime current, ValueChanged<DateTime> set, StateSetter setSt) async {
    final d = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setSt(() => set(d));
  }

  Widget _dateRow(String label, DateTime d, VoidCallback onChange) => Row(
        children: [
          Expanded(child: Text('$label: ${d.day}/${d.month}/${d.year}')),
          TextButton(onPressed: onChange, child: const Text('Cambiar')),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: StatefulBuilder(
          builder: (context, setSt) => Padding(
            padding: EdgeInsets.all(app.spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.holding == null ? 'Agregar activo' : 'Editar activo',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: app.spacing.md),
                DropdownButtonFormField<String>(
                  value: _mode,
                  decoration: const InputDecoration(labelText: 'Tipo de valoración'),
                  items: [
                    for (final m in _modes) DropdownMenuItem(value: m.$1, child: Text(m.$2)),
                  ],
                  onChanged: (v) => setSt(() => _mode = v ?? 'market'),
                ),
                SizedBox(height: app.spacing.sm),
                if (_mode == 'market') ..._marketFields(setSt),
                if (_mode == 'nav') ..._navFields(setSt),
                if (_mode == 'manual') ..._manualFields(setSt),
                SizedBox(height: app.spacing.md),
                FilledButton(
                  onPressed: _valid && !_saving ? _save : null,
                  child: Text(_saving ? 'Guardando…' : 'Guardar'),
                ),
                if (widget.holding != null && widget.holding!.valuationMode == 'nav')
                  TextButton(
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final changed =
                          await registerContribution(context, ref, widget.holding!);
                      if (changed && mounted) navigator.pop(true);
                    },
                    child: const Text('Registrar aporte'),
                  ),
                if (widget.holding != null &&
                    (widget.holding!.valuationMode == 'nav' ||
                        widget.holding!.valuationMode == 'manual'))
                  TextButton(
                    onPressed: () async {
                      final h = widget.holding!;
                      if (h.valuationMode == 'nav') {
                        await updateNavValue(context, ref, h);
                      } else {
                        await updateManualValue(context, ref, h);
                      }
                    },
                    child: Text(widget.holding!.valuationMode == 'nav'
                        ? 'Actualizar valor de la cuota'
                        : 'Actualizar valor'),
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
      ),
    );
  }

  List<Widget> _marketFields(StateSetter setSt) => [
        Row(children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _ticker,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Ticker'),
              onChanged: (_) => setSt(() {}),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nombre')),
          ),
        ]),
        const SizedBox(height: 8),
        _classDropdown(setSt),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: TextField(
                controller: _qty,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Cantidad'),
                onChanged: (_) => setSt(() {})),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
                controller: _avgCost,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Costo prom./ud'),
                onChanged: (_) => setSt(() {})),
          ),
        ]),
        const SizedBox(height: 8),
        _currencyBroker(),
        if (widget.holding == null)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Descontar del efectivo (registrar aporte)'),
            subtitle: const Text('Mueve saldo a inversión; no cuenta como gasto'),
            value: _createAporte,
            onChanged: (v) => setSt(() => _createAporte = v ?? false),
          ),
      ];

  List<Widget> _navFields(StateSetter setSt) => [
        TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre (ej. Fondo Progreso)')),
        const SizedBox(height: 8),
        _classDropdown(setSt),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: TextField(
                controller: _qty,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Nº de cuotas'),
                onChanged: (_) => setSt(() {})),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
                controller: _navValue,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Valor de la cuota', prefixText: r'$ '),
                onChanged: (_) => setSt(() {})),
          ),
        ]),
        const SizedBox(height: 8),
        _dateRow('Cuota', _navDate, () => _pickDate(_navDate, (d) => _navDate = d, setSt)),
        TextField(
            controller: _invested,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Capital aportado', prefixText: r'$ '),
            onChanged: (_) => setSt(() {})),
        const SizedBox(height: 8),
        _currencyBroker(),
      ];

  List<Widget> _manualFields(StateSetter setSt) => [
        TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre (ej. CD / Renta fija)')),
        const SizedBox(height: 8),
        _classDropdown(setSt),
        const SizedBox(height: 8),
        TextField(
            controller: _manualValue,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Valor actual', prefixText: r'$ '),
            onChanged: (_) => setSt(() {})),
        _dateRow('Valor', _manualDate,
            () => _pickDate(_manualDate, (d) => _manualDate = d, setSt)),
        TextField(
            controller: _invested,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Capital aportado', prefixText: r'$ '),
            onChanged: (_) => setSt(() {})),
        const SizedBox(height: 8),
        _currencyBroker(),
      ];

  Widget _classDropdown(StateSetter setSt) => DropdownButtonFormField<String>(
        value: _assetClass,
        decoration: const InputDecoration(labelText: 'Clase de activo'),
        items: [for (final c in _classes) DropdownMenuItem(value: c, child: Text(c))],
        onChanged: (v) => setSt(() => _assetClass = v ?? 'Acciones'),
      );

  Widget _currencyBroker() => Row(children: [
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
              decoration: const InputDecoration(labelText: 'Broker (opcional)')),
        ),
      ]);
}
