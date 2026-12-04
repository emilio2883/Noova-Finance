import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/decimal_utils.dart';
import '../../data/models/holding.dart';
import '../../data/models/investment_lot.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../dashboard/providers/dashboard_provider.dart';

/// Field-level validation errors for a lot editor submission.
enum LotFieldError { none, quantity, price, commission }

/// Pure validation of lot inputs (quantity > 0, price >= 0, commission >= 0).
/// A null commission is allowed and treated as 0.
LotFieldError validateLot({
  required Decimal? quantity,
  required Decimal? price,
  Decimal? commission,
}) {
  if (quantity == null || quantity <= Decimal.zero) {
    return LotFieldError.quantity;
  }
  if (price == null || price < Decimal.zero) {
    return LotFieldError.price;
  }
  if (commission != null && commission < Decimal.zero) {
    return LotFieldError.commission;
  }
  return LotFieldError.none;
}

/// Create/edit a purchase lot for a Market [holding]. Saves via
/// [HoldingLotsService] (which recomputes the holding aggregate). All strings
/// come from [AppLocalizations].
class InvestmentLotEditorSheet extends ConsumerStatefulWidget {
  final Holding holding;
  final InvestmentLot? lot;
  const InvestmentLotEditorSheet({super.key, required this.holding, this.lot});

  @override
  ConsumerState<InvestmentLotEditorSheet> createState() =>
      _InvestmentLotEditorSheetState();
}

class _InvestmentLotEditorSheetState
    extends ConsumerState<InvestmentLotEditorSheet> {
  late final TextEditingController _qty;
  late final TextEditingController _price;
  late final TextEditingController _comm;
  late DateTime _date;
  LotFieldError _error = LotFieldError.none;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final l = widget.lot;
    _qty = TextEditingController(
        text: l != null ? DecimalUtils.fromBps(l.quantityBps).toString() : '');
    _price = TextEditingController(
        text: l != null
            ? DecimalUtils.fromBps(l.pricePerShareBps).toString()
            : '');
    _comm = TextEditingController(
        text: l != null && l.commissionBps > 0
            ? DecimalUtils.fromBps(l.commissionBps).toString()
            : '');
    _date = l?.purchaseDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    _comm.dispose();
    super.dispose();
  }

  String? _errorText(AppLocalizations l) {
    switch (_error) {
      case LotFieldError.quantity:
        return l.invLotErrorQuantity;
      case LotFieldError.price:
        return l.invLotErrorPrice;
      case LotFieldError.commission:
        return l.invLotErrorCommission;
      case LotFieldError.none:
        return null;
    }
  }

  Future<void> _save() async {
    final qty = DecimalUtils.tryParse(_qty.text);
    final price = DecimalUtils.tryParse(_price.text);
    final comm =
        _comm.text.trim().isEmpty ? null : DecimalUtils.tryParse(_comm.text);
    final err = validateLot(quantity: qty, price: price, commission: comm);
    if (err != LotFieldError.none) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _saving = true;
      _error = LotFieldError.none;
    });

    final qtyBps = DecimalUtils.toBps(qty!);
    final priceBps = DecimalUtils.toBps(price!);
    final commBps = comm == null ? 0 : DecimalUtils.toBps(comm);

    final service = await ref.read(holdingLotsServiceProvider.future);
    if (widget.lot == null) {
      final lot = InvestmentLot(
        holdingId: widget.holding.id,
        ticker: widget.holding.ticker.toUpperCase(),
        quantityBps: qtyBps,
        pricePerShareBps: priceBps,
        commissionBps: commBps,
        currency: widget.holding.currency,
        origin: 'manual',
      )..purchaseDate = _date;
      await service.addLot(lot);
    } else {
      widget.lot!
        ..quantityBps = qtyBps
        ..pricePerShareBps = priceBps
        ..commissionBps = commBps
        ..purchaseDate = _date;
      await service.updateLot(widget.lot!);
    }

    ref.invalidate(holdingLotsProvider(widget.holding.id));
    ref.invalidate(holdingsProvider);
    ref.invalidate(portfolioProvider);
    ref.invalidate(dashboardProvider);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.app;
    final errorText = _errorText(l);
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(app.spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.lot == null ? l.invLotAdd : l.invLotEdit,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: app.spacing.md),
              TextField(
                key: const Key('lotQtyField'),
                controller: _qty,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.invLotQuantity),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('lotPriceField'),
                controller: _price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                    labelText: l.invLotPricePerShare, prefixText: r'$ '),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('lotCommField'),
                controller: _comm,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                    labelText: l.invLotCommissionOptional, prefixText: r'$ '),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                        '${l.invLotDate}: ${_date.day}/${_date.month}/${_date.year}'),
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: Text(l.invLotChangeDate),
                  ),
                ],
              ),
              if (errorText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(errorText,
                      style:
                          TextStyle(color: app.colors.expense, fontSize: 12)),
                ),
              SizedBox(height: app.spacing.md),
              FilledButton(
                key: const Key('lotSaveButton'),
                onPressed: _saving ? null : _save,
                child: Text(l.invLotSave),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.invLotCancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
