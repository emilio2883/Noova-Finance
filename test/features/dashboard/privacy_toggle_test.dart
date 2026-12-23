import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/features/dashboard/widgets/saldo_card.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/shared/state/privacy_provider.dart';

Widget _app() => ProviderScope(
  child: MaterialApp(
    theme: NoovaTheme.lightTheme,
    locale: const Locale('es'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const Scaffold(
      body: SaldoCard(
        disponibleFormatted: '\$1,234.56',
        saldoFormatted: '\$2,000.00',
        pendingFormatted: '\$100.00',
        deltaFormatted: '+\$10.00',
        deltaPositive: true,
      ),
    ),
  ),
);

void main() {
  testWidgets('el ojo oculta/muestra el saldo', (t) async {
    await t.pumpWidget(_app());
    await t.pumpAndSettle();

    // Visible by default.
    expect(find.text('\$1,234.56'), findsOneWidget);
    expect(find.text(kMaskedAmount), findsNothing);

    // Tap the eye → masked.
    await t.tap(find.byKey(const ValueKey('saldoPrivacyToggle')));
    await t.pumpAndSettle();
    expect(find.text(kMaskedAmount), findsWidgets);
    expect(find.text('\$1,234.56'), findsNothing);

    // Tap again → shown.
    await t.tap(find.byKey(const ValueKey('saldoPrivacyToggle')));
    await t.pumpAndSettle();
    expect(find.text('\$1,234.56'), findsOneWidget);
  });
}
