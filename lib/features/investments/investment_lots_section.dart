import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/holding.dart';
import '../../data/models/investment_lot.dart';
import '../../data/providers.dart';
import '../../data/services/investment_cost_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'investment_lot_editor_sheet.dart';

/// Lots section for a Market holding: shows the derived weighted-average
/// summary (total cost / shares / average price) and lets the user add, edit
/// and delete lots. All strings come from [AppLocalizations].
class InvestmentLotsSection extends ConsumerWidget {
  final Holding holding;
  const InvestmentLotsSection({super.key, required this.holding});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lotsAsync = ref.watch(holdingLotsProvider(holding.id));
    return lotsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(l.invLotSaveError),
      ),
      data: (lots) => LotsView(
        lots: lots,
        cost: InvestmentCostCalculator.compute(lots),
        holdingTicker: holding.ticker,
        onAdd: () => _openEditor(context, ref, null),
        onEdit: (lot) => _openEditor(context, ref, lot),
        onDelete: (lot) => _confirmDelete(context, ref, lot),
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    InvestmentLot? lot,
  ) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => InvestmentLotEditorSheet(holding: holding, lot: lot),
    );
    ref.invalidate(holdingLotsProvider(holding.id));
    ref.invalidate(holdingsProvider);
    ref.invalidate(portfolioProvider);
    ref.invalidate(dashboardProvider);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    InvestmentLot lot,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.invLotDeleteConfirmTitle),
        content: Text(l.invLotDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.invLotCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: context.app.colors.expense,
            ),
            child: Text(l.invLotDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final service = await ref.read(holdingLotsServiceProvider.future);
    await service.deleteLot(lot.id);
    ref.invalidate(holdingLotsProvider(holding.id));
    ref.invalidate(holdingsProvider);
    ref.invalidate(portfolioProvider);
    ref.invalidate(dashboardProvider);
  }
}

/// Pure presentation of the lots list + summary. Kept independent of Riverpod
/// / Isar so it can be widget-tested deterministically.
class LotsView extends StatelessWidget {
  final List<InvestmentLot> lots;
  final LotCost cost;
  final String holdingTicker;
  final VoidCallback onAdd;
  final ValueChanged<InvestmentLot> onEdit;
  final ValueChanged<InvestmentLot> onDelete;

  const LotsView({
    super.key,
    required this.lots,
    required this.cost,
    required this.holdingTicker,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  String _money(int bps) => MoneyFormat.format(DecimalUtils.fromBps(bps));

  String _shares(int bps) => DecimalUtils.fromBps(bps).toString();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.app;
    return Padding(
      padding: EdgeInsets.all(app.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l.invLotSectionTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (lots.isNotEmpty)
                Text(
                  l.invLotCount(lots.length),
                  style: TextStyle(
                    fontSize: 12,
                    color: app.colors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (lots.isEmpty)
            Card(
              child: Padding(
                padding: EdgeInsets.all(app.spacing.md),
                child: Column(
                  children: [
                    Text(l.invLotEmpty, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const Key('lotAddButton'),
                      onPressed: onAdd,
                      icon: const Icon(Icons.add),
                      label: Text(l.invLotAdd),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            _summaryCard(context, l, app),
            const SizedBox(height: 12),
            for (final lot in lots)
              Card(
                child: ListTile(
                  title: Text(
                    '${_shares(lot.quantityBps)} ${l.invLotSummaryShares} · '
                    '${_money(lot.pricePerShareBps)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${lot.purchaseDate.day}/${lot.purchaseDate.month}/'
                    '${lot.purchaseDate.year}'
                    '${lot.commissionBps > 0 ? ' · ${l.invLotCommissionOptional}: ${_money(lot.commissionBps)}' : ''}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: Key('lotEdit_${lot.id}'),
                        tooltip: l.invLotEdit,
                        icon: const Icon(Icons.edit, size: 18),
                        onPressed: () => onEdit(lot),
                      ),
                      IconButton(
                        key: Key('lotDelete_${lot.id}'),
                        tooltip: l.invLotDelete,
                        icon: Icon(
                          Icons.delete,
                          size: 18,
                          color: app.colors.expense,
                        ),
                        onPressed: () => onDelete(lot),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('lotAddButton'),
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l.invLotAdd),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryCard(BuildContext context, AppLocalizations l, AppTheme app) {
    Widget cell(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: app.colors.onHero.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: app.colors.onHero,
            ),
          ),
        ],
      ),
    );
    return Card(
      color: app.colors.hero,
      child: Padding(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.invLotSummaryTitle,
              style: TextStyle(
                fontSize: 11,
                color: app.colors.onHero.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                cell(l.invLotSummaryTotalCost, _money(cost.totalCostBps)),
                cell(l.invLotSummaryShares, _shares(cost.totalQuantityBps)),
                cell(l.invLotSummaryAvgPrice, _money(cost.avgPriceBps)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
