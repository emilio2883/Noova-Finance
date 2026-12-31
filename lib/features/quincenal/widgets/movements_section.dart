import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_radii.dart';

import '../../../core/utils/money_format.dart';
import '../../../data/models/category.dart';
import '../../../data/models/search_filters.dart';
import '../../../data/models/transaction.dart';
import '../../../shared/ui/empty_state.dart';

/// Movements list (search/filter + long-press multi-select delete) for the
/// Consumo screen. Extracted from quincenal_screen.dart (spec 061).
class MovementsSection extends StatefulWidget {
  final List<Transaction> movs;
  final Map<int, Category> categories;
  final SearchFilters filters;
  final ValueChanged<TransactionType?> onType;
  final VoidCallback onCategories;
  final VoidCallback onDates;
  final ValueChanged<bool> onRecurring;
  final VoidCallback onAmount;
  final VoidCallback onReset;
  final VoidCallback onAdd;
  final Future<void> Function(Transaction) onTap;
  final Future<void> Function(Set<int>) onDelete;
  const MovementsSection({
    super.key,
    required this.movs,
    required this.categories,
    required this.filters,
    required this.onType,
    required this.onCategories,
    required this.onDates,
    required this.onRecurring,
    required this.onAmount,
    required this.onReset,
    required this.onAdd,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<MovementsSection> createState() => MovementsSectionState();
}

class MovementsSectionState extends State<MovementsSection> {
  final Set<int> _selected = <int>{};
  bool _selecting = false;

  List<Transaction> get movs => widget.movs;
  Map<int, Category> get categories => widget.categories;
  SearchFilters get filters => widget.filters;
  ValueChanged<TransactionType?> get onType => widget.onType;
  VoidCallback get onCategories => widget.onCategories;
  VoidCallback get onDates => widget.onDates;
  ValueChanged<bool> get onRecurring => widget.onRecurring;
  VoidCallback get onAmount => widget.onAmount;
  VoidCallback get onReset => widget.onReset;
  VoidCallback get onAdd => widget.onAdd;
  Future<void> Function(Transaction) get onTap => widget.onTap;

  void _enterSelection(Transaction t) {
    setState(() {
      _selecting = true;
      _selected
        ..clear()
        ..add(t.id);
    });
  }

  void _toggle(Transaction t) {
    setState(() {
      if (!_selected.add(t.id)) _selected.remove(t.id);
    });
  }

  void _exitSelection() {
    setState(() {
      _selected.clear();
      _selecting = false;
    });
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final count = _selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.quincenalDeleteSelectedTitle),
        content: Text(l10n.quincenalDeleteSelectedBody(count)),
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
    if (ok != true || !mounted) return;
    await widget.onDelete(Set<int>.of(_selected));
    if (mounted) _exitSelection();
  }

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
          t.date.isAfter(
            DateTime(
              filters.to!.year,
              filters.to!.month,
              filters.to!.day,
              23,
              59,
              59,
            ),
          )) {
        return false;
      }
      if (filters.minBps != null && t.amountBps < filters.minBps!) return false;
      if (filters.maxBps != null && t.amountBps > filters.maxBps!) return false;
      return true;
    }).toList();
  }

  String _dateLabel(AppLocalizations l10n) {
    if (filters.from == null && filters.to == null) return l10n.quincenalDates;
    String d(DateTime? x) => x == null ? '…' : '${x.day}/${x.month}';
    return '${d(filters.from)}–${d(filters.to)}';
  }

  String _amountLabel(AppLocalizations l10n) {
    if (filters.minBps == null && filters.maxBps == null) {
      return l10n.quincenalAmount;
    }
    String m(int? b) => b == null
        ? '…'
        : MoneyFormat.format(Decimal.parse((b / 10000).toStringAsFixed(2)));
    return '${m(filters.minBps)}–${m(filters.maxBps)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        Text(
          l10n.quincenalMovementsCount(filtered.length),
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
        if (_selecting)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: 0.12),
              borderRadius: AppRadii.standard.brMd,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _exitSelection,
                  icon: const Icon(Icons.close),
                  tooltip: l10n.commonCancel,
                ),
                Expanded(
                  child: Text(
                    l10n.quincenalSelectedCount(_selected.length),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton.icon(
                  onPressed: _selected.isEmpty ? null : _confirmDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.commonDelete),
                ),
              ],
            ),
          )
        else if (filtered.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.quincenalSelectHint,
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ),
        SizedBox(height: context.app.spacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              typeChip(l10n.commonAll, null),
              SizedBox(width: context.app.spacing.xs),
              typeChip(l10n.utilidadIngresos, TransactionType.income),
              SizedBox(width: context.app.spacing.xs),
              typeChip(l10n.utilidadGastos, TransactionType.expense),
              SizedBox(width: context.app.spacing.sm),
              ActionChip(
                avatar: const Icon(Icons.category_outlined, size: 16),
                label: Text(
                  filters.categoryIds.isEmpty
                      ? l10n.quincenalCategories
                      : l10n.quincenalCategoriesCount(
                          filters.categoryIds.length,
                        ),
                ),
                onPressed: onCategories,
              ),
              SizedBox(width: context.app.spacing.xs),
              ActionChip(
                avatar: const Icon(Icons.date_range, size: 16),
                label: Text(_dateLabel(l10n)),
                onPressed: onDates,
              ),
              SizedBox(width: context.app.spacing.xs),
              FilterChip(
                label: Text(l10n.quincenalOnlyRecurring),
                selected: filters.onlyRecurring,
                onSelected: onRecurring,
              ),
              SizedBox(width: context.app.spacing.xs),
              ActionChip(
                avatar: const Icon(Icons.tune, size: 16),
                label: Text(_amountLabel(l10n)),
                onPressed: onAmount,
              ),
              if (!filters.isEmpty) ...[
                SizedBox(width: context.app.spacing.xs),
                TextButton.icon(
                  onPressed: onReset,
                  icon: const Icon(Icons.restart_alt, size: 16),
                  label: Text(l10n.commonClear),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: context.app.spacing.xs),
        if (filtered.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: l10n.quincenalNoMovements,
            actionLabel: l10n.commonAdd,
            onAction: onAdd,
          )
        else
          for (final day in days) ...[
            Padding(
              padding: EdgeInsets.only(top: context.app.spacing.sm, bottom: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${day.day}/${day.month}/${day.year}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: c.textSecondary,
                    ),
                  ),
                  Text(
                    _dayNet(byDay[day]!, l10n),
                    style: TextStyle(
                      fontSize: 11,
                      color: c.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            for (final t in byDay[day]!) _tile(context, t, c),
          ],
      ],
    );
  }

  String _dayNet(List<Transaction> list, AppLocalizations l10n) {
    var net = Decimal.zero;
    for (final t in list) {
      net += t.type == TransactionType.income ? t.amount : -t.amount;
    }
    return l10n.quincenalNet(MoneyFormat.format(net));
  }

  Widget _tile(BuildContext context, Transaction t, AppColors c) {
    final l10n = AppLocalizations.of(context);
    final cat = categories[t.categoryId];
    final isIncome = t.type == TransactionType.income;
    final selected = _selecting && _selected.contains(t.id);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      selected: selected,
      selectedTileColor: c.primary.withValues(alpha: 0.12),
      leading: _selecting
          ? Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected ? c.primary : c.textSecondary,
              size: 20,
            )
          : Icon(
              isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              color: isIncome ? c.income : c.expense,
              size: 18,
            ),
      title: Text(cat?.name ?? l10n.quincenalNoCategory),
      subtitle: (t.description ?? '').isEmpty
          ? null
          : Text(t.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '${isIncome ? '+' : '-'}${MoneyFormat.format(t.amount)}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isIncome ? c.income : c.expense,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      onLongPress: () => _enterSelection(t),
      onTap: _selecting ? () => _toggle(t) : () => onTap(t),
    );
  }
}
