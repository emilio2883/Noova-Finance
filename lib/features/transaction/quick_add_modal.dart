import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/recurring_rule.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../../data/repositories/category_repo.dart';
import '../../data/models/category.dart';
import 'providers/transaction_provider.dart';
import 'providers/draft_provider.dart';
import '../../shared/widgets/amount_input.dart';
import '../../shared/widgets/category_selector.dart';
import '../../shared/widgets/date_picker_field.dart';
import '../../theme/app_radii.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

/// Quick transaction registration: amount -> category -> date -> save.
/// Max 3 taps from home (spec SC-001).
class QuickAddModal extends ConsumerStatefulWidget {
  final TransactionType initialType;
  final int? initialCategoryId;
  final int? initialAmountBps;
  final DateTime? initialDate;
  final String? initialDescription;
  final String? bannerText;
  const QuickAddModal({
    super.key,
    this.initialType = TransactionType.expense,
    this.initialCategoryId,
    this.initialAmountBps,
    this.initialDate,
    this.initialDescription,
    this.bannerText,
  });

  @override
  ConsumerState<QuickAddModal> createState() => _QuickAddModalState();
}

class _QuickAddModalState extends ConsumerState<QuickAddModal>
    with WidgetsBindingObserver {
  TransactionType _type = TransactionType.expense;
  String _amountText = '';
  int? _categoryId;
  DateTime _date = DateTime.now();
  bool _recurring = false;
  int _formKey = 0;
  String? _initialAmount;

  /// Disables the picker's auto-select of the first category. Kept true for a
  /// fresh form, flipped to false after "Guardar y otro" so the cleared form
  /// stays truly empty and does not re-register as a false draft (FR-008).
  bool _autoSelectFirst = true;
  late final TextEditingController _descCtrl;
  late final TextEditingController _isrCtrl;
  late final TextEditingController _eduCtrl;
  late final TextEditingController _cssCtrl;
  late final ActiveDraftCountNotifier _draft;
  bool _counted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _type = widget.initialType;
    _categoryId = widget.initialCategoryId;
    _date = widget.initialDate ?? DateTime.now();
    _initialAmount = widget.initialAmountBps != null
        ? DecimalUtils.fromBps(widget.initialAmountBps!).toString()
        : null;
    _amountText = _initialAmount ?? '';
    _descCtrl = TextEditingController(text: widget.initialDescription ?? '');
    _isrCtrl = TextEditingController();
    _eduCtrl = TextEditingController();
    _cssCtrl = TextEditingController();
    _draft = ref.read(activeDraftCountProvider.notifier);
    // A pre-filled modal (e.g. from voice or a category shortcut) counts as a
    // dirty draft as soon as it is shown.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _syncDraftRegistration(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _releaseDraftOnDispose();
    _descCtrl.dispose();
    _isrCtrl.dispose();
    _eduCtrl.dispose();
    _cssCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // A dirty draft is preserved by the root coordinator (spec FR-007).
    if (_hasDraftData) return;
    // Empty capture sheet: dismiss it on resume so it does not overlay Inicio
    // (spec FR-008 / plan D4b). No-op when not shown as a modal route.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.maybePop();
    });
  }

  /// Whether the form holds at least one user-provided datum. A freshly opened,
  /// empty modal is NOT a draft (spec FR-008).
  bool get _hasDraftData =>
      _amountText.trim().isNotEmpty ||
      _categoryId != null ||
      _descCtrl.text.trim().isNotEmpty;

  /// Registers this form as an open dirty draft (idempotent per instance).
  void _syncDraftRegistration() {
    if (_counted || !_hasDraftData) return;
    _counted = true;
    _draft.increment();
  }

  /// Releases the draft count for this form (on save). Runs during an event
  /// handler, so mutating the provider is safe here.
  void _releaseDraft() {
    if (!_counted) return;
    _counted = false;
    _draft.decrement();
  }

  /// Releases the draft when the modal is dismissed (swipe/tap-out/back). The
  /// provider cannot be modified while the widget tree is unmounting, so the
  /// decrement is deferred to a microtask.
  void _releaseDraftOnDispose() {
    if (!_counted) return;
    _counted = false;
    final notifier = _draft;
    scheduleMicrotask(() {
      try {
        notifier.decrement();
      } catch (_) {
        // Provider already disposed (app teardown): nothing to release.
      }
    });
  }

  bool get _isValid {
    final amount = DecimalUtils.tryParse(_amountText);
    return amount != null && amount > Decimal.zero && _categoryId != null;
  }

  Future<int> _ensureDeductionCategory(
    CategoryRepository repo,
    String name,
    String importKey,
    int? parentId, {
    int order = 0,
    bool isGroup = false,
  }) async {
    final existing = await repo.getByImportKey(importKey);
    if (existing != null) return existing.id;
    return repo.insert(
      Category(
        name: name,
        type: TransactionType.expense,
        importKey: importKey,
        parentId: parentId,
        isGroup: isGroup,
        order: order,
      ),
    );
  }

  Future<void> _save({bool keepOpen = true}) async {
    if (!_isValid) return;
    final service = ref.read(transactionServiceProvider);
    final desc = _descCtrl.text.trim();
    await service.insert(
      date: _date,
      amount: DecimalUtils.tryParse(_amountText)!,
      type: _type,
      categoryId: _categoryId!,
      description: desc.isEmpty ? null : desc,
      isRecurring: _recurring,
      frequency: RecurringFrequency.monthly,
      activationDay: _date.day,
    );
    // Nómina: registrar deducciones de ley como egresos separados.
    if (_type == TransactionType.income) {
      final catRepo = await ref.read(categoryRepoProvider.future);
      final ded = <String, TextEditingController>{
        'ISR': _isrCtrl,
        'Seguro Educativo': _eduCtrl,
        'Seguro Social': _cssCtrl,
      };
      final hasAny = ded.values.any(
        (t) => (DecimalUtils.tryParse(t.text) ?? Decimal.zero) > Decimal.zero,
      );
      if (hasAny) {
        final groupId = await _ensureDeductionCategory(
          catRepo,
          'Impuestos y Deducciones',
          'ded_group_pa',
          null,
          isGroup: true,
        );
        var order = 0;
        for (final e in ded.entries) {
          final amt = DecimalUtils.tryParse(e.value.text) ?? Decimal.zero;
          if (amt <= Decimal.zero) continue;
          final cid = await _ensureDeductionCategory(
            catRepo,
            e.key,
            'ded_${e.key.toLowerCase().replaceAll(' ', '_')}',
            groupId,
            order: order++,
          );
          await service.insert(
            date: _date,
            amount: amt,
            type: TransactionType.expense,
            categoryId: cid,
            description: e.key,
            isRecurring: false,
          );
        }
        ref.invalidate(categoryRepoProvider);
        ref.invalidate(dashboardProvider);
      }
    }
    if (!mounted) return;
    // Guardado: el borrador ya no está pendiente (spec FR-007 edge).
    _releaseDraft();
    if (keepOpen) {
      setState(() {
        // Deja el formulario realmente vacío para la siguiente captura; si se
        // retuviera cualquier campo, `_hasDraftData` quedaría true y un resume
        // preservaría una hoja vacía en lugar de ir a Inicio (bug T4/FR-008).
        _amountText = '';
        _initialAmount = null;
        _descCtrl.clear();
        _isrCtrl.clear();
        _eduCtrl.clear();
        _cssCtrl.clear();
        _categoryId = null;
        _type = widget.initialType;
        _date = DateTime.now();
        _recurring = false;
        // Evita que el selector vuelva a marcar una categoría por defecto y
        // re-registre el borrador recién limpiado.
        _autoSelectFirst = false;
        _formKey++;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).quickAddSavedNext)),
      );
    } else {
      Navigator.pop(context);
    }
  }

  String _tr(BuildContext ctx, String es, String en) =>
      Localizations.localeOf(ctx).languageCode == 'en' ? en : es;

  Decimal _dedSum() {
    Decimal s = Decimal.zero;
    for (final t in [_isrCtrl, _eduCtrl, _cssCtrl]) {
      s += DecimalUtils.tryParse(t.text) ?? Decimal.zero;
    }
    return s;
  }

  String _netPreview() {
    final gross = DecimalUtils.tryParse(_amountText) ?? Decimal.zero;
    final net = gross - _dedSum();
    return '\$${net.toStringAsFixed(2)}';
  }

  Widget _dedField(String label, TextEditingController ctrl) => TextField(
    controller: ctrl,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, isDense: true),
    onChanged: (_) => setState(() {}),
  );

  @override
  Widget build(BuildContext context) {
    final isExpense = _type == TransactionType.expense;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.bannerText != null &&
                        widget.bannerText!.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.app.colors.primary.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: AppRadii.standard.brMd,
                        ),
                        child: Text(
                          l10n.quickAddBanner(widget.bannerText!),
                          style: TextStyle(
                            fontSize: 12,
                            color: context.app.colors.textSecondary,
                          ),
                        ),
                      ),
                    // Income/Expense toggle
                    SegmentedButton<TransactionType>(
                      segments: [
                        ButtonSegment(
                          value: TransactionType.expense,
                          label: Text(l10n.quickAddExpense),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        ButtonSegment(
                          value: TransactionType.income,
                          label: Text(l10n.quickAddIncome),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (s) =>
                          setState(() => _type = s.first),
                    ),
                    const SizedBox(height: 16),

                    // Amount
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: AppRadii.standard.brMd,
                      ),
                      child: AmountInput(
                        key: ValueKey(_formKey),
                        initialValue: _initialAmount,
                        onChanged: (v) {
                          setState(() => _amountText = v);
                          _syncDraftRegistration();
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Category
                    CategorySelector(
                      type: _type,
                      selectedId: _categoryId,
                      autoSelectFirst: _autoSelectFirst,
                      onChanged: (id) {
                        setState(() => _categoryId = id);
                        _syncDraftRegistration();
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description (searchable)
                    Semantics(
                      label: l10n.quickAddDescLabel,
                      textField: true,
                      child: TextField(
                        controller: _descCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) {
                          setState(() {});
                          _syncDraftRegistration();
                        },
                        decoration: InputDecoration(
                          labelText: l10n.quickAddDescLabel,
                          hintText: l10n.quickAddDescHint,
                          prefixIcon: const Icon(Icons.notes),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Date
                    DatePickerField(
                      value: _date,
                      onChanged: (d) => setState(() => _date = d),
                    ),
                    if (_type == TransactionType.income) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: AppRadii.standard.brMd,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tr(
                                context,
                                'Deducciones de ley (opcional)',
                                'Legal deductions (optional)',
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(child: _dedField('ISR', _isrCtrl)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _dedField(
                                    _tr(
                                      context,
                                      'Seg. Educativo',
                                      'Educ. Ins.',
                                    ),
                                    _eduCtrl,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _dedField(
                                    _tr(context, 'Seg. Social', 'Soc. Sec.'),
                                    _cssCtrl,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${_tr(context, 'Neto estimado', 'Estimated net')}: '
                              '${_netPreview()}',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.app.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        Icons.autorenew,
                        color: context.app.colors.primary,
                      ),
                      title: Text(l10n.quickAddRecurring),
                      subtitle: Text(l10n.quickAddRecurringSub),
                      value: _recurring,
                      onChanged: (v) => setState(() => _recurring = v),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(color: context.app.colors.divider),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_isValid)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _tr(
                          context,
                          'Para guardar: monto mayor a 0 y una categoría.',
                          'To save: an amount greater than 0 and a category.',
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.app.colors.textSecondary,
                        ),
                      ),
                    ),

                  // Guardar y seguir (principal) · Cerrar (secundario)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('quickAddSave'),
                          onPressed: _isValid ? () => _save() : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: isExpense
                                ? context.app.colors.expense
                                : context.app.colors.income,
                            foregroundColor: const Color(0xFF071C2C),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(
                            l10n.quickAddSave,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        key: const ValueKey('quickAddClose'),
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.commonClose),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.quickAddSaveAndAnotherSub,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: context.app.colors.textSecondary,
                      ),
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
