import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/category.dart';
import '../../data/models/search_filters.dart';
import 'widgets/movements_section.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/services/saldo_calculator.dart';
import '../../shared/ui/error_state.dart';
import '../../shared/widgets/noova_fab.dart';
import '../../shared/widgets/animated_progress_bar.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../../theme/app_radii.dart';
import '../transaction/quick_add_modal.dart';
import '../transaction/providers/transaction_provider.dart';
import '../transaction/transaction_detail_screen.dart';

class _Data {
  final List<Transaction> txns;
  final Map<int, Category> categories;
  _Data(this.txns, this.categories);
}

class QuincenalScreen extends ConsumerStatefulWidget {
  const QuincenalScreen({super.key});

  @override
  ConsumerState<QuincenalScreen> createState() => _QuincenalScreenState();
}

class _QuincenalScreenState extends ConsumerState<QuincenalScreen> {
  int _view = 0; // 0=quincena, 1=mes, 2=año
  DateTime _anchor = DateTime.now();
  SearchFilters _mFilters = const SearchFilters();
  late Future<_Data> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final txnRepo = await ref.read(transactionRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final txns = await txnRepo.getAll();
    final cats = await catRepo.getAll();
    return _Data(txns, {for (final c in cats) c.id: c});
  }

  Future<void> _deleteTransactions(Set<int> ids) async {
    await ref.read(transactionServiceProvider).deleteMany(ids);
    if (mounted) {
      setState(() {
        _future = _load();
      });
    }
  }

  (DateTime, DateTime) _rangeFor(DateTime a) {
    if (_view == 0) {
      return (QuincenaUtils.quincenaStart(a), QuincenaUtils.quincenaEnd(a));
    } else if (_view == 1) {
      return (QuincenaUtils.monthStart(a), QuincenaUtils.monthEnd(a));
    }
    return (QuincenaUtils.yearStart(a), QuincenaUtils.yearEnd(a));
  }

  (DateTime, DateTime) get _range => _rangeFor(_anchor);

  String get _label {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    if (_view == 0) {
      return QuincenaUtils.quincenaLabel(_anchor, languageCode: lang);
    }
    if (_view == 1) {
      return '${QuincenaUtils.monthAbbr(_anchor, languageCode: lang)} '
          '${_anchor.year}';
    }
    return l10n.quincenalYearLabel(_anchor.year);
  }

  void _shift(int d) {
    setState(() {
      if (_view == 0) {
        if (d > 0) {
          _anchor = _anchor.day <= 15
              ? DateTime(_anchor.year, _anchor.month, 16)
              : DateTime(_anchor.year, _anchor.month + 1, 1);
        } else {
          _anchor = _anchor.day <= 15
              ? DateTime(_anchor.year, _anchor.month - 1, 16)
              : DateTime(_anchor.year, _anchor.month, 1);
        }
      } else if (_view == 1) {
        _anchor = DateTime(_anchor.year, _anchor.month + d, 1);
      } else {
        _anchor = DateTime(_anchor.year + d, 1, 1);
      }
    });
  }

