import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/price_snapshot.dart';
import '../../data/providers.dart';
import '../../data/services/portfolio_calculator.dart';
import '../../shared/ui/empty_state.dart';
import '../../shared/ui/error_state.dart';
import '../../shared/ui/loading_state.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../../shared/widgets/date_picker_field.dart';
import 'widgets/investments_settings_section.dart';
import '../../data/models/transaction.dart';
import '../../data/models/category.dart';
import '../../data/models/holding.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../transaction/providers/transaction_provider.dart';
import '../../data/models/recurring_rule.dart';
import '../../l10n/app_localizations.dart';
import 'portfolio_history.dart';
import 'investment_editor_sheet.dart';
import 'investment_actions.dart';
import 'investment_lots_section.dart';
import '../../core/services/notification_service.dart';

class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});
  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen> {
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _maybeScheduleNavReminder(),
    );
  }

  Future<void> _maybeScheduleNavReminder() async {
    final l10n = AppLocalizations.of(context);
    try {
      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final s = await settingsRepo.get();
      if (!s.navReminderEnabled) return;
      final holdings = await ref.read(holdingsProvider.future);
      final overdue = holdings
          .where(
            (h) =>
                h.valuationMode == 'nav' &&
                (h.navUpdatedAt == null ||
                    DateTime.now().difference(h.navUpdatedAt!).inDays > 35),
          )
          .toList();
      if (overdue.isEmpty) return;
      await NotificationService.scheduleMonthlyReminder(
        id: 4100,
        day: 1,
        hour: 9,
        minute: 0,
        title: l10n.invNotifTitle,
        body: l10n.invNotifBody(overdue.first.name),
        l10n: l10n,
      );
    } catch (_) {}
  }

  Future<void> _refreshPrices({bool silent = false}) async {
    final l10n = AppLocalizations.of(context);
    final holdings = await ref.read(holdingsProvider.future);
    final provider = ref.read(quoteProviderProvider);
    if (!provider.configured) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.invPricesNotConfigured)));
      }
      return;
    }
    setState(() => _refreshing = true);
    final snapRepo = await ref.read(priceSnapshotRepoProvider.future);
    var ok = 0;
    for (final h in holdings) {
      final q = await provider.quote(h.ticker);
      if (q != null) {
        final snap = PriceSnapshot(
          ticker: q.ticker,
          priceBps: q.priceBps,
          changePctBps: q.changePctBps,
          currency: q.currency,
        );
        snap.asOf = q.asOf;
        await snapRepo.insert(snap);
        ok++;
      }
    }
    ref.invalidate(latestPricesProvider);
    ref.invalidate(portfolioProvider);
    if (mounted) {
      setState(() => _refreshing = false);
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok == 0
                  ? l10n.invPricesFetchFailed
                  : l10n.invPricesUpdated(ok, holdings.length),
            ),
          ),
        );
      }
    }
  }

  String _money(int bps) => MoneyFormat.format(DecimalUtils.fromBps(bps));

  Future<void> _addAsset() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const InvestmentEditorSheet(),
    );
  }

  Future<void> _deleteHolding(Holding h) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.invDeleteAsset),
        content: Text(l10n.invDeleteConfirm(h.ticker)),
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
    ref.invalidate(dashboardProvider);
  }

  Future<void> _editHolding(Holding h) async {
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => InvestmentEditorSheet(holding: h),
    );
  }

  Future<void> _manageLots(Holding h) async {
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => InvestmentLotsSection(holding: h),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l = AppLocalizations.of(context);
    final portfolioAsync = ref.watch(portfolioProvider);
    final pricesAsync = ref.watch(latestPricesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.invTitle),
        actions: [
          PopupMenuButton<String>(
            tooltip: l.invMovementsTooltip,
            onSelected: (v) {
              if (v == 'div') _registerDividend();
              if (v == 'sale') _registerSale();
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'div', child: Text(l.invRegisterDividend)),
              PopupMenuItem(value: 'sale', child: Text(l.invRegisterSale)),
            ],
          ),
          IconButton(
            tooltip: l.invRefreshPrices,
            onPressed: _refreshing ? null : () => _refreshPrices(),
            icon: _refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAsset,
        icon: const Icon(Icons.add),
        label: Text(l.invAddAsset),
      ),
      bottomNavigationBar: const MainNavBar(location: '/investments'),
      body: portfolioAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(
          message: l.invLoadError,
          onRetry: () => ref.invalidate(portfolioProvider),
        ),
        data: (p) {
          if (p.valuations.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              children: [
                const InvestmentsSettingsSection(),
                EmptyState(
                  icon: Icons.trending_up,
                  title: l.invEmptyTitle,
                  message: l.invEmptyMessage,
                ),
              ],
            );
          }
          final prices =
              pricesAsync.asData?.value ?? const <String, PriceSnapshot>{};
          final stamps = <DateTime>[...prices.values.map((s) => s.asOf)];
          for (final v in p.valuations) {
            final h = v.holding;
            if (h.valuationMode == 'nav' && h.navUpdatedAt != null) {
              stamps.add(h.navUpdatedAt!);
            }
            if (h.valuationMode == 'manual' && h.manualUpdatedAt != null) {
              stamps.add(h.manualUpdatedAt!);
            }
          }
          final lastAsOf = stamps.isEmpty
              ? null
              : stamps.reduce((a, b) => a.isAfter(b) ? a : b);
          final overdueNav = p.valuations.where((v) {
            final h = v.holding;
            return h.valuationMode == 'nav' &&
                (h.navUpdatedAt == null ||
                    DateTime.now().difference(h.navUpdatedAt!).inDays > 35);
          }).toList();
          final dayPositive = p.dayChangeBps >= 0;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            children: [
              const InvestmentsSettingsSection(),
              Card(
                color: app.colors.hero,
                child: Padding(
                  padding: EdgeInsets.all(app.spacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.invPortfolioValue,
                        style: TextStyle(
                          color: app.colors.onHero.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _money(p.marketValueBps),
                        style: TextStyle(
                          color: app.colors.onHero,
                          fontSize: 26,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.invPortfolioToday(
                          '${dayPositive ? '+' : ''}${_money(p.dayChangeBps)}',
                          '${dayPositive ? '+' : ''}${p.dayChangePct.toStringAsFixed(2)}',
                        ),
                        style: TextStyle(
                          color: dayPositive
                              ? app.colors.income
                              : app.colors.expense,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (lastAsOf != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            l.invUpdatedAgo(_ago(lastAsOf)),
                            style: TextStyle(
                              color: app.colors.onHero.withValues(alpha: 0.6),
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (overdueNav.isNotEmpty)
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(app.spacing.md),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: app.colors.warning,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            overdueNav.first.holding.navUpdatedAt == null
                                ? l.invOverdueNav(overdueNav.first.holding.name)
                                : '${l.invOverdueNav(overdueNav.first.holding.name)} ${l.invOverdueLastDays(DateTime.now().difference(overdueNav.first.holding.navUpdatedAt!).inDays)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: app.colors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(app.spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l.invDistributionTitle,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${p.pnlPct >= 0 ? '+' : ''}${p.pnlPct.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: p.pnlBps >= 0
                                  ? app.colors.income
                                  : app.colors.expense,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 150,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 150,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 36,
                                  sections: _sections(p, app),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: _legend(p, app)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l.invPnlCost(_money(p.pnlBps), _money(p.costBasisBps)),
                        style: TextStyle(
                          fontSize: 12,
                          color: app.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _HistoryCard(),
              const SizedBox(height: 12),
              Text(
                l.invPositionsHeader(p.valuations.length),
                style: TextStyle(
                  color: app.colors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              for (final v in p.valuations)
                Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: InkWell(
                    onTap: () => _editHolding(v.holding),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _AssetAvatar(
                                ticker: v.holding.ticker,
                                name: v.holding.name,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.holding.ticker.isEmpty
                                          ? v.holding.name
                                          : v.holding.ticker,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      v.holding.ticker.isEmpty
                                          ? (v.mode == 'nav'
                                                ? '${(v.holding.quantityBps / 10000).toStringAsFixed(2)} cuotas'
                                                : 'Manual')
                                          : '${v.holding.name} · ${(v.weight * 100).toStringAsFixed(0)}%',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: app.colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (a) async {
                                  final h = v.holding;
                                  if (a == 'edit') {
                                    await _editHolding(h);
                                  } else if (a == 'del') {
                                    await _deleteHolding(h);
                                  } else if (a == 'lotes') {
                                    await _manageLots(h);
                                  } else if (a == 'nav') {
                                    await updateNavValue(context, ref, h);
                                  } else if (a == 'man') {
                                    await updateManualValue(context, ref, h);
                                  } else if (a == 'ap') {
                                    await registerContribution(context, ref, h);
                                  }
                                },
                                itemBuilder: (_) => [
                                  if (v.mode == 'market')
                                    PopupMenuItem(
                                      value: 'lotes',
                                      child: Text(l.invLotManage),
                                    ),
                                  if (v.mode == 'nav')
                                    PopupMenuItem(
                                      value: 'nav',
                                      child: Text(l.invUpdateNavShort),
                                    ),
                                  if (v.mode == 'nav')
                                    PopupMenuItem(
                                      value: 'ap',
                                      child: Text(l.invRegisterContribution),
                                    ),
                                  if (v.mode == 'manual')
                                    PopupMenuItem(
                                      value: 'man',
                                      child: Text(l.invUpdateValue),
                                    ),
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text(l.commonEdit),
                                  ),
                                  PopupMenuItem(
                                    value: 'del',
                                    child: Text(l.commonDelete),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _money(v.marketValueBps),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${v.pnlBps >= 0 ? '+' : ''}${_money(v.pnlBps)} '
                                    '(${v.pnlPct >= 0 ? '+' : ''}${v.pnlPct.toStringAsFixed(1)}%)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: v.pnlBps >= 0
                                          ? app.colors.income
                                          : app.colors.expense,
                                    ),
                                  ),
                                  if (prices.containsKey(
                                    v.holding.ticker.toUpperCase(),
                                  ))
                                    Builder(
                                      builder: (_) {
                                        final snap =
                                            prices[v.holding.ticker
                                                .toUpperCase()]!;
                                        final dayBps =
                                            v.marketValueBps *
                                            snap.changePctBps ~/
                                            10000;
                                        final dayPct =
                                            snap.changePctBps / 100.0;
                                        final up = dayBps >= 0;
                                        return Text(
                                          l.invPortfolioToday(
                                            '${up ? '+' : ''}${_money(dayBps)}',
                                            '${up ? '+' : ''}${dayPct.toStringAsFixed(2)}',
                                          ),
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: up
                                                ? app.colors.income
                                                : app.colors.expense,
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<int> _ensureCategory(String name, TransactionType type) async {
    final repo = await ref.read(categoryRepoProvider.future);
    final all = await repo.getAll();
    final f = all.where((c) => c.type == type && c.name == name).firstOrNull;
    if (f != null) return f.id;
    final c = Category(name: name, type: type);
    c
      ..isGroup = false
      ..isVariable = false
      ..isActive = true;
    return repo.insert(c);
  }

  Future<void> _registerDividend() async {
    final l10n = AppLocalizations.of(context);
    final amtCtrl = TextEditingController();
    final tkrCtrl = TextEditingController();
    var recurrent = false;
    var fecha = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(l10n.invRegisterDividend),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tkrCtrl,
                decoration: InputDecoration(
                  labelText: l10n.invFieldTickerOptional,
                ),
              ),
              TextField(
                controller: amtCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.commonAmount,
                  prefixText: r'$ ',
                ),
              ),
              DatePickerField(
                value: fecha,
                lastDate: DateTime.now(),
                onChanged: (d) => setSt(() => fecha = d),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.invDividendRecurringTitle),
                subtitle: Text(l10n.invDividendRecurringSub),
                value: recurrent,
                onChanged: (v) => setSt(() => recurrent = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final amt = DecimalUtils.tryParse(amtCtrl.text);
    if (amt == null || amt <= Decimal.zero) return;
    final catId = await _ensureCategory('Dividendos', TransactionType.income);
    final t = tkrCtrl.text.trim();
    final desc = t.isEmpty ? 'Dividendo' : 'Dividendo $t';
    if (recurrent) {
      final svc = ref.read(transactionServiceProvider);
      await svc.insert(
        date: fecha,
        amount: amt,
        type: TransactionType.income,
        categoryId: catId,
        description: desc,
        isRecurring: true,
        frequency: RecurringFrequency.monthly,
        activationDay: fecha.day,
      );
    } else {
      final txnRepo = await ref.read(transactionRepoProvider.future);
      await txnRepo.insert(
        Transaction(
          date: fecha,
          amountBps: amt.shift(4).toBigInt().toInt(),
          type: TransactionType.income,
          categoryId: catId,
          description: desc,
        ),
      );
    }
    ref.invalidate(dashboardProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            recurrent ? l10n.invDividendSavedRecurring : l10n.invDividendSaved,
          ),
        ),
      );
    }
  }

  Future<void> _registerSale() async {
    final holdings = await ref.read(holdingsProvider.future);
    if (holdings.isEmpty) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    int? hid = holdings.first.id;
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    var fecha = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(l10n.invRegisterSale),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: hid,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.invFieldAsset),
                items: [
                  for (final h in holdings)
                    DropdownMenuItem(
                      value: h.id,
                      child: Text(
                        '${h.ticker.trim().isEmpty ? (h.name.trim().isEmpty ? l10n.invFieldAsset : h.name) : '${h.ticker} · ${h.name}'}'
                        '${h.quantityBps > 0 ? ' (${(h.quantityBps / 10000).toStringAsFixed(2)})' : ''}',
                      ),
                    ),
                ],
                onChanged: (v) => setSt(() => hid = v),
              ),
              TextField(
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.invFieldQtyToSell),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.invFieldSalePrice,
                  prefixText: r'$ ',
                ),
              ),
              DatePickerField(
                value: fecha,
                lastDate: DateTime.now(),
                onChanged: (d) => setSt(() => fecha = d),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.invSell),
            ),
          ],
        ),
      ),
    );
    if (ok != true || hid == null) return;
    final h = holdings.firstWhere((x) => x.id == hid);
    final qty = DecimalUtils.tryParse(qtyCtrl.text);
    final price = DecimalUtils.tryParse(priceCtrl.text);
    if (qty == null || price == null || qty <= Decimal.zero) return;
    final qtyBps = qty.shift(4).toBigInt().toInt();
    final priceBps = price.shift(4).toBigInt().toInt();
    final soldQty = qtyBps > h.quantityBps ? h.quantityBps : qtyBps;
    if (soldQty <= 0) return;
    final costSold = soldQty * h.avgCostBps ~/ 10000;
    final proceeds = soldQty * priceBps ~/ 10000;
    final gain = proceeds - costSold;
    final hRepo = await ref.read(holdingRepoProvider.future);
    h.quantityBps -= soldQty;
    await hRepo.update(h);
    final txnRepo = await ref.read(transactionRepoProvider.future);
    final invCat = await _ensureCategory(
      'Inversiones',
      TransactionType.expense,
    );
    if (costSold > 0) {
      await txnRepo.insert(
        Transaction(
          date: fecha,
          amountBps: costSold,
          type: TransactionType.income,
          categoryId: invCat,
          description: 'Venta ${h.ticker} (capital)',
          isTransfer: true,
          holdingId: h.id,
        ),
      );
    }
    if (gain > 0) {
      final gc = await _ensureCategory(
        'Ganancias de inversión',
        TransactionType.income,
      );
      await txnRepo.insert(
        Transaction(
          date: fecha,
          amountBps: gain,
          type: TransactionType.income,
          categoryId: gc,
          description: 'Plusvalía ${h.ticker}',
          holdingId: h.id,
        ),
      );
    } else if (gain < 0) {
      final lc = await _ensureCategory(
        'Pérdidas de inversión',
        TransactionType.expense,
      );
      await txnRepo.insert(
        Transaction(
          date: fecha,
          amountBps: -gain,
          type: TransactionType.expense,
          categoryId: lc,
          description: 'Pérdida ${h.ticker}',
          holdingId: h.id,
        ),
      );
    }
    ref.invalidate(holdingsProvider);
    ref.invalidate(portfolioProvider);
    ref.invalidate(dashboardProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            gain == 0
                ? l10n.invSaleRegistered
                : l10n.invSaleRegisteredWith(
                    gain > 0 ? l10n.invGain : l10n.invLoss,
                    (gain.abs() / 10000).toStringAsFixed(2),
                  ),
          ),
        ),
      );
    }
  }

  String _ago(DateTime d) {
    final l10n = AppLocalizations.of(context);
    final mins = DateTime.now().difference(d).inMinutes;
    if (mins < 1) return l10n.invAgoMoments;
    if (mins < 60) return l10n.invAgoMins(mins);
    final h = mins ~/ 60;
    if (h < 24) return l10n.invAgoHours(h);
    return l10n.invAgoDays(h ~/ 24);
  }

  List<PieChartSectionData> _sections(PortfolioSummary p, AppTheme app) {
    final colors = [
      app.colors.primary,
      app.colors.income,
      app.colors.expense,
      app.colors.warning,
      Colors.deepPurpleAccent,
      Colors.orangeAccent,
    ];
    final entries = p.allocationByClass.entries
        .where((e) => e.value > 0)
        .toList();
    final total = entries.fold<int>(0, (a, e) => a + e.value);
    if (total <= 0) return [];
    var i = 0;
    return [
      for (final e in entries)
        PieChartSectionData(
          value: e.value.toDouble(),
          color: colors[i++ % colors.length],
          radius: 46,
          showTitle: false,
        ),
    ];
  }

  Widget _legend(PortfolioSummary p, AppTheme app) {
    final total = p.marketValueBps;
    final entries = p.allocationByClass.entries
        .where((e) => e.value > 0)
        .toList();
    final colors = [
      app.colors.primary,
      app.colors.income,
      app.colors.expense,
      app.colors.warning,
      Colors.deepPurpleAccent,
      Colors.orangeAccent,
    ];
    var i = 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  color: colors[i++ % colors.length],
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${e.key} ${total <= 0 ? 0 : (e.value / total * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _HistoryCard extends ConsumerStatefulWidget {
  const _HistoryCard();
  @override
  ConsumerState<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends ConsumerState<_HistoryCard> {
  static const _options = [('1M', 30), ('3M', 90), ('1A', 365), ('all', 0)];
  int _days = 90;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.app;
    final hist =
        ref.watch(priceHistoryProvider).asData?.value ??
        const <PriceSnapshot>[];
    final holdings =
        ref.watch(holdingsProvider).asData?.value ?? const <Holding>[];
    var pts = buildPortfolioHistory(holdings, hist);
    if (_days > 0) {
      final cutoff = DateTime.now().subtract(Duration(days: _days));
      pts = pts.where((p) => p.date.isAfter(cutoff)).toList();
    }
    final ret = historyReturnPct(pts);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l.invHistoryTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${ret >= 0 ? '+' : ''}${ret.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: ret >= 0 ? app.colors.income : app.colors.expense,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                for (final o in _options)
                  ChoiceChip(
                    label: Text(o.$1 == 'all' ? l.invPeriodAll : o.$1),
                    selected: _days == o.$2,
                    onSelected: (_) => setState(() => _days = o.$2),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (pts.length < 2)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  l.invHistoryEmpty,
                  style: TextStyle(
                    fontSize: 12,
                    color: app.colors.textSecondary,
                  ),
                ),
              )
            else
              SizedBox(
                height: 120,
                child: LineChart(
                  LineChartData(
                    minY:
                        pts
                            .map((p) => p.valueBps)
                            .reduce((a, b) => a < b ? a : b)
                            .toDouble() *
                        0.98,
                    maxY:
                        (pts
                                .map((p) => p.valueBps)
                                .reduce((a, b) => a > b ? a : b)
                                .toDouble() *
                            1.02) +
                        1,
                    titlesData: const FlTitlesData(show: false),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    lineTouchData: const LineTouchData(enabled: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < pts.length; i++)
                            FlSpot(i.toDouble(), pts[i].valueBps.toDouble()),
                        ],
                        isCurved: true,
                        barWidth: 2,
                        color: app.colors.primary,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: app.colors.primary.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AssetAvatar extends StatelessWidget {
  final String ticker;
  final String name;
  const _AssetAvatar({required this.ticker, required this.name});

  @override
  Widget build(BuildContext context) {
    final src = ticker.isNotEmpty ? ticker : name;
    final label = src.isEmpty
        ? '?'
        : (src.length >= 2 ? src.substring(0, 2) : src.substring(0, 1))
              .toUpperCase();
    final palette = [
      Colors.teal,
      Colors.indigo,
      Colors.orange,
      Colors.purple,
      Colors.blueGrey,
      Colors.green,
      Colors.brown,
    ];
    final color = palette[name.hashCode.abs() % palette.length];
    return CircleAvatar(
      radius: 18,
      backgroundColor: color.withValues(alpha: 0.9),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
