import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

/// Date picker field defaulting to today.
class DatePickerField extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  /// Optional bounds. By default the picker allows a very wide range so long
  /// obligations (e.g. a 40-year loan) are not artificially capped.
  final DateTime? firstDate;
  final DateTime? lastDate;

  const DatePickerField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: firstDate ?? DateTime(1950),
          lastDate: lastDate ?? DateTime(2200, 12, 31),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.dateLabel,
          suffixIcon: const Icon(Icons.calendar_today, size: 18),
        ),
        child: Text(
          '${value.day}/${value.month}/${value.year}',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
