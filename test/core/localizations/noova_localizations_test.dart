import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/localizations/noova_localizations.dart';

void main() {
  testWidgets('date picker header shows M for miércoles and no X', (t) async {
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: noovaLocalizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 16),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Abrir'));
    await t.pumpAndSettle();
    expect(find.text('X'), findsNothing);
    expect(find.text('M'), findsWidgets);
  });

  test('es calendar uses M for miércoles', () async {
    final localized = await const NoovaMaterialLocalizationsDelegate().load(
      const Locale('es'),
    );
    expect(localized.narrowWeekdays, <String>[
      'D',
      'L',
      'M',
      'M',
      'J',
      'V',
      'S',
    ]);
  });
}
