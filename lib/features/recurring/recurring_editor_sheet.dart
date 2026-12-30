import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/recurring_rule.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../shared/widgets/amount_input.dart';
import '../../shared/widgets/category_selector.dart';
import '../../shared/widgets/day_of_month_field.dart';
import '../../shared/widgets/date_picker_field.dart';
import '../dashboard/providers/dashboard_provider.dart';

/// Create/edit a recurring rule. Reused by Subscriptions (isSubscription=true).
class RecurringEditorSheet extends ConsumerStatefulWidget {
  final RecurringRule? rule;
  final bool isSubscription;
  final String? initialName;
  final int? initialAmountBps;
  final String? initialPeriod;
  final TransactionType? initialType;
  final int? initialCategoryId;
  final DateTime? initialStartDate;
  final String? initialLabel;
  final ValueChanged<RecurringRule>? onSaved;
  const RecurringEditorSheet({
    super.key,
    this.rule,
    this.isSubscription = false,
    this.initialName,
    this.initialAmountBps,
    this.initialPeriod,
    this.initialType,
    this.initialCategoryId,
    this.initialStartDate,
    this.initialLabel,
    this.onSaved,
  });

  @override
  ConsumerState<RecurringEditorSheet> createState() =>
      _RecurringEditorSheetState();
}

class _RecurringEditorSheetState extends ConsumerState<RecurringEditorSheet> {
  late TransactionType _type;
  late RecurringFrequency _frequency;
  late int _activationDay;
  late DateTime _startDate;
  DateTime? _endDate;
  late bool _active;
  int? _categoryId;
  String _amountText = '';
  late final TextEditingController _labelCtrl;
  String? _initialAmountText;
  bool _saving = false;

  // Subscription-specific state.
  int? _parentId;
  late final TextEditingController _subCtrl;
  String _subPeriod = 'mensual'; // manual | quincena | mensual | recurrente

  @override
  void initState() {
    super.initState();
    final r = widget.rule;
    _type = r?.type ?? widget.initialType ?? TransactionType.expense;
    _frequency = r?.frequency ?? RecurringFrequency.monthly;
    _startDate = r?.startDate ?? widget.initialStartDate ?? DateTime.now();
    _activationDay = r?.activationDay ?? _startDate.day;
    _endDate = r?.endDate;
    _active = r?.isActive ?? true;
    _categoryId = r?.categoryId ?? widget.initialCategoryId;
    _amountText = r == null ? '' : r.amount.toString();
    _labelCtrl = TextEditingController(
      text: r?.label ?? widget.initialLabel ?? '',
    );
    _subCtrl = TextEditingController();
    _initialAmountText = r != null
        ? r.amount.toString()
        : (widget.initialAmountBps != null
              ? DecimalUtils.fromBps(widget.initialAmountBps!).toString()
              : null);
    if (r == null && widget.initialAmountBps != null) {
      _amountText = DecimalUtils.fromBps(widget.initialAmountBps!).toString();
    }
    if (widget.isSubscription && widget.initialName != null) {
      _subCtrl.text = widget.initialName!;
    }
    if (widget.isSubscription && widget.initialPeriod != null) {
      _subPeriod = widget.initialPeriod!;
    }
    if (widget.isSubscription && r != null) {
      _loadExistingSub(r);
    }
  }

  Future<void> _loadExistingSub(RecurringRule r) async {
    final repo = await ref.read(categoryRepoProvider.future);
    final cat = await repo.getById(r.categoryId);
    if (cat != null && mounted) {
      setState(() {
        _parentId = cat.parentId;
        _subCtrl.text = cat.name;
        _subPeriod = !r.isActive
            ? 'manual'
            : (r.frequency == RecurringFrequency.quincenal
                  ? 'quincena'
                  : 'mensual');
        _active = r.isActive;
      });
    }
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _subCtrl.dispose();
    super.dispose();
  }

