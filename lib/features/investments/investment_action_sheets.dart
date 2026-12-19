import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/holding.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/date_picker_field.dart';

/// Result returned by [DividendSheet].
class DividendFormData {
  final String ticker;
  final String amount;
  final DateTime date;
  final bool recurring;

  const DividendFormData({
    required this.ticker,
    required this.amount,
    required this.date,
    required this.recurring,
  });
}

/// Result returned by [SaleSheet].
class SaleFormData {
  final int holdingId;
  final String quantity;
  final String price;
  final DateTime date;

  const SaleFormData({
    required this.holdingId,
    required this.quantity,
    required this.price,
    required this.date,
  });
}

/// Shared visual shell for investment action sheets. Mirrors the existing
/// InvestmentEditorSheet / InvestmentLotEditorSheet pattern: bottom sheet,
/// scrollable form, section title, themed fields and full-width primary action.
class _InvestmentFormLayout extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget action;

  const _InvestmentFormLayout({
    required this.title,
    required this.children,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: app.spacing.md),
            ...children,
            SizedBox(height: app.spacing.md),
            action,
          ],
        ),
      ),
    );
  }
}

class DividendSheet extends StatefulWidget {
  const DividendSheet({super.key});

  @override
  State<DividendSheet> createState() => _DividendSheetState();
}

class _DividendSheetState extends State<DividendSheet> {
  final _tickerCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _recurring = false;

  @override
  void dispose() {
    _tickerCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  bool get _valid {
    final amount = DecimalUtils.tryParse(_amountCtrl.text);
    return amount != null && amount > Decimal.zero;
  }

  void _save() {
    if (!_valid) return;
    Navigator.pop(
      context,
      DividendFormData(
        ticker: _tickerCtrl.text.trim(),
        amount: _amountCtrl.text.trim(),
        date: _date,
        recurring: _recurring,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InvestmentFormLayout(
      title: l10n.invRegisterDividend,
      action: FilledButton(
        key: const Key('dividendSave'),
        onPressed: _valid ? _save : null,
        child: Text(l10n.commonSave),
      ),
      children: [
        TextField(
          controller: _tickerCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: l10n.invFieldTickerOptional),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('dividendAmountField'),
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.commonAmount,
            prefixText: r'$ ',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        DatePickerField(
          value: _date,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _date = d),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.invDividendRecurringTitle),
          subtitle: Text(l10n.invDividendRecurringSub),
          value: _recurring,
          onChanged: (v) => setState(() => _recurring = v),
        ),
      ],
    );
  }
}

class SaleSheet extends StatefulWidget {
  final List<Holding> holdings;
  const SaleSheet({super.key, required this.holdings});

  @override
  State<SaleSheet> createState() => _SaleSheetState();
}

class _SaleSheetState extends State<SaleSheet> {
  late int? _holdingId;
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _holdingId = widget.holdings.isEmpty ? null : widget.holdings.first.id;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  bool get _valid {
    final qty = DecimalUtils.tryParse(_qtyCtrl.text);
    final price = DecimalUtils.tryParse(_priceCtrl.text);
    return _holdingId != null &&
        qty != null &&
        qty > Decimal.zero &&
        price != null &&
        price >= Decimal.zero;
  }

  String _assetLabel(Holding h, AppLocalizations l10n) {
    final name = h.name.trim().isEmpty ? l10n.invFieldAsset : h.name.trim();
    final ticker = h.ticker.trim();
    final base = ticker.isEmpty ? name : '$ticker · $name';
    if (h.quantityBps <= 0) return base;
    return '$base (${(h.quantityBps / 10000).toStringAsFixed(2)})';
  }

  void _save() {
    if (!_valid) return;
    Navigator.pop(
      context,
      SaleFormData(
        holdingId: _holdingId!,
        quantity: _qtyCtrl.text.trim(),
        price: _priceCtrl.text.trim(),
        date: _date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InvestmentFormLayout(
      title: l10n.invRegisterSale,
      action: FilledButton(
        key: const Key('saleSave'),
        onPressed: _valid ? _save : null,
        child: Text(l10n.invSell),
      ),
      children: [
        DropdownButtonFormField<int>(
          value: _holdingId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.invFieldAsset),
          items: [
            for (final h in widget.holdings)
              DropdownMenuItem(value: h.id, child: Text(_assetLabel(h, l10n))),
          ],
          onChanged: (v) => setState(() => _holdingId = v),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('saleQtyField'),
          controller: _qtyCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.invFieldQtyToSell),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('salePriceField'),
          controller: _priceCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.invFieldSalePrice,
            prefixText: r'$ ',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        DatePickerField(
          value: _date,
          lastDate: DateTime.now(),
          onChanged: (d) => setState(() => _date = d),
        ),
      ],
    );
  }
}
