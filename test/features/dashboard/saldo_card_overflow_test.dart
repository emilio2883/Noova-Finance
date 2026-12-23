import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/features/dashboard/widgets/saldo_card.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

void main() {
  testWidgets('SaldoCard no desborda a textScale 2.0', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: NoovaTheme.lightTheme,
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: const SizedBox(
                width: 360,
                child: SaldoCard(
                  disponibleFormatted: '-\$25,000.00',
                  saldoFormatted: '\$123,456.78',
                  pendingFormatted: '\$12,345.67',
                  deltaFormatted: '-\$1,234.56',
                  deltaPositive: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
