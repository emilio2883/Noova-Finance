import 'package:flutter/material.dart';

import '../../core/utils/i18n_lite.dart';

/// Selector for a "day of the month" (1–31) with quick presets and a live
/// preview of the next occurrence.
///
/// Day 31 is used to mean "the last day of the month" in practice: the
/// recurrence engine clamps any day greater than the month's length to its
/// last day (spec 040/053).
class DayOfMonthField extends StatelessWidget {
  final int value; // 1..31
  final ValueChanged<int> onChanged;
  final String? labelText;
  final Key? fieldKey;

  const DayOfMonthField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.fieldKey,
  });

  static int effectiveDay(int year, int month, int day) {
    final last = DateTime(year, month + 1, 0).day;
    return day > last ? last : day;
  }

  /// First date on/after [from] with the given [day] (clamped to month end).
  static DateTime nextOccurrence(int day, {DateTime? from}) {
    final now = from ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var candidate = DateTime(
      now.year,
      now.month,
      effectiveDay(now.year, now.month, day),
    );
    if (candidate.isBefore(today)) {
      final ny = now.month == 12 ? now.year + 1 : now.year;
      final nm = now.month == 12 ? 1 : now.month + 1;
      candidate = DateTime(ny, nm, effectiveDay(ny, nm, day));
    }
    return candidate;
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _DayOfMonthSheet(initial: value),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final nextLabel = MaterialLocalizations.of(context)
        .formatMediumDate(nextOccurrence(value));
    final style = TextStyle(
      fontSize: 11,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: fieldKey ?? const ValueKey('dayOfMonthField'),
          borderRadius: BorderRadius.circular(8),
          onTap: () => _pick(context),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText:
                  labelText ?? tr(context, 'Día del mes', 'Day of month'),
              isDense: true,
              suffixIcon: const Icon(Icons.calendar_month, size: 18),
            ),
            child: Text(tr(context, 'Día $value', 'Day $value')),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          tr(context, 'Próximo pago: $nextLabel', 'Next payment: $nextLabel'),
          style: style,
        ),
        if (value >= 29)
          Text(
            tr(
              context,
              'En meses sin ese día se usa el último día.',
              'In months without that day, the last day is used.',
            ),
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _DayOfMonthSheet extends StatefulWidget {
  final int initial;
  const _DayOfMonthSheet({required this.initial});

  @override
  State<_DayOfMonthSheet> createState() => _DayOfMonthSheetState();
}

class _DayOfMonthSheetState extends State<_DayOfMonthSheet> {
  late int _sel = widget.initial.clamp(1, 31);

  @override
  Widget build(BuildContext context) {
    final days = List<int>.generate(31, (i) => i + 1);
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, 'Día del mes', 'Day of month'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              tr(context, 'Atajos', 'Shortcuts'),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ActionChip(
                  label: Text(tr(context, 'Día 1 (inicio)', 'Day 1 (start)')),
                  onPressed: () => Navigator.pop(context, 1),
                ),
                ActionChip(
                  label: Text(tr(context, 'Día 15', 'Day 15')),
                  onPressed: () => Navigator.pop(context, 15),
                ),
                ActionChip(
                  label: Text(tr(context, 'Último día', 'Last day')),
                  onPressed: () => Navigator.pop(context, 31),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final d in days)
                  ChoiceChip(
                    label: Text('$d'),
                    selected: _sel == d,
                    onSelected: (_) => setState(() => _sel = d),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(
                      context,
                      'Próximo: ${MaterialLocalizations.of(context).formatMediumDate(DayOfMonthField.nextOccurrence(_sel))}',
                      'Next: ${MaterialLocalizations.of(context).formatMediumDate(DayOfMonthField.nextOccurrence(_sel))}',
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _sel),
                  child: Text(tr(context, 'Listo', 'Done')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