  bool get _valid =>
      DecimalUtils.tryParse(_amountText) != null &&
      DecimalUtils.tryParse(_amountText)! > Decimal.zero &&
      _categoryId != null;

  bool get _validSub =>
      DecimalUtils.tryParse(_amountText) != null &&
      DecimalUtils.tryParse(_amountText)! > Decimal.zero &&
      _parentId != null &&
      _subCtrl.text.trim().isNotEmpty;

  Future<void> _save() async {
    if (!_valid) return;
    setState(() => _saving = true);
    final recRepo = await ref.read(recurringRepoProvider.future);
    final amountBps = DecimalUtils.tryParse(_amountText)!
        .shift(4)
        .toBigInt()
        .toInt();
    final existing = widget.rule;
    final RecurringRule saved;
    if (existing != null) {
      existing
        ..categoryId = _categoryId!
        ..amountBps = amountBps
        ..frequency = _frequency
        ..type = _type
        ..activationDay = _activationDay
        ..isActive = _active
        ..startDate = _startDate
        ..endDate = _endDate
        ..label = _labelCtrl.text.trim().isEmpty ? null : _labelCtrl.text.trim()
        ..isSubscription = widget.isSubscription || existing.isSubscription;
      await recRepo.update(existing);
      saved = existing;
    } else {
      final rule = RecurringRule(
        categoryId: _categoryId!,
        amountBps: amountBps,
        frequency: _frequency,
        type: _type,
        activationDay: _activationDay,
        isActive: _active,
        startDate: _startDate,
        endDate: _endDate,
        label: _labelCtrl.text.trim().isEmpty ? null : _labelCtrl.text.trim(),
        isSubscription: widget.isSubscription,
      );
      rule.id = await recRepo.insert(rule);
      saved = rule;
    }
    try {
      final gen = await ref.read(recurringGeneratorProvider.future);
      await gen.generateDue();
    } catch (_) {}
    ref.invalidate(dashboardProvider);
    widget.onSaved?.call(saved);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _saveSubscription() async {
    if (!_validSub) return;
    setState(() => _saving = true);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final recRepo = await ref.read(recurringRepoProvider.future);
    final amountBps = DecimalUtils.tryParse(_amountText)!
        .shift(4)
        .toBigInt()
        .toInt();
    final freq = _subPeriod == 'quincena'
        ? RecurringFrequency.quincenal
        : RecurringFrequency.monthly;
    final active = _subPeriod != 'manual';
    final day = _subPeriod == 'quincena'
        ? (_activationDay == 16 ? 16 : 1)
        : _activationDay;
    final name = _subCtrl.text.trim();
    final existing = widget.rule;
    int subId;
    if (existing != null) {
      final cat = await catRepo.getById(existing.categoryId);
      if (cat != null) {
        cat
          ..name = name
          ..parentId = _parentId;
        await catRepo.update(cat);
      }
      subId = existing.categoryId;
      existing
        ..categoryId = subId
        ..amountBps = amountBps
        ..frequency = freq
        ..type = TransactionType.expense
        ..activationDay = day
        ..isActive = active
        ..startDate = _startDate
        ..label = name
        ..isSubscription = true;
      await recRepo.update(existing);
    } else {
      final c = Category(
        name: name,
        type: TransactionType.expense,
        parentId: _parentId,
      );
      c
        ..isGroup = false
        ..isVariable = true
        ..isActive = true;
      subId = await catRepo.insert(c);
      await recRepo.insert(
        RecurringRule(
          categoryId: subId,
          amountBps: amountBps,
          frequency: freq,
          type: TransactionType.expense,
          activationDay: day,
          isActive: active,
          startDate: _startDate,
          label: name,
          isSubscription: true,
        ),
      );
    }
    ref.invalidate(categoryRepoProvider);
    try {
      final gen = await ref.read(recurringGeneratorProvider.future);
      await gen.generateDue();
    } catch (_) {}
    ref.invalidate(dashboardProvider);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _createCategory() async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final repo = await ref.read(categoryRepoProvider.future);
    final principals = (await repo.getTopLevel(_type))
        .where((p) => p.isGroup)
        .toList();
    int? parentId;
    if (!mounted) return;
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(l10n.recurringNewCategory),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.commonName),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int?>(
                value: parentId,
                decoration: InputDecoration(
                  labelText: l10n.recurringParentCategory,
                ),
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(l10n.recurringNewParentCategory),
                  ),
                  for (final p in principals)
                    DropdownMenuItem<int?>(
                      value: p.id,
                      child: Text(l10n.recurringSubcategoryOf(p.name)),
                    ),
                ],
                onChanged: (v) => setSt(() => parentId = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: Text(l10n.commonCreate),
            ),
          ],
        ),
      ),
    );
    if (name == null || name.isEmpty) return;
    final id = await repo.insert(
      Category(name: name, type: _type, isVariable: true, parentId: parentId),
    );
    ref.invalidate(categoryRepoProvider);
    setState(() => _categoryId = id);
  }

  Future<void> _createPrincipal() async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.recurringNewParentCategory),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.commonName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(l10n.commonCreate),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final repo = await ref.read(categoryRepoProvider.future);
    final c = Category(name: name, type: _type);
    c
      ..isGroup = true
      ..isVariable = false
      ..isActive = true;
    final id = await repo.insert(c);
    ref.invalidate(categoryRepoProvider);
    setState(() => _parentId = id);
  }

  Widget _amountField(AppTheme app) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: app.radii.brMd,
    ),
    child: AmountInput(
      initialValue: _initialAmountText,
      onChanged: (v) => setState(() => _amountText = v),
    ),
  );

  Widget _subCategoryPicker(AppTheme app) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<Category>>(
      future: ref
          .read(categoryRepoProvider.future)
          .then((r) => r.getTopLevel(_type)),
      builder: (ctx, snap) {
        final list = snap.data ?? const <Category>[];
        final validValue = list.any((c) => c.id == _parentId)
            ? _parentId
            : null;
        return DropdownButtonFormField<int>(
          value: validValue,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.recurringCategoryExisting,
          ),
          hint: Text(l10n.recurringSelectCategory),
          items: [
            for (final c in list)
              DropdownMenuItem(value: c.id, child: Text(c.name)),
            DropdownMenuItem(
              value: -1,
              child: Text(l10n.recurringNewCategoryEllipsis),
            ),
          ],
          onChanged: (v) {
            if (v == -1) {
              _createPrincipal();
            } else {
              setState(() => _parentId = v);
            }
          },
        );
      },
    );
  }

  Widget _buildSubscription(AppTheme app) {
    final l10n = AppLocalizations.of(context);
    final periods = [
      ('manual', l10n.recurringPeriodManual),
      ('quincena', l10n.recurringPeriodBiweekly),
      ('mensual', l10n.commonMonthly),
      ('recurrente', l10n.recurringPeriodRecurring),
    ];
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(app.spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.rule == null
                    ? l10n.recurringNewSubscription
                    : l10n.recurringEditSubscription,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: app.spacing.md),
              _amountField(app),
              SizedBox(height: app.spacing.md),
              _subCategoryPicker(app),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _createPrincipal,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.recurringNewCategory),
                ),
              ),
              SizedBox(height: app.spacing.sm),
              TextField(
                controller: _subCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.recurringSubscriptionLabel,
                  hintText: l10n.recurringSubscriptionHint,
                ),
              ),
              SizedBox(height: app.spacing.sm),
              Text(
                l10n.recurringPeriodicity,
                style: TextStyle(fontSize: 12, color: app.colors.textSecondary),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in periods)
                    ChoiceChip(
                      label: Text(p.$2),
                      selected: _subPeriod == p.$1,
                      onSelected: (_) => setState(() => _subPeriod = p.$1),
                    ),
                ],
              ),
              if (_subPeriod != 'manual') ...[
                SizedBox(height: app.spacing.sm),
                if (_subPeriod == 'quincena')
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                        value: 1,
                        label: Text(l10n.recurringDayN(1)),
                      ),
                      ButtonSegment(
                        value: 16,
                        label: Text(l10n.recurringDayN(16)),
                      ),
                    ],
                    selected: {_activationDay == 16 ? 16 : 1},
                    onSelectionChanged: (s) =>
                        setState(() => _activationDay = s.first),
                  )
                else
                  DayOfMonthField(
                    value: _activationDay,
                    onChanged: (d) => setState(() => _activationDay = d),
                  ),
              ],
              SizedBox(height: app.spacing.sm),
              DatePickerField(
                value: _startDate,
                onChanged: (d) => setState(() => _startDate = d),
              ),
              SizedBox(height: app.spacing.md),
              FilledButton(
                onPressed: _validSub && !_saving ? _saveSubscription : null,
                child: Text(_saving ? l10n.recurringSaving : l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final app = context.app;
    if (widget.isSubscription) {
      return _buildSubscription(app);
    }
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(app.spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.rule == null
                    ? l10n.recurringNewRuleRecurring
                    : l10n.recurringEditRule,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: app.spacing.sm),
              TextField(
                controller: _labelCtrl,
                decoration: InputDecoration(
                  labelText: l10n.recurringLabelOptional,
                  hintText: l10n.recurringLabelHint,
                ),
              ),
              SizedBox(height: app.spacing.sm),
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text(l10n.commonExpense),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text(l10n.commonIncome),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              SizedBox(height: app.spacing.sm),
              _amountField(app),
              SizedBox(height: app.spacing.sm),
              CategorySelector(
                type: _type,
                selectedId: _categoryId,
                onChanged: (id) => setState(() => _categoryId = id),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _createCategory,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.recurringNewCategory),
                ),
              ),
              SizedBox(height: app.spacing.sm),
              SegmentedButton<RecurringFrequency>(
                segments: [
                  ButtonSegment(
                    value: RecurringFrequency.quincenal,
                    label: Text(l10n.commonBiweekly),
                  ),
                  ButtonSegment(
                    value: RecurringFrequency.monthly,
                    label: Text(l10n.commonMonthly),
                  ),
                ],
                selected: {_frequency},
                onSelectionChanged: (s) => setState(() {
                  _frequency = s.first;
                  _activationDay = s.first == RecurringFrequency.quincenal
                      ? 1
                      : _activationDay;
                }),
              ),
              SizedBox(height: app.spacing.sm),
              if (_frequency == RecurringFrequency.quincenal)
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 1, label: Text(l10n.recurringDayN(1))),
                    ButtonSegment(
                      value: 16,
                      label: Text(l10n.recurringDayN(16)),
                    ),
                  ],
                  selected: {_activationDay == 16 ? 16 : 1},
                  onSelectionChanged: (s) =>
                      setState(() => _activationDay = s.first),
                )
              else
                DayOfMonthField(
                  value: _activationDay,
                  onChanged: (d) => setState(() => _activationDay = d),
                ),
              SizedBox(height: app.spacing.sm),
              DatePickerField(
                value: _startDate,
                onChanged: (d) => setState(() => _startDate = d),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.recurringHasEndDate),
                value: _endDate != null,
                onChanged: (v) => setState(
                  () => _endDate = v
                      ? DateTime(
                          _startDate.year + 1,
                          _startDate.month,
                          _startDate.day,
                        )
                      : null,
                ),
              ),
              if (_endDate != null)
                DatePickerField(
                  value: _endDate!,
                  onChanged: (d) => setState(() => _endDate = d),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.commonActive),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              SizedBox(height: app.spacing.sm),
              FilledButton(
                onPressed: _valid && !_saving ? _save : null,
                child: Text(_saving ? l10n.recurringSaving : l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