  Future<void> _mfPickCategories(Map<int, Category> cats) async {
    final l10n = AppLocalizations.of(context);
    final selected = {..._mFilters.categoryIds};
    final leaves = cats.values.where((c) => !c.isGroup && c.isActive).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          builder: (ctx, controller) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.quincenalCategories,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(
                          () => _mFilters = _mFilters.copyWith(
                            categoryIds: selected,
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      child: Text(l10n.commonApply),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  children: [
                    for (final c in leaves)
                      CheckboxListTile(
                        value: selected.contains(c.id),
                        title: Text(c.name),
                        onChanged: (v) => setSt(() {
                          if (v == true) {
                            selected.add(c.id);
                          } else {
                            selected.remove(c.id);
                          }
                        }),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _mfPickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: _mFilters.from != null && _mFilters.to != null
          ? DateTimeRange(start: _mFilters.from!, end: _mFilters.to!)
          : null,
    );
    if (picked != null) {
      setState(
        () =>
            _mFilters = _mFilters.copyWith(from: picked.start, to: picked.end),
      );
    }
  }

  Future<void> _mfPickAmount() async {
    final l10n = AppLocalizations.of(context);
    final minCtrl = TextEditingController(
      text: _mFilters.minBps == null
          ? ''
          : (_mFilters.minBps! / 10000).toString(),
    );
    final maxCtrl = TextEditingController(
      text: _mFilters.maxBps == null
          ? ''
          : (_mFilters.maxBps! / 10000).toString(),
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.quincenalAmountRange),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: minCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.quincenalMin),
            ),
            TextField(
              controller: maxCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.quincenalMax),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(
                () =>
                    _mFilters = _mFilters.copyWith(minBps: null, maxBps: null),
              );
              Navigator.pop(ctx);
            },
            child: Text(l10n.commonRemove),
          ),
          FilledButton(
            onPressed: () {
              int? toBps(String s) {
                final d = double.tryParse(s.replaceAll(',', '').trim());
                return d == null ? null : (d * 10000).round();
              }

              setState(
                () => _mFilters = _mFilters.copyWith(
                  minBps: toBps(minCtrl.text),
                  maxBps: toBps(maxCtrl.text),
                ),
              );
              Navigator.pop(ctx);
            },
            child: Text(l10n.commonApply),
          ),
        ],
      ),
    );
  }

  String _pct(Decimal part, Decimal total) {
    if (total == Decimal.zero) return '—';
    return '${(part.toDouble() / total.toDouble() * 100).toStringAsFixed(0)}%';
  }

  /// Groups expense amounts by principal category (e.g. Impuestos) so the
  /// breakdown shows the category together with its subcategories.
  List<_GroupTotal> _groupExpenses(
    Map<int, Decimal> byCat,
    Map<int, Category> cats,
  ) {
    final principals =
        cats.values
            .where(
              (k) =>
                  k.isGroup &&
                  k.parentId == null &&
                  k.isActive &&
                  k.type == TransactionType.expense,
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final groups = <_GroupTotal>[];
    for (final p in principals) {
      final children =
          cats.values.where((k) => k.parentId == p.id && k.isActive).toList()
            ..sort((a, b) => a.order.compareTo(b.order));
      var total = byCat[p.id] ?? Decimal.zero;
      final kids = <_ChildTotal>[];
      for (final ch in children) {
        final s = byCat[ch.id] ?? Decimal.zero;
        kids.add(_ChildTotal(ch, s));
        total += s;
      }
      groups.add(_GroupTotal(p, total, kids));
    }
    // Include standalone categories (no group) so every expense shows up.
    for (final s in cats.values.where(
      (k) =>
          !k.isGroup &&
          k.parentId == null &&
          k.isActive &&
          k.type == TransactionType.expense,
    )) {
      final total = byCat[s.id] ?? Decimal.zero;
      if (total > Decimal.zero) {
        groups.add(_GroupTotal(s, total, <_ChildTotal>[]));
      }
    }
    groups.sort((a, b) => b.total.compareTo(a.total));
    return groups;
  }

  Future<void> _openAdd() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const QuickAddModal(),
    );
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navConsumo),
        actions: [
          IconButton(
            tooltip: l10n.dashViewAnalysisTooltip,
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/charts'),
          ),
        ],
      ),
      floatingActionButton: NoovaFab(onTap: _openAdd),
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _QuincenalSkeleton();
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: l10n.quincenalLoadError,
              onRetry: () => setState(() {}),
            );
          }
          final data = snapshot.data!;
          final range = _range;
          final start = range.$1;
          final end = range.$2;

          final ingresos = SaldoCalculator.ingresos(data.txns, start, end);
          final gastos = SaldoCalculator.gastos(data.txns, start, end);
          final utilidad = ingresos - gastos;
          final byCat = SaldoCalculator.gastosPorCategoria(
            data.txns,
            start,
            end,
          );
          final ingByCat = SaldoCalculator.ingresosPorCategoria(
            data.txns,
            start,
            end,
          );

          final movs =
              data.txns
                  .where((t) => !t.date.isBefore(start) && !t.date.isAfter(end))
                  .toList()
                ..sort((a, b) => b.date.compareTo(a.date));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      SegmentedButton<int>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: 0,
                            label: Text(l10n.quincenalViewQuincena),
                          ),
                          ButtonSegment(
                            value: 1,
                            label: Text(l10n.quincenalViewMonth),
                          ),
                          ButtonSegment(
                            value: 2,
                            label: Text(l10n.quincenalViewYear),
                          ),
                        ],
                        selected: {_view},
                        onSelectionChanged: (s) =>
                            setState(() => _view = s.first),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => _shift(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              _label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _shift(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat(l10n.utilidadIngresos, ingresos, 'base', c.income),
                      _stat(
                        l10n.utilidadGastos,
                        gastos,
                        _pct(gastos, ingresos),
                        c.expense,
                      ),
                      _stat(
                        l10n.utilidadUtilidad,
                        utilidad,
                        _pct(utilidad, ingresos),
                        utilidad >= Decimal.zero ? c.income : c.expense,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _sectionTitle(l10n.quincenalIncomeByCategory, c),
              const SizedBox(height: 8),
              _CategoryBreakdown(
                byCategory: ingByCat,
                categories: data.categories,
                pct: _pct,
                total: ingresos,
                color: c.income,
              ),
              const SizedBox(height: 16),
              _sectionTitle(l10n.quincenalExpenseByCategory, c),
              const SizedBox(height: 8),
              _GroupedExpenses(
                groups: _groupExpenses(byCat, data.categories),
                pct: _pct,
                total: gastos,
                color: c.expense,
              ),
              const SizedBox(height: 16),
              MovementsSection(
                movs: movs,
                categories: data.categories,
                filters: _mFilters,
                onType: (t) =>
                    setState(() => _mFilters = _mFilters.copyWith(type: t)),
                onCategories: () => _mfPickCategories(data.categories),
                onDates: _mfPickDates,
                onRecurring: (v) => setState(
                  () => _mFilters = _mFilters.copyWith(onlyRecurring: v),
                ),
                onAmount: _mfPickAmount,
                onReset: () =>
                    setState(() => _mFilters = const SearchFilters()),
                onAdd: _openAdd,
                onDelete: _deleteTransactions,
                onTap: (t) async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TransactionDetailScreen(transaction: t),
                    ),
                  );
                  setState(() {
                    _future = _load();
                  });
                },
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const MainNavBar(location: '/quincenal'),
    );
  }

  Widget _sectionTitle(String text, dynamic c) => Text(
    text,
    style: TextStyle(color: c.textSecondary, fontSize: 12, letterSpacing: 1.5),
  );

  Widget _stat(String label, Decimal value, String pctText, Color color) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: context.app.colors.textSecondary,
            fontSize: 10,
          ),
        ),
        Text(
          MoneyFormat.format(value),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 15,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          pctText,
          style: TextStyle(
            color: context.app.colors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  final Map<int, Decimal> byCategory;
  final Map<int, Category> categories;
  final String Function(Decimal, Decimal) pct;
  final Decimal total;
  final Color color;

  const _CategoryBreakdown({
    required this.byCategory,
    required this.categories,
    required this.pct,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (byCategory.isEmpty) {
      final l10n = AppLocalizations.of(context);
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(child: Text(l10n.quincenalNoDataInPeriod)),
        ),
      );
    }
    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final max = entries.first.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            categories[e.key]?.name ?? '...',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Text(
                          '${MoneyFormat.format(e.value)}  ·  ${pct(e.value, total)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AnimatedProgressBar(
                      value: max == Decimal.zero
                          ? 0
                          : (e.value / max).toDouble(),
                      minHeight: 6,
                      borderRadius: AppRadii.standard.brXs,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      color: color,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChildTotal {
  final Category category;
  final Decimal amount;
  const _ChildTotal(this.category, this.amount);
}

class _GroupTotal {
  final Category parent;
  final Decimal total;
  final List<_ChildTotal> children;
  const _GroupTotal(this.parent, this.total, this.children);
}

/// Expenses grouped by principal category: header (Impuestos, Casa, ...) with
/// its total + percentage, then its subcategories that have spending.
class _GroupedExpenses extends StatelessWidget {
  final List<_GroupTotal> groups;
  final String Function(Decimal, Decimal) pct;
  final Decimal total;
  final Color color;

  const _GroupedExpenses({
    required this.groups,
    required this.pct,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      final l10n = AppLocalizations.of(context);
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(child: Text(l10n.quincenalNoDataInPeriod)),
        ),
      );
    }
    final max = groups.first.total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (final g in groups)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            g.parent.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${MoneyFormat.format(g.total)}  ·  ${pct(g.total, total)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AnimatedProgressBar(
                      value: max == Decimal.zero
                          ? 0
                          : (g.total / max).toDouble(),
                      minHeight: 6,
                      borderRadius: AppRadii.standard.brXs,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      color: color,
                    ),
                    for (final ch in g.children)
                      if (ch.amount != Decimal.zero)
                        Padding(
                          padding: const EdgeInsets.only(left: 10, top: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '• ${ch.category.name}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              Text(
                                '${MoneyFormat.format(ch.amount)}  ·  ${pct(ch.amount, total)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _mm(double v) => MoneyFormat.format(Decimal.parse(v.toStringAsFixed(2)));

// ignore: unused_element
class _CompareCard extends StatelessWidget {
  final Decimal curGastos;
  final Decimal prevGastos;
  final List<_GroupTotal> curGroups;
  final List<_GroupTotal> prevGroups;
  const _CompareCard({
    required this.curGastos,
    required this.prevGastos,
    required this.curGroups,
    required this.prevGroups,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    final prevById = {for (final g in prevGroups) g.parent.id: g.total};
    final incs = <(String, Decimal, double)>[];
    for (final g in curGroups) {
      final pv = prevById[g.parent.id] ?? Decimal.zero;
      final d = g.total - pv;
      if (d > Decimal.zero) {
        final pct = pv == Decimal.zero
            ? 100.0
            : d.toDouble() / pv.toDouble() * 100;
        incs.add((g.parent.name, d, pct));
      }
    }
    incs.sort((a, b) => b.$2.compareTo(a.$2));
    final overallPct = prevGastos == Decimal.zero
        ? (curGastos > Decimal.zero ? 100.0 : 0.0)
        : (curGastos.toDouble() - prevGastos.toDouble()) /
              prevGastos.toDouble() *
              100;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.quincenalVsPrevious,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 11,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: context.app.spacing.xs),
            Text(
              l10n.quincenalExpensesCompare(
                _mm(curGastos.toDouble()),
                _mm(prevGastos.toDouble()),
                '${overallPct >= 0 ? '+' : ''}${overallPct.toStringAsFixed(0)}%',
              ),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            if (incs.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: context.app.spacing.xs),
                child: Text(
                  l10n.quincenalNoIncreases,
                  style: TextStyle(fontSize: 11, color: c.textSecondary),
                ),
              )
            else ...[
              SizedBox(height: context.app.spacing.xs),
              for (final e in incs.take(3))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_upward, size: 14, color: c.expense),
                      SizedBox(width: context.app.spacing.xs),
                      Expanded(
                        child: Text(e.$1, style: const TextStyle(fontSize: 12)),
                      ),
                      Text(
                        '+${_mm(e.$2.toDouble())} (+${e.$3.toStringAsFixed(0)}%)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.expense,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Layout-matched loading skeleton for the Quincenal screen. Uses blocks only
/// (no text), so it satisfies the l10n guard and mirrors the header card, the
/// stats card and the movement rows while data loads.
class _QuincenalSkeleton extends StatelessWidget {
  const _QuincenalSkeleton();

  Widget _block(
    BuildContext context,
    double height, {
    double? width,
    double radius = 12,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        _block(context, 96),
        const SizedBox(height: 12),
        _block(context, 88),
        const SizedBox(height: 16),
        _block(context, 120),
        const SizedBox(height: 16),
        for (var i = 0; i < 5; i++) ...[
          _block(context, 20, width: 120, radius: 6),
          const SizedBox(height: 10),
          _block(context, 44),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
