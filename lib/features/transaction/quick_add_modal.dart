import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../core/utils/decimal_utils.dart';
import '../../data/models/recurring_rule.dart';
import '../../data/models/transaction.dart';
import 'providers/transaction_provider.dart';
import '../../shared/widgets/amount_input.dart';
import '../../shared/widgets/category_selector.dart';
import '../../shared/widgets/date_picker_field.dart';
import '../../theme/app_radii.dart';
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

class _QuickAddModalState extends ConsumerState<QuickAddModal> {
  TransactionType _type = TransactionType.expense;
  String _amountText = '';
  int? _categoryId;
  DateTime _date = DateTime.now();
  bool _recurring = false;
  bool _saveAndAnother = false;
  int _formKey = 0;
  String? _initialAmount;
  late final TextEditingController _descCtrl;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _categoryId = widget.initialCategoryId;
    _date = widget.initialDate ?? DateTime.now();
    _initialAmount = widget.initialAmountBps != null
        ? DecimalUtils.fromBps(widget.initialAmountBps!).toString()
        : null;
    _amountText = _initialAmount ?? '';
    _descCtrl = TextEditingController(text: widget.initialDescription ?? '');
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  bool get _isValid {
    final amount = DecimalUtils.tryParse(_amountText);
    return amount != null && amount > Decimal.zero && _categoryId != null;
  }

  Future<void> _save() async {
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
    if (!mounted) return;
    if (_saveAndAnother) {
      setState(() {
        _amountText = '';
        _initialAmount = null;
        _descCtrl.clear();
        _recurring = false;
        _formKey++;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guardado. Registra el siguiente.')),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = _type == TransactionType.expense;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.bannerText != null && widget.bannerText!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: context.app.colors.primary.withValues(alpha: 0.12),
                    borderRadius: AppRadii.standard.brMd,
                  ),
                  child: Text('Dijiste: "${widget.bannerText}"',
                      style: TextStyle(
                          fontSize: 12, color: context.app.colors.textSecondary)),
                ),
              // Income/Expense toggle
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Gasto'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Ingreso'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 16),

              // Amount
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: AppRadii.standard.brMd,
                ),
                child: AmountInput(
                  key: ValueKey(_formKey),
                  initialValue: _initialAmount,
                  onChanged: (v) => setState(() => _amountText = v),
                ),
              ),
              const SizedBox(height: 16),

              // Category
              CategorySelector(
                type: _type,
                selectedId: _categoryId,
                onChanged: (id) => setState(() => _categoryId = id),
              ),
              const SizedBox(height: 16),

              // Description (searchable)
              TextField(
                controller: _descCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  hintText: 'Ej. Supermercado, farmacia…',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 12),

              // Date
              DatePickerField(
                value: _date,
                onChanged: (d) => setState(() => _date = d),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(Icons.autorenew, color: context.app.colors.primary),
                title: const Text('Recurrente (cada mes)'),
                subtitle: const Text('Se generará automáticamente cada mes'),
                value: _recurring,
                onChanged: (v) => setState(() => _recurring = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(Icons.playlist_add, color: context.app.colors.primary),
                title: const Text('Guardar y otro'),
                subtitle: const Text('Mantén la ventana abierta para seguir registrando'),
                value: _saveAndAnother,
                onChanged: (v) => setState(() => _saveAndAnother = v),
              ),
              const SizedBox(height: 8),

              // Save
              FilledButton(
                onPressed: _isValid ? _save : null,
                style: FilledButton.styleFrom(
                  backgroundColor: isExpense ? context.app.colors.expense : context.app.colors.income,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Guardar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
