import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/features/loans/loans_screen.dart';
import 'package:noova_finance/features/settings/settings_providers.dart';

import '../../support/l10n.dart';

void main() {
  testWidgets(
      'la feature Préstamos muestra los mismos switches que Ajustes (FR-001)',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingsProvider.overrideWith(
            (ref) async => AppSettings(
              loansEnabled: true,
              loanPaymentsToConsumo: true,
            ),
          ),
        ],
        child: wrapL10n(LoansListView(
          entries: const [],
          consolidated: Decimal.zero,
          onNew: _noop,
          onOpen: _ignore,
        )),
      ),
    );
    await tester.pump();

    expect(
        find.byKey(const ValueKey('settings_item_loans_show')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings_item_loans_mirror_consumo')),
        findsOneWidget);
  });
}

void _noop() {}
void _ignore(int _) {}
