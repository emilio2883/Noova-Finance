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
import 'investment_editor_sheet.dart';

class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});
  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen> {
  bool _refreshing = false;

  Future<void> _refreshPrices({bool silent = false}) async {
    final holdings = await ref.read(holdingsProvider.future);
    final provider = ref.read(quoteProviderProvider);
    if (!provider.configured) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Precios no configurados (FINNHUB_API_KEY).')));
      }
      return;
    }
    setState(() => _refreshing = true);
    final snapRepo = await ref.read(priceSnapshotRepoProvider.future);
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
      }
    }
    ref.invalidate(latestPricesProvider);
    ref.invalidate(portfolioProvider);
    if (mounted) setState(() => _refreshing = false);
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

  Future<void> _edit(String ticker) async {
    final holdings = await ref.read(holdingsProvider.future);
    final h = holdings.where((x) => x.ticker == ticker).firstOrNull;
    if (h == null) return;
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => InvestmentEditorSheet(holding: h),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final portfolioAsync = ref.watch(portfolioProvider);
    final pricesAsync = ref.watch(latestPricesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inversiones'),
        actions: [
          IconButton(
            tooltip: 'Refrescar precios',
            onPressed: _refreshing ? null : () => _refreshPrices(),
            icon: _refreshing
                ? const SizedBox(
                    width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAsset,
        icon: const Icon(Icons.add),
        label: const Text('Agregar activo'),
      ),
      body: portfolioAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(
            message: 'No pudimos cargar tu portafolio.',
            onRetry: () => ref.invalidate(portfolioProvider)),
        data: (p) {
          if (p.valuations.isEmpty) {
            return EmptyState(
              icon: Icons.trending_up,
              title: 'Aún no tienes inversiones',
              message: 'Agrega tu primer activo para ver su valor y rentabilidad.',
            );
          }
          final prices = pricesAsync.asData?.value ?? const <String, PriceSnapshot>{};
          final lastAsOf = prices.values.isEmpty
              ? null
              : prices.values.map((s) => s.asOf).reduce((a, b) => a.isAfter(b) ? a : b);
          final dayPositive = p.dayChangeBps >= 0;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            children: [
              Card(
                color: app.colors.hero,
                child: Padding(
                  padding: EdgeInsets.all(app.spacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Valor del portafolio',
                          style: TextStyle(color: app.colors.onHero.withValues(alpha: 0.8), fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(_money(p.marketValueBps),
                          style: TextStyle(
                              color: app.colors.onHero,
                              fontSize: 26,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        'Hoy ${dayPositive ? '+' : ''}${_money(p.dayChangeBps)} '
                        '(${dayPositive ? '+' : ''}${p.dayChangePct.toStringAsFixed(2)}%)',
                        style: TextStyle(
                            color: dayPositive ? app.colors.income : app.colors.expense,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                      if (lastAsOf != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('Actualizado ${_ago(lastAsOf)}',
                              style: TextStyle(
                                  color: app.colors.onHero.withValues(alpha: 0.6),
                                  fontSize: 11)),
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
                          const Text('Distribución y rentabilidad',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            '${p.pnlPct >= 0 ? '+' : ''}${p.pnlPct.toStringAsFixed(1)}%',
                            style: TextStyle(
                                color: p.pnlBps >= 0 ? app.colors.income : app.colors.expense,
                                fontWeight: FontWeight.bold),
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
                      Text('P&L ${_money(p.pnlBps)} · Costo ${_money(p.costBasisBps)}',
                          style: TextStyle(fontSize: 12, color: app.colors.textSecondary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('POSICIONES (${p.valuations.length})',
                  style: TextStyle(
                      color: app.colors.textSecondary, fontSize: 12, letterSpacing: 1.2)),
              const SizedBox(height: 6),
              for (final v in p.valuations)
                Card(
                  child: ListTile(
                    title: Text('${v.holding.ticker} · ${v.holding.name}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${(v.holding.quantityBps / 10000).toStringAsFixed(2)} uds · '
                      'precio ${_money(v.priceBps)} · peso ${(v.weight * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(_money(v.marketValueBps),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          '${v.pnlPct >= 0 ? '+' : ''}${v.pnlPct.toStringAsFixed(1)}%',
                          style: TextStyle(
                              fontSize: 11,
                              color: v.pnlBps >= 0 ? app.colors.income : app.colors.expense),
                        ),
                      ],
                    ),
                    onTap: () => _edit(v.holding.ticker),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _ago(DateTime d) {
    final mins = DateTime.now().difference(d).inMinutes;
    if (mins < 1) return 'hace instantes';
    if (mins < 60) return 'hace $mins min';
    final h = mins ~/ 60;
    if (h < 24) return 'hace $h h';
    return 'hace ${h ~/ 24} día(s)';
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
    final entries = p.allocationByClass.entries.where((e) => e.value > 0).toList();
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
    final entries = p.allocationByClass.entries.where((e) => e.value > 0).toList();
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
            child: Row(children: [
              Container(width: 10, height: 10, color: colors[i++ % colors.length]),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${e.key} ${total <= 0 ? 0 : (e.value / total * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ),
      ],
    );
  }
}
