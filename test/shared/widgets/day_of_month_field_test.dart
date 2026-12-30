import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/shared/widgets/day_of_month_field.dart';

import '../../support/l10n.dart';

void main() {
  test('nextOccurrence clamps day 31 to the month end', () {
    expect(
      DayOfMonthField.nextOccurrence(31, from: DateTime(2026, 2, 1)),
      DateTime(2026, 2, 28),
    );
    expect(
      DayOfMonthField.nextOccurrence(31, from: DateTime(2026, 5, 1)),
      DateTime(2026, 5, 31),
    );
    // If the day already passed this month, roll to next month.
    expect(
      DayOfMonthField.nextOccurrence(5, from: DateTime(2026, 3, 10)),
      DateTime(2026, 4, 5),
    );
  });

  testWidgets('shows preview and a last-day shortcut sets 31', (t) async {
    int? picked;
    await t.pumpWidget(
      wrapL10n(
        Scaffold(body: DayOfMonthField(value: 5, onChanged: (d) => picked = d)),
        theme: NoovaTheme.lightTheme,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Día 5'), findsOneWidget);
    expect(find.textContaining('Próximo pago'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('dayOfMonthField')));
    await t.pumpAndSettle();
    await t.tap(find.text('Último día'));
    await t.pumpAndSettle();
    expect(picked, 31);
  });
}
