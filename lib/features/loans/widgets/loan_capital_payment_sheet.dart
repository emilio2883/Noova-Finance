import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../data/models/loan.dart';
import '../../../data/models/loan_payment.dart';
import '../../../shared/widgets/date_picker_field.dart';

/// Sheet used from the loan card menu to record an extraordinary principal
/// payment. Returns the unsaved [LoanPayment] via `Navigator.pop`; the caller
/// persists it and invalidates the loan providers.
class LoanCapitalPaymentSheet extends StatefulWidget {
  final Loan loan;

  const LoanCapitalPaymentSheet({super.key, required this.loan});

  @override
  State<LoanCapitalPaymentSheet> createState() =>
      _LoanCapitalPaymentSheetState();
}

class _LoanCapitalPaymentSheetState extends State<LoanCapitalPaymentSheet> {
  final TextEditingController _amountCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = DecimalUtils.tryParse(_amountCtrl.text);
    if (amount == null || amount <= Decimal.zero) return;
    Navigator.pop(
      context,
      LoanPayment(
        loanId: widget.loan.id,
        fecha: _date,
        zAbonoCapitalBps: DecimalUtils.toBps(amount),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;
    final amount = DecimalUtils.tryParse(_amountCtrl.text);
    final valid = amount != null && amount > Decimal.zero;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.loansCapitalPaymentTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              l10n.loansCapitalPaymentSub,
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('loanCapitalAmount'),
              controller: _amountCtrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.loansCapitalAmount,
                prefixText: r'$ ',
              ),
            ),
            const SizedBox(height: 12),
            DatePickerField(
              key: const ValueKey('loanCapitalDate'),
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.commonCancel),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const ValueKey('loanCapitalSave'),
                  onPressed: valid ? _submit : null,
                  child: Text(l10n.commonSave),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
