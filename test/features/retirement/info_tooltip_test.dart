import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/features/retirement/widgets/retirement_widgets.dart';

import '../../support/l10n.dart';

void main() {
  testWidgets('InfoTooltip abre y permanece hasta cerrar', (tester) async {
    await tester.pumpWidget(
      wrapL10n(
        const Scaffold(
          body: Center(child: InfoTooltip('Explicación persistente del campo')),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();
    expect(find.text('Explicación persistente del campo'), findsOneWidget);

    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.text('Explicación persistente del campo'), findsNothing);
  });
}
