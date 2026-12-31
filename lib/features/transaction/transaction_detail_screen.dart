import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../core/utils/decimal_utils.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/category.dart';
import '../../data/models/recurring_rule.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../recurring/recurring_editor_sheet.dart';
import '../../shared/widgets/category_selector.dart';
import '../../shared/widgets/date_picker_field.dart';
import 'providers/transaction_provider.dart';

import 'package:noova_finance/theme/app_theme.dart';

/// Full-screen view/edit/delete for a single transaction.
/// Replaces the old fixed bottom sheet (draggable, scrollable).
class TransactionDetailScreen extends ConsumerStatefulWidget {
  final Transaction transaction;
  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  ConsumerState<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends ConsumerState<TransactionDetailScreen> {
  late TextEditingController _amountCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _isrCtrl;
  late TextEditingController _socialSecurityCtrl;
  late TextEditingController _educationInsuranceCtrl;
  late TransactionType _type;
  late int _categoryId;
  late DateTime _date;
  bool _isSalary = false;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _amountCtrl = TextEditingController(text: t.amount.toString());
    _descCtrl = TextEditingController(text: t.description ?? '');
    _isrCtrl = TextEditingController();
    _socialSecurityCtrl = TextEditingController();
    _educationInsuranceCtrl = TextEditingController();
    _type = t.type;
    _categoryId = t.categoryId;
    _date = t.date;
    _loadSalaryInfo();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _isrCtrl.dispose();
    _socialSecurityCtrl.dispose();
    _educationInsuranceCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSalaryInfo() async {
    final catRepo = await ref.read(categoryRepoProvider.future);
    final cats = await catRepo.getAll();
    Category? category;
    for (final c in cats) {
      if (c.id == _categoryId) {
        category = c;
        break;
      }
    }
    final isSalary =
        category != null &&
        (category.name.toLowerCase().contains('salario') ||
            category.name.toLowerCase().contains('salary') ||
            (category.importKey?.toLowerCase() == 'salario') ||
            (category.importKey?.toLowerCase() == 'salary'));
    if (!isSalary) {
      if (mounted) setState(() => _isSalary = false);
      return;
    }
    final values = await ref
        .read(transactionServiceProvider)
        .getSalaryDeductions(widget.transaction);
    if (!mounted) return;
    setState(() {
      _isSalary = true;
      _isrCtrl.text = values['isr'] == Decimal.zero
          ? ''
          : values['isr']!.toString();
      _socialSecurityCtrl.text = values['social'] == Decimal.zero
          ? ''
          : values['social']!.toString();
      _educationInsuranceCtrl.text = values['education'] == Decimal.zero
          ? ''
          : values['education']!.toString();
    });
  }

  Future<void> _save() async {
    final amount = DecimalUtils.tryParse(_amountCtrl.text);
    if (amount == null || amount <= Decimal.zero) return;
    final t = widget.transaction
      ..amountBps = amount.shift(4).toBigInt().toInt()
      ..type = _type
      ..categoryId = _categoryId
      ..date = _date
      ..description = _descCtrl.text.trim().isEmpty
          ? null
          : _descCtrl.text.trim()
      ..updatedAt = DateTime.now();
    final service = ref.read(transactionServiceProvider);
    await service.update(t);
    if (_isSalary && _type == TransactionType.income) {
      await service.saveSalaryDeductions(
        salary: t,
        isr: DecimalUtils.tryParse(_isrCtrl.text) ?? Decimal.zero,
        social: DecimalUtils.tryParse(_socialSecurityCtrl.text) ?? Decimal.zero,
        education:
            DecimalUtils.tryParse(_educationInsuranceCtrl.text) ?? Decimal.zero,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.txnDeleteTitle),
        content: Text(l10n.txnDeleteConfirm),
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
    if (ok == true) {
      await ref.read(transactionServiceProvider).delete(widget.transaction.id);
      if (mounted) Navigator.pop(context);
    }
  }

  /// Crea una regla recurrente a partir del movimiento abierto y la vincula.
  /// Pensado para datos importados: convierte un gasto/ingreso existente en
  /// recurrente sin tener que crear la regla desde cero.
  Future<void> _makeRecurring() async {
    final l10n = AppLocalizations.of(context);
    final amount =
        DecimalUtils.tryParse(_amountCtrl.text) ?? widget.transaction.amount;
    final amountBps = amount.shift(4).toBigInt().toInt();
    RecurringRule? created;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.92,
        child: RecurringEditorSheet(
          initialType: _type,
          initialCategoryId: _categoryId,
          initialAmountBps: amountBps,
          initialStartDate: _date,
          initialLabel: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          onSaved: (rule) => created = rule,
        ),
      ),
    );
    final rule = created;
    if (ok != true || rule == null || !mounted) return;
    final t = widget.transaction
      ..amountBps = amountBps
      ..type = _type
      ..categoryId = _categoryId
      ..date = _date
      ..description = _descCtrl.text.trim().isEmpty
          ? null
          : _descCtrl.text.trim()
      ..isRecurring = true
      ..recurringRuleId = rule.id
      ..updatedAt = DateTime.now();
    await ref.read(transactionServiceProvider).update(t);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.txnRecurringCreated)));
      Navigator.pop(context);
    }
  }

  Widget _salaryDeductionsCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gross = DecimalUtils.tryParse(_amountCtrl.text) ?? Decimal.zero;
    final deductions =
        (DecimalUtils.tryParse(_isrCtrl.text) ?? Decimal.zero) +
        (DecimalUtils.tryParse(_socialSecurityCtrl.text) ?? Decimal.zero) +
        (DecimalUtils.tryParse(_educationInsuranceCtrl.text) ?? Decimal.zero);
    final net = gross - deductions;
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.txnSalaryDeductionsTitle,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.txnSalaryDeductionsSub,
              style: TextStyle(
                fontSize: 12,
                color: context.app.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _isrCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.txnSalaryIsr,
                      prefixText: r'$ ',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _socialSecurityCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.txnSalarySocialSecurity,
                      prefixText: r'$ ',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _educationInsuranceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.txnSalaryEducation,
                      prefixText: r'$ ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.txnSalaryNet(MoneyFormat.format(net)),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: context.app.colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isExpense = _type == TransactionType.expense;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.txnTitle),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: context.app.colors.expense),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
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
          const SizedBox(height: 20),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              labelText: l10n.commonAmount,
              prefixText: r'$ ',
            ),
          ),
          const SizedBox(height: 16),
          CategorySelector(
            type: _type,
            selectedId: _categoryId,
            onChanged: (id) {
              setState(() => _categoryId = id);
              _loadSalaryInfo();
            },
          ),
          const SizedBox(height: 16),
          DatePickerField(
            value: _date,
            onChanged: (d) => setState(() => _date = d),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descCtrl,
            decoration: InputDecoration(labelText: l10n.quickAddDescLabel),
          ),
          if (_isSalary && _type == TransactionType.income)
            _salaryDeductionsCard(context),
          if (widget.transaction.isRecurring)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.autorenew,
                    size: 16,
                    color: context.app.colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.txnRecurringHint,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.app.colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (!widget.transaction.isRecurring)
            Card(
              margin: const EdgeInsets.only(top: 16),
              child: ListTile(
                key: const ValueKey('txnMakeRecurring'),
                leading: Icon(
                  Icons.autorenew,
                  color: context.app.colors.primary,
                ),
                title: Text(l10n.txnMakeRecurring),
                subtitle: Text(l10n.txnMakeRecurringSub),
                trailing: const Icon(Icons.chevron_right),
                onTap: _makeRecurring,
              ),
            ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: isExpense
                  ? context.app.colors.expense
                  : context.app.colors.income,
              foregroundColor: const Color(0xFF071C2C),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              l10n.txnSaveChanges,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
