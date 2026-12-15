import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/holding.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'investment_actions.dart';
import 'investment_lots_section.dart';

/// Create/edit a holding. Supports valuationMode: market | nav | manual.
class InvestmentEditorSheet extends ConsumerStatefulWidget {
  final Holding? holding;
  const InvestmentEditorSheet({super.key, this.holding});

  @override
  ConsumerState<InvestmentEditorSheet> createState() =>
      _InvestmentEditorSheetState();
}

class _InvestmentEditorSheetState extends ConsumerState<InvestmentEditorSheet> {
  static const _classes = [
    'Acciones',
    'ETFs',
    'Bonos',
    'Cripto',
    'Fondos',
    'Otros',
  ];
  static const _allModes = ['market', 'nav', 'manual'];

  /// Al crear un activo solo se ofrecen mercado y valor manual; "Fondo
  /// (valor de cuota)" queda oculto hasta nuevo aviso. Al editar se mantiene
  /// disponible para no romper activos existentes.
  List<String> get _modes =>
      widget.holding == null ? ['market', 'manual'] : _allModes;
  late final TextEditingController _ticker;
  late final TextEditingController _name;
  late final TextEditingController _qty;
  late final TextEditingController _navValue;
  late final TextEditingController _manualValue;
  late final TextEditingController _invested;
  late final TextEditingController _broker;
  String _assetClass = 'Acciones';
  String _currency = 'USD';
  String _mode = 'market';
  DateTime _navDate = DateTime.now();
  DateTime _manualDate = DateTime.now();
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
          : '',
    );
    _navValue = TextEditingController(
      text: h != null && h.navBps != 0
          ? (h.navBps / 10000).toStringAsFixed(4)
          : '',
    );
    _manualValue = TextEditingController(
      text: h != null && h.manualValueBps != 0
          ? (h.manualValueBps / 10000).toStringAsFixed(2)
          : '',
    );
    _invested = TextEditingController(
      text: h != null && h.investedBps != 0
          ? (h.investedBps / 10000).toStringAsFixed(2)
          : '',
    );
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
      _ticker,
      _name,
      _qty,
      _navValue,
      _manualValue,
      _invested,
      _broker,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid {
    final q = DecimalUtils.tryParse(_qty.text);
    final nav = DecimalUtils.tryParse(_navValue.text);
    final man = DecimalUtils.tryParse(_manualValue.text);
    switch (_mode) {
      case 'nav':
        return q != null &&
            q > Decimal.zero &&
            nav != null &&
            nav > Decimal.zero;
      case 'manual':
        return man != null && man >= Decimal.zero;
      default:
        // Market holdings derive quantity/avg from lots → only a ticker needed.
        return _ticker.text.trim().isNotEmpty;
    }
  }

  int _bps(TextEditingController c) =>
      DecimalUtils.tryParse(c.text)?.shift(4).toBigInt().toInt() ?? 0;

  String _modeLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'market':
        return l10n.invModeMarket;
      case 'nav':
        return l10n.invModeNav;
      default:
        return l10n.invModeManual;
    }
  }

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
      // Market: quantity / avg cost are DERIVED from lots (managed separately).
      h.ticker = _ticker.text.trim().toUpperCase();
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
    if (existing != null) {
      await repo.update(h);
    } else {
      await repo.insert(h);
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
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.invDeleteAsset),
        content: Text(l10n.invDeleteConfirm(h.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: context.app.colors.expense,
            ),
            child: Text(l10n.commonDelete),
          ),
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

  Future<void> _pickDate(
    DateTime current,
    ValueChanged<DateTime> set,
    StateSetter setSt,
  ) async {
    final d = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setSt(() => set(d));
  }

  Widget _dateRow(String text, VoidCallback onChange) => Row(
    children: [
      Expanded(child: Text(text)),
      TextButton(
        onPressed: onChange,
        child: Text(AppLocalizations.of(context).commonChange),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final app = context.app;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: StatefulBuilder(
          builder: (context, setSt) => Padding(
            padding: EdgeInsets.all(app.spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.holding == null ? l10n.invAddAsset : l10n.invEditAsset,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: app.spacing.md),
                DropdownButtonFormField<String>(
                  value: _mode,
                  decoration: InputDecoration(
                    labelText: l10n.invFieldValuationType,
                  ),
                  items: [
                    for (final m in _modes)
                      DropdownMenuItem(
                        value: m,
                        child: Text(_modeLabel(m, l10n)),
                      ),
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
                  child: Text(_saving ? l10n.invSaving : l10n.commonSave),
                ),
                if (widget.holding != null &&
                    widget.holding!.valuationMode == 'nav')
                  TextButton(
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final changed = await registerContribution(
                        context,
                        ref,
                        widget.holding!,
                      );
                      if (changed && mounted) navigator.pop(true);
                    },
                    child: Text(l10n.invRegisterContribution),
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
                    child: Text(
                      widget.holding!.valuationMode == 'nav'
                          ? l10n.invUpdateNavValue
                          : l10n.invUpdateValue,
                    ),
                  ),
                if (widget.holding != null)
                  TextButton(
                    onPressed: _delete,
                    child: Text(
                      l10n.invDeleteAsset,
                      style: TextStyle(color: app.colors.expense),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _marketFields(StateSetter setSt) {
    final l10n = AppLocalizations.of(context);
    return [
      Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _ticker,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l10n.invFieldTicker),
              onChanged: (_) => setSt(() {}),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _name,
              decoration: InputDecoration(labelText: l10n.commonName),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      _classDropdown(setSt),
      const SizedBox(height: 8),
      _currencyBroker(),
      const SizedBox(height: 8),
      _lotsManager(context),
    ];
  }

  Widget _lotsManager(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.app;
    if (widget.holding == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          l.invLotEmpty,
          style: TextStyle(fontSize: 12, color: app.colors.textSecondary),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.invLotSummaryTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: () async {
            final navigator = Navigator.of(context);
            await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => InvestmentLotsSection(holding: widget.holding!),
            );
            if (mounted) navigator.pop(true);
          },
          icon: const Icon(Icons.list_alt),
          label: Text(l.invLotManage),
        ),
      ],
    );
  }

  List<Widget> _navFields(StateSetter setSt) {
    final l10n = AppLocalizations.of(context);
    return [
      TextField(
        controller: _name,
        decoration: InputDecoration(labelText: l10n.invFieldNameFundHint),
      ),
      const SizedBox(height: 8),
      _classDropdown(setSt),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _qty,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.invFieldUnits),
              onChanged: (_) => setSt(() {}),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _navValue,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.invFieldNavValue,
                prefixText: r'$ ',
              ),
              onChanged: (_) => setSt(() {}),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      _dateRow(
        l10n.invDateNavRow(
          '${_navDate.day}/${_navDate.month}/${_navDate.year}',
        ),
        () => _pickDate(_navDate, (d) => _navDate = d, setSt),
      ),
      TextField(
        controller: _invested,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l10n.invFieldInvestedCapital,
          prefixText: r'$ ',
        ),
        onChanged: (_) => setSt(() {}),
      ),
      const SizedBox(height: 8),
      _currencyBroker(),
    ];
  }

  List<Widget> _manualFields(StateSetter setSt) {
    final l10n = AppLocalizations.of(context);
    return [
      TextField(
        controller: _name,
        decoration: InputDecoration(labelText: l10n.invFieldNameManualHint),
      ),
      const SizedBox(height: 8),
      _classDropdown(setSt),
      const SizedBox(height: 8),
      TextField(
        controller: _manualValue,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l10n.invFieldCurrentValue,
          prefixText: r'$ ',
        ),
        onChanged: (_) => setSt(() {}),
      ),
      _dateRow(
        l10n.invDateValueRow(
          '${_manualDate.day}/${_manualDate.month}/${_manualDate.year}',
        ),
        () => _pickDate(_manualDate, (d) => _manualDate = d, setSt),
      ),
      TextField(
        controller: _invested,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l10n.invFieldInvestedCapital,
          prefixText: r'$ ',
        ),
        onChanged: (_) => setSt(() {}),
      ),
      const SizedBox(height: 8),
      _currencyBroker(),
    ];
  }

  Widget _classDropdown(StateSetter setSt) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<String>(
      value: _assetClass,
      decoration: InputDecoration(labelText: l10n.invFieldAssetClass),
      items: [
        for (final c in _classes) DropdownMenuItem(value: c, child: Text(c)),
      ],
      onChanged: (v) => setSt(() => _assetClass = v ?? 'Acciones'),
    );
  }

  Widget _currencyBroker() {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _currency,
            decoration: InputDecoration(labelText: l10n.invFieldCurrency),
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
            decoration: InputDecoration(labelText: l10n.invFieldBrokerOptional),
          ),
        ),
      ],
    );
  }
}
