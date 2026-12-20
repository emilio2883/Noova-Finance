import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/providers.dart';
import 'package:noova_finance/data/repositories/loan_payment_repo.dart';
import 'package:noova_finance/data/repositories/settings_repo.dart';
import 'package:noova_finance/features/loans/loans_providers.dart';
import 'package:noova_finance/features/loans/loans_screen.dart';
import 'package:noova_finance/features/loans/widgets/loan_capital_payment_sheet.dart';
import 'package:noova_finance/features/loans/widgets/loan_capital_payments_sheet.dart';

import '../../support/l10n.dart';

Loan _loan() =>
    Loan(
        nombre: 'Préstamo Test',
        principalBps: 100000,
        diaPago: 1,
        baseAnual: 360,
        convencion: Convencion.conv30360,
        modo: ModoPrestamo.calc,
      )
      ..id = 1
      ..fechaEmision = DateTime(2024, 1, 1);

class _FakePaymentRepo implements LoanPaymentRepository {
  final List<LoanPayment> store;
  _FakePaymentRepo(this.store);

  @override
  Future<List<LoanPayment>> byLoan(int loanId) async {
    final out = store.where((p) => p.loanId == loanId).toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
    return out;
  }

  @override
  Future<int> upsert(LoanPayment payment) async {
    final i = store.indexWhere((e) => e.id == payment.id);
    if (i >= 0) {
      store[i] = payment;
    } else {
      payment.id = store.length + 1;
      store.add(payment);
    }
    return payment.id;
  }

  @override
  Future<void> delete(int id) async => store.removeWhere((e) => e.id == id);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettings> get() async => AppSettings();
  @override
  Future<void> update(AppSettings s) async {}
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  testWidgets('loan card menu exposes Pago a capital', (t) async {
    final loan = _loan();
    final conds = [
      ConditionSegment(
        loanId: 1,
        fechaInicio: DateTime(2024, 1, 1),
        tasaBps: 0,
        cuotaBps: 10000,
      ),
    ];
    final entry = LoanListEntry.from(loan, conds, const []);
    Loan? selected;
    await t.pumpWidget(
      ProviderScope(
        child: wrapL10n(
          LoansListView(
            entries: [entry],
            consolidated: Decimal.zero,
            onNew: () {},
            onOpen: (_) {},
            onCapitalPayment: (loan) => selected = loan,
          ),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );

    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    expect(find.text('Pago a capital'), findsOneWidget);
    await t.tap(find.text('Pago a capital'));
    await t.pumpAndSettle();
    expect(selected?.nombre, 'Préstamo Test');
  });

  testWidgets('capital sheet returns a principal-only payment', (t) async {
    final loan = _loan();
    LoanPayment? result;
    await t.pumpWidget(
      ProviderScope(
        child: wrapL10n(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  result = await showModalBottomSheet<LoanPayment>(
                    context: ctx,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => LoanCapitalPaymentSheet(loan: loan),
                  );
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.tap(find.text('Abrir'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('loanCapitalAmount')), '1500');
    await t.pump();
    await t.tap(find.byKey(const ValueKey('loanCapitalSave')));
    await t.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.abonoCapitalBps, 15000000);
    expect(result!.cuotaBps, 0);
  });

  testWidgets('capital sheet edits an existing abono in place', (t) async {
    final loan = _loan();
    final existing = LoanPayment(
      loanId: 1,
      fecha: DateTime(2025, 1, 10),
      zAbonoCapitalBps: 10000000,
    )..id = 42;
    LoanPayment? result;
    await t.pumpWidget(
      ProviderScope(
        child: wrapL10n(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  result = await showModalBottomSheet<LoanPayment>(
                    context: ctx,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) =>
                        LoanCapitalPaymentSheet(loan: loan, initial: existing),
                  );
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.tap(find.text('Abrir'));
    await t.pumpAndSettle();
    // Pre-filled with the existing amount.
    final field = t.widget<TextField>(
      find.byKey(const ValueKey('loanCapitalAmount')),
    );
    expect(field.controller!.text, '1000.00');
    await t.enterText(find.byKey(const ValueKey('loanCapitalAmount')), '2000');
    await t.pump();
    await t.tap(find.byKey(const ValueKey('loanCapitalSave')));
    await t.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.id, 42, reason: 'editing keeps the same payment id');
    expect(result!.abonoCapitalBps, 20000000);
    expect(result!.cuotaBps, 0);
  });

  testWidgets('management sheet lists and deletes an abono', (t) async {
    final loan = _loan();
    final store = <LoanPayment>[
      LoanPayment(
        loanId: 1,
        fecha: DateTime(2025, 1, 10),
        zAbonoCapitalBps: 10000000,
      )..id = 7,
    ];
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          loanPaymentRepoProvider.overrideWith(
            (ref) async => _FakePaymentRepo(store),
          ),
          settingsRepoProvider.overrideWith((ref) async => _FakeSettingsRepo()),
        ],
        child: wrapL10n(
          Scaffold(body: LoanCapitalPaymentsSheet(loan: loan)),
          theme: NoovaTheme.lightTheme,
        ),
      ),
    );
    await t.pumpAndSettle();

    // The existing abono is listed with edit/delete actions.
    expect(find.byKey(const ValueKey('capitalDelete_7')), findsOneWidget);
    expect(find.byKey(const ValueKey('capitalEdit_7')), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('capitalDelete_7')));
    await t.pumpAndSettle();
    // Confirm dialog.
    await t.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await t.pumpAndSettle();

    expect(
      store.where((p) => p.id == 7).isEmpty,
      isTrue,
      reason: 'the abono is deleted from the repository',
    );
    expect(find.byKey(const ValueKey('capitalDelete_7')), findsNothing);
  });
}
