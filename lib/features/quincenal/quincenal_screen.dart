import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/category.dart';
import '../../data/models/search_filters.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/services/saldo_calculator.dart';
import '../../shared/ui/error_state.dart';
import '../../shared/ui/loading_state.dart';
import '../../shared/widgets/animated_progress_bar.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../../theme/app_radii.dart';
import '../transaction/quick_add_modal.dart';
import '../transaction/transaction_detail_screen.dart';

class _Data {
  final List<Transaction> txns;
  final Map<int, Category> categories;
  _Data(this.txns, this.categories);
}

const _monthNames = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];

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

  (DateTime, DateTime) _rangeFor(DateTime a) {
    if (_view == 0) {
      return (QuincenaUtils.quincenaStart(a), QuincenaUtils.quincenaEnd(a));
    } else if (_view == 1) {
      return (QuincenaUtils.monthStart(a), QuincenaUtils.monthEnd(a));
    }
    return (QuincenaUtils.yearStart(a), QuincenaUtils.yearEnd(a));
  }

  (DateTime, DateTime) get _range => _rangeFor(_anchor);

  (DateTime, DateTime) get _prevRange {
    DateTime prev;
    if (_view == 0) {
      prev = _anchor.day <= 15
          ? DateTime(_anchor.year, _anchor.month - 1, 16)
          : DateTime(_anchor.year, _anchor.month, 1);
    } else if (_view == 1) {
      prev = DateTime(_anchor.year, _anchor.month - 1, 1);
    } else {
      prev = DateTime(_anchor.year - 1, 1, 1);
    }
    return _rangeFor(prev);
  }

  String get _label {
    if (_view == 0) return QuincenaUtils.quincenaLabel(_anchor);
    if (_view == 1) return '${_monthNames[_anchor.month - 1]} ${_anchor.year}';
    return 'Año ${_anchor.year}';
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
    final selected = {..._mFilters.categoryIds};
    final leaves = cats.values.where((c) => !c.isGroup && c.isActive).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
                    const Text('Categorías',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        setState(() => _mFilters =
                            _mFilters.copyWith(categoryIds: selected));
                        Navigator.pop(ctx);
                      },
                      child: const Text('Aplicar'),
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
      setState(() => _mFilters =
          _mFilters.copyWith(from: picked.start, to: picked.end));
    }
  }

  Future<void> _mfPickAmount() async {
    final minCtrl = TextEditingController(
        text: _mFilters.minBps == null ? '' : (_mFilters.minBps! / 10000).toString());
    final maxCtrl = TextEditingController(
        text: _mFilters.maxBps == null ? '' : (_mFilters.maxBps! / 10000).toString());
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rango de importe'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: minCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Mínimo')),
          TextField(
              controller: maxCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Máximo')),
        ]),
        actions: [
          TextButton(
              onPressed: () {
                setState(() => _mFilters =
                    _mFilters.copyWith(minBps: null, maxBps: null));
                Navigator.pop(ctx);
              },
              child: const Text('Quitar')),
          FilledButton(
              onPressed: () {
                int? toBps(String s) {
                  final d = double.tryParse(s.replaceAll(',', '').trim());
                  return d == null ? null : (d * 10000).round();
                }

                setState(() => _mFilters = _mFilters.copyWith(
                    minBps: toBps(minCtrl.text), maxBps: toBps(maxCtrl.text)));
                Navigator.pop(ctx);
              },
              child: const Text('Aplicar')),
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
      Map<int, Decimal> byCat, Map<int, Category> cats) {
    final principals = cats.values
        .where((k) =>
            k.isGroup &&
            k.parentId == null &&
            k.isActive &&
            k.type == TransactionType.expense)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final groups = <_GroupTotal>[];
    for (final p in principals) {
      final children = cats.values
          .where((k) => k.parentId == p.id && k.isActive)
          .toList()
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
    groups.sort((a, b) => b.total.compareTo(a.total));
    return groups;
  }

  Future<void> _openAdd() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consumo'),
        actions: [
          IconButton(
            tooltip: 'Ver análisis',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/charts'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        backgroundColor: c.primary,
        foregroundColor: c.textOnPrimary,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState();
          }
          if (snapshot.hasError) {
            return ErrorState(
                message: 'No pudimos cargar el consumo.',
                onRetry: () => setState(() {}));
          }
          final data = snapshot.data!;
          final range = _range;
          final start = range.$1;
          final end = range.$2;

          final ingresos = SaldoCalculator.ingresos(data.txns, start, end);
          final gastos = SaldoCalculator.gastos(data.txns, start, end);
          final utilidad = ingresos - gastos;
          final byCat = SaldoCalculator.gastosPorCategoria(data.txns, start, end);
          final ingByCat =
              SaldoCalculator.ingresosPorCategoria(data.txns, start, end);
          final prevRange = _prevRange;
          final prevGastos =
              SaldoCalculator.gastos(data.txns, prevRange.$1, prevRange.$2);
          final prevByCat =
              SaldoCalculator.gastosPorCategoria(data.txns, prevRange.$1, prevRange.$2);
          final curGroups = _groupExpenses(byCat, data.categories);
          final prevGroups = _groupExpenses(prevByCat, data.categories);

          final movs = data.txns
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
                        segments: const [
                          ButtonSegment(value: 0, label: Text('Quincena')),
                          ButtonSegment(value: 1, label: Text('Mes')),
                          ButtonSegment(value: 2, label: Text('Año')),
                        ],
                        selected: {_view},
                        onSelectionChanged: (s) => setState(() => _view = s.first),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                              onPressed: () => _shift(-1),
                              icon: const Icon(Icons.chevron_left)),
                          Expanded(
                            child: Text(_label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 15)),
                          ),
                          IconButton(
                              onPressed: () => _shift(1),
                              icon: const Icon(Icons.chevron_right)),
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
                      _stat('Ingresos', ingresos, 'base', c.income),
                      _stat('Gastos', gastos, _pct(gastos, ingresos), c.expense),
                      _stat('Utilidad', utilidad, _pct(utilidad, ingresos),
                          utilidad >= Decimal.zero ? c.income : c.expense),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _RitmoCard(gastos: gastos, ingresos: ingresos, start: start, end: end),
              const SizedBox(height: 12),
              _CompareCard(
                  curGastos: gastos,
                  prevGastos: prevGastos,
                  curGroups: curGroups,
                  prevGroups: prevGroups),
              const SizedBox(height: 16),
              _sectionTitle('INGRESOS POR CATEGORÍA', c),
              const SizedBox(height: 8),
              _CategoryBreakdown(
                  byCategory: ingByCat,
                  categories: data.categories,
                  pct: _pct,
                  total: ingresos,
                  color: c.income),
              const SizedBox(height: 16),
              _sectionTitle('GASTOS POR CATEGORÍA', c),
              const SizedBox(height: 8),
              _GroupedExpenses(
                  groups: _groupExpenses(byCat, data.categories),
                  pct: _pct,
                  total: gastos,
                  color: c.expense),
              const SizedBox(height: 16),
              _MovementsSection(
                movs: movs,
                categories: data.categories,
                filters: _mFilters,
                onType: (t) =>
                    setState(() => _mFilters = _mFilters.copyWith(type: t)),
                onCategories: () => _mfPickCategories(data.categories),
                onDates: _mfPickDates,
                onRecurring: (v) => setState(
                    () => _mFilters = _mFilters.copyWith(onlyRecurring: v)),
                onAmount: _mfPickAmount,
                onReset: () => setState(() => _mFilters = const SearchFilters()),
                onTap: (t) async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => TransactionDetailScreen(transaction: t)),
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

  Widget _sectionTitle(String text, dynamic c) => Text(text,
      style: TextStyle(
          color: c.textSecondary, fontSize: 12, letterSpacing: 1.5));

  Widget _stat(String label, Decimal value, String pctText, Color color) {
    return Column(
      children: [
        Text(label.toUpperCase(),
            style: TextStyle(color: context.app.colors.textSecondary, fontSize: 10)),
        Text(MoneyFormat.format(value),
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
        Text(pctText,
            style: TextStyle(color: context.app.colors.textSecondary, fontSize: 10)),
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
      return const Card(
          child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Sin datos en el periodo'))));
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
                          child: Text(categories[e.key]?.name ?? '...',
                              style: const TextStyle(fontSize: 13)),
                        ),
                        Text(
                            '${MoneyFormat.format(e.value)}  ·  ${pct(e.value, total)}',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AnimatedProgressBar(
                      value: max == Decimal.zero ? 0 : (e.value / max).toDouble(),
                      minHeight: 6,
                      borderRadius: AppRadii.standard.brXs,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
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
      return const Card(
          child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Sin datos en el periodo'))));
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
                          child: Text(g.parent.name,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700)),
                        ),
                        Text(
                            '${MoneyFormat.format(g.total)}  ·  ${pct(g.total, total)}',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AnimatedProgressBar(
                      value: max == Decimal.zero
                          ? 0
                          : (g.total / max).toDouble(),
                      minHeight: 6,
                      borderRadius: AppRadii.standard.brXs,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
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
                                child: Text('• ${ch.category.name}',
                                    style: const TextStyle(fontSize: 12)),
                              ),
                              Text(
                                  '${MoneyFormat.format(ch.amount)}  ·  ${pct(ch.amount, total)}',
                                  style: const TextStyle(fontSize: 11)),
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

class _RitmoCard extends StatelessWidget {
  final Decimal gastos;
  final Decimal ingresos;
  final DateTime start;
  final DateTime end;
  const _RitmoCard(
      {required this.gastos, required this.ingresos, required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final today = DateTime.now();
    final totalDays = end.difference(start).inDays + 1;
    int elapsed;
    if (today.isBefore(start)) {
      elapsed = 0;
    } else if (today.isAfter(end)) {
      elapsed = totalDays;
    } else {
      elapsed = today.difference(start).inDays + 1;
    }
    final avgDaily = elapsed > 0 ? gastos.toDouble() / elapsed : 0.0;
    final proj = totalDays > 0 ? avgDaily * totalDays : 0.0;
    final remainingDays = today.isBefore(start)
        ? totalDays
        : (today.isAfter(end) ? 0 : totalDays - elapsed);
    final net = ingresos.toDouble() - gastos.toDouble();
    final dispPerDay = remainingDays > 0 ? net / remainingDays : 0.0;

    Widget row(String k, String v, Color col) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(k, style: TextStyle(fontSize: 12, color: c.textSecondary)),
              Text(v,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: col)),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RITMO DEL PERÍODO',
                style: TextStyle(
                    color: c.textSecondary, fontSize: 11, letterSpacing: 1.2)),
            SizedBox(height: context.app.spacing.xs),
            row('Día $elapsed de $totalDays', 'Gastado ${_mm(gastos.toDouble())}', c.expense),
            row('Promedio diario', '${_mm(avgDaily)}/día', c.textSecondary),
            row('Proyección al cierre', _mm(proj),
                proj > ingresos.toDouble() ? c.expense : c.income),
            row('Disponible/día restante', _mm(dispPerDay),
                dispPerDay < 0 ? c.expense : c.income),
          ],
        ),
      ),
    );
  }
}

class _CompareCard extends StatelessWidget {
  final Decimal curGastos;
  final Decimal prevGastos;
  final List<_GroupTotal> curGroups;
  final List<_GroupTotal> prevGroups;
  const _CompareCard(
      {required this.curGastos,
      required this.prevGastos,
      required this.curGroups,
      required this.prevGroups});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final prevById = {for (final g in prevGroups) g.parent.id: g.total};
    final incs = <(String, Decimal, double)>[];
    for (final g in curGroups) {
      final pv = prevById[g.parent.id] ?? Decimal.zero;
      final d = g.total - pv;
      if (d > Decimal.zero) {
        final pct = pv == Decimal.zero ? 100.0 : d.toDouble() / pv.toDouble() * 100;
        incs.add((g.parent.name, d, pct));
      }
    }
    incs.sort((a, b) => b.$2.compareTo(a.$2));
    final overallPct = prevGastos == Decimal.zero
        ? (curGastos > Decimal.zero ? 100.0 : 0.0)
        : (curGastos.toDouble() - prevGastos.toDouble()) / prevGastos.toDouble() * 100;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('VS PERÍODO ANTERIOR',
                style: TextStyle(
                    color: c.textSecondary, fontSize: 11, letterSpacing: 1.2)),
            SizedBox(height: context.app.spacing.xs),
            Text(
              'Gastos ${_mm(curGastos.toDouble())} vs ${_mm(prevGastos.toDouble())} '
              '(${overallPct >= 0 ? '+' : ''}${overallPct.toStringAsFixed(0)}%)',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            if (incs.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: context.app.spacing.xs),
                child: Text('Sin aumentos vs el periodo anterior',
                    style: TextStyle(fontSize: 11, color: c.textSecondary)),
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
                      Expanded(child: Text(e.$1, style: const TextStyle(fontSize: 12))),
                      Text('+${_mm(e.$2.toDouble())} (+${e.$3.toStringAsFixed(0)}%)',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600, color: c.expense)),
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

class _MovementsSection extends StatelessWidget {
  final List<Transaction> movs;
  final Map<int, Category> categories;
  final SearchFilters filters;
  final ValueChanged<TransactionType?> onType;
  final VoidCallback onCategories;
  final VoidCallback onDates;
  final ValueChanged<bool> onRecurring;
  final VoidCallback onAmount;
  final VoidCallback onReset;
  final Future<void> Function(Transaction) onTap;
  const _MovementsSection({
    required this.movs,
    required this.categories,
    required this.filters,
    required this.onType,
    required this.onCategories,
    required this.onDates,
    required this.onRecurring,
    required this.onAmount,
    required this.onReset,
    required this.onTap,
  });

  List<Transaction> _apply() {
    return movs.where((t) {
      if (filters.type != null && t.type != filters.type) return false;
      if (filters.categoryIds.isNotEmpty &&
          !filters.categoryIds.contains(t.categoryId)) {
        return false;
      }
      if (filters.onlyRecurring && !t.isRecurring) return false;
      if (filters.from != null && t.date.isBefore(filters.from!)) return false;
      if (filters.to != null &&
          t.date.isAfter(DateTime(filters.to!.year, filters.to!.month,
              filters.to!.day, 23, 59, 59))) {
        return false;
      }
      if (filters.minBps != null && t.amountBps < filters.minBps!) return false;
      if (filters.maxBps != null && t.amountBps > filters.maxBps!) return false;
      return true;
    }).toList();
  }

  String _dateLabel() {
    if (filters.from == null && filters.to == null) return 'Fechas';
    String d(DateTime? x) => x == null ? '…' : '${x.day}/${x.month}';
    return '${d(filters.from)}–${d(filters.to)}';
  }

  String _amountLabel() {
    if (filters.minBps == null && filters.maxBps == null) return 'Importe';
    String m(int? b) => b == null
        ? '…'
        : MoneyFormat.format(Decimal.parse((b / 10000).toStringAsFixed(2)));
    return '${m(filters.minBps)}–${m(filters.maxBps)}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final filtered = _apply();

    final byDay = <DateTime, List<Transaction>>{};
    for (final t in filtered) {
      final key = DateTime(t.date.year, t.date.month, t.date.day);
      byDay.putIfAbsent(key, () => []).add(t);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));

    Widget typeChip(String label, TransactionType? v) => ChoiceChip(
          label: Text(label),
          selected: filters.type == v,
          onSelected: (_) => onType(v),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: context.app.spacing.sm),
        Text('MOVIMIENTOS (${filtered.length})',
            style: TextStyle(color: c.textSecondary, fontSize: 12, letterSpacing: 1.5)),
        SizedBox(height: context.app.spacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            typeChip('Todos', null),
            SizedBox(width: context.app.spacing.xs),
            typeChip('Ingresos', TransactionType.income),
            SizedBox(width: context.app.spacing.xs),
            typeChip('Gastos', TransactionType.expense),
            SizedBox(width: context.app.spacing.sm),
            ActionChip(
              avatar: const Icon(Icons.category_outlined, size: 16),
              label: Text(filters.categoryIds.isEmpty
                  ? 'Categorías'
                  : 'Categorías (${filters.categoryIds.length})'),
              onPressed: onCategories,
            ),
            SizedBox(width: context.app.spacing.xs),
            ActionChip(
              avatar: const Icon(Icons.date_range, size: 16),
              label: Text(_dateLabel()),
              onPressed: onDates,
            ),
            SizedBox(width: context.app.spacing.xs),
            FilterChip(
              label: const Text('Solo recurrentes'),
              selected: filters.onlyRecurring,
              onSelected: onRecurring,
            ),
            SizedBox(width: context.app.spacing.xs),
            ActionChip(
              avatar: const Icon(Icons.tune, size: 16),
              label: Text(_amountLabel()),
              onPressed: onAmount,
            ),
            if (!filters.isEmpty) ...[
              SizedBox(width: context.app.spacing.xs),
              TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt, size: 16),
                label: const Text('Limpiar'),
              ),
            ],
          ]),
        ),
        SizedBox(height: context.app.spacing.xs),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Sin movimientos con estos filtros')),
          )
        else
          for (final day in days) ...[
            Padding(
              padding: EdgeInsets.only(top: context.app.spacing.sm, bottom: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${day.day}/${day.month}/${day.year}',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: c.textSecondary)),
                  Text(_dayNet(byDay[day]!),
                      style: TextStyle(fontSize: 11, color: c.textSecondary)),
                ],
              ),
            ),
            for (final t in byDay[day]!) _tile(context, t, c),
          ],
      ],
    );
  }

  String _dayNet(List<Transaction> list) {
    var net = Decimal.zero;
    for (final t in list) {
      net += t.type == TransactionType.income ? t.amount : -t.amount;
    }
    return 'Neto ${MoneyFormat.format(net)}';
  }

  Widget _tile(BuildContext context, Transaction t, AppColors c) {
    final cat = categories[t.categoryId];
    final isIncome = t.type == TransactionType.income;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward,
          color: isIncome ? c.income : c.expense, size: 18),
      title: Text(cat?.name ?? 'Sin categoría'),
      subtitle: (t.description ?? '').isEmpty
          ? null
          : Text(t.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '${isIncome ? '+' : '-'}${MoneyFormat.format(t.amount)}',
        style: TextStyle(
            fontWeight: FontWeight.bold, color: isIncome ? c.income : c.expense),
      ),
      onTap: () => onTap(t),
    );
  }
}
