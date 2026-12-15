import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/features/loans/loan_wizard_screen.dart';

import '../../support/l10n.dart';

void main() {
  testWidgets('modo "Ya tengo" usa fecha de culminación (no plazo)', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: wrapL10n(const LoanWizardScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('wizard_saldo')), findsOneWidget);
    expect(find.byKey(const ValueKey('wizard_culminacion')), findsOneWidget);
    expect(find.byKey(const ValueKey('wizard_plazo')), findsNothing);
  });

  testWidgets('modo "Desde originación" muestra los campos de cálculo nuevos', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: wrapL10n(const LoanWizardScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('loanWizardContinue')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desde originación'));
    await tester.pumpAndSettle();

    for (final key in [
      'wizard_saldoInicial',
      'wizard_saldoCapital',
      'wizard_cuota',
      'wizard_tasa',
      'wizard_vencimiento',
      'wizard_feci',
      'wizard_seguro',
      'wizard_comision',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    expect(find.byKey(const ValueKey('wizard_monto')), findsNothing);
    expect(find.text('Mensual'), findsOneWidget);
  });
}
