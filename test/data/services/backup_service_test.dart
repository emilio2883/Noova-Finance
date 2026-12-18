import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/budget.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/holding_contribution.dart';
import 'package:noova_finance/data/models/import_record.dart';
import 'package:noova_finance/data/models/investment_lot.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/strategy.dart';
import 'package:noova_finance/data/models/price_snapshot.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/savings_contribution.dart';
import 'package:noova_finance/data/models/savings_goal.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/models/retirement_holding.dart';

import 'package:noova_finance/data/models/retirement_scenario.dart';

import 'package:noova_finance/data/models/retirement_product.dart';

import 'package:noova_finance/data/models/retirement_profile.dart';

import 'package:noova_finance/data/services/backup_service.dart';

/// Normaliza el snapshot exportado para comparar round-trips idénticos:
/// elimina `exportedAt` (cambia en cada export) y ordena cada colección por
/// `id` para que el orden de iteración de Isar no afecte la igualdad.
Map<String, dynamic> _normalized(Map<String, dynamic> data) {
  final out = Map<String, dynamic>.from(data)..remove('exportedAt');
  for (final key in const [
    'transactions',
    'categories',
    'budgets',
    'recurringRules',
    'savingsGoals',
    'savingsContributions',
    'holdings',
    'holdingContributions',
    'priceSnapshots',
    'investmentLots',
    'importRecords',
    'loans',
    'conditionSegments',
    'loanPayments',
    'strategies',
    'retirementProfiles',
    'retirementProducts',
    'retirementScenarios',
    'retirementHoldings',
  ]) {
    final value = out[key];
    if (value is List) {
      final rows = value
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList()
        ..sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
      out[key] = rows;
    }
  }
  return out;
}

/// Siembra 1 holding con campos de valuación completos, 2 lotes, 2 aportes,
/// 1 snapshot de precio y 1 import record. Valores `*Bps` no triviales.
Future<int> _seedInvestments(Isar isar) async {
  final holdingId = await isar.writeTxn(
    () => isar.holdings.put(
      Holding(
        ticker: 'AAPL',
        name: 'Apple Inc.',
        assetClass: 'Acciones',
        quantityBps: 15000,
        avgCostBps: 123456,
        currency: 'USD',
        broker: 'IBKR',
        valuationMode: 'nav',
        navBps: 250000,
        navUpdatedAt: DateTime(2026, 1, 3),
        manualValueBps: 987654,
        manualUpdatedAt: DateTime(2026, 1, 4),
        investedBps: 1500000,
      )..createdAt = DateTime(2026, 1, 2),
    ),
  );
  await isar.writeTxn(() async {
    await isar.investmentLots.putAll([
      InvestmentLot(
        holdingId: holdingId,
        ticker: 'AAPL',
        quantityBps: 10000,
        pricePerShareBps: 15050,
        commissionBps: 99,
        currency: 'USD',
        origin: 'manual',
        remainingQtyBps: 10000,
      )
        ..purchaseDate = DateTime(2026, 1, 2)
        ..createdAt = DateTime(2026, 1, 2),
      InvestmentLot(
        holdingId: holdingId,
        ticker: 'AAPL',
        quantityBps: 5000,
        pricePerShareBps: 16000,
        commissionBps: 0,
        currency: 'USD',
        origin: 'migrated',
        remainingQtyBps: 5000,
      )
        ..purchaseDate = DateTime(2026, 1, 3)
        ..createdAt = DateTime(2026, 1, 3),
    ]);
    await isar.holdingContributions.putAll([
      HoldingContribution(
        holdingId: holdingId,
        amountBps: 150500,
        unitsBps: 10000,
        navBps: 15050,
      )..date = DateTime(2026, 1, 2),
      HoldingContribution(
        holdingId: holdingId,
        amountBps: 80000,
        unitsBps: 5000,
        navBps: 16000,
      )..date = DateTime(2026, 1, 3),
    ]);
    await isar.priceSnapshots.put(
      PriceSnapshot(
        ticker: 'AAPL',
        priceBps: 185000,
        changePctBps: 125,
        currency: 'USD',
      )..asOf = DateTime(2026, 1, 5),
    );
    await isar.importRecords.put(
      ImportRecord(
        fileName: 'estado.xlsx',
        imported: 42,
        skipped: 3,
        importedAt: DateTime(2026, 1, 1),
      ),
    );
  });
  return holdingId;
}

/// Siembra un préstamo completo: 1 `Loan`, 1 `ConditionSegment`,
/// 2 `LoanPayment` y 1 `Strategy` con valores `*Bps` no triviales.
Future<int> _seedLoans(Isar isar) async {
  final loanId = await isar.writeTxn(() => isar.loans.put(
        Loan(
          nombre: 'Préstamo GG',
          banco: 'Banco General',
          principalBps: 3451500000, // $345,150.00
          diaPago: 15,
          baseAnual: 360,
          convencion: Convencion.conv30360,
          modo: ModoPrestamo.real,
          saldoInicialBps: 3449000000,
          ajusteInicialBps: 1700,
          feciBps: 25,
          moneda: 'USD',
          estado: EstadoPrestamo.activo,
          notas: 'Consumo',
        )
          ..fechaEmision = DateTime(2022, 11, 30)
          ..createdAt = DateTime(2022, 11, 20),
      ));
  await isar.writeTxn(() async {
    await isar.conditionSegments.put(
      ConditionSegment(
        loanId: loanId,
        fechaInicio: DateTime(2022, 11, 30),
        fechaFin: DateTime(2023, 6, 30),
        tasaBps: 550,
        cuotaBps: 1700000,
        seguroBps: 24,
        comisionBps: 8,
      ),
    );
    await isar.conditionSegments.put(
      ConditionSegment(
        loanId: loanId,
        fechaInicio: DateTime(2023, 10, 1),
        tasaBps: 625,
        cuotaBps: 1721140,
        seguroBps: 26,
        comisionBps: 10,
      ),
    );
    await isar.loanPayments.putAll([
      LoanPayment(
        loanId: loanId,
        fecha: DateTime(2023, 1, 3),
        cuotaBps: 1721140,
        interesRealBps: 1307300,
        feciBps: 0,
        seguroBps: 24,
        comisionBps: 8,
        origen: OrigenPago.importado,
        importHash: 'hash-1',
      ),
      LoanPayment(
        loanId: loanId,
        fecha: DateTime(2023, 2, 3),
        cuotaBps: 1721140,
        interesRealBps: 0,
        origen: OrigenPago.recurrente,
        recurringRuleId: 99,
      ),
    ]);
    await isar.strategys.put(
      Strategy(
        loanId: loanId,
        nombre: 'Abono 300',
        tipo: TipoEstrategia.abonoMensual,
        paramsJson: '{"montoBps":3000000}',
        impactoResumen: 'Abonar \$300/mes ahorra intereses.',
      )..createdAt = DateTime(2023, 1, 10),
    );
  });
  return loanId;
}

void main() {
  late Isar isar;
  late BackupService backup;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [
        TransactionSchema,
        CategorySchema,
        BudgetSchema,
        RecurringRuleSchema,
        SavingsGoalSchema,
        SavingsContributionSchema,
        AppSettingsSchema,
        HoldingSchema,
        HoldingContributionSchema,
        PriceSnapshotSchema,
        InvestmentLotSchema,
        ImportRecordSchema,
        LoanSchema,
        ConditionSegmentSchema,
        LoanPaymentSchema,
        StrategySchema,
        RetirementProfileSchema,
        RetirementProductSchema,
        RetirementScenarioSchema,
        RetirementHoldingSchema,
      ],
      directory: Directory.systemTemp.path,
      name: 'backup_test_${DateTime.now().millisecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() async {
      await isar.transactions.clear();
      await isar.categorys.clear();
      await isar.budgets.clear();
      await isar.recurringRules.clear();
      await isar.savingsGoals.clear();
      await isar.savingsContributions.clear();
      await isar.holdings.clear();
      await isar.holdingContributions.clear();
      await isar.priceSnapshots.clear();
      await isar.investmentLots.clear();
      await isar.importRecords.clear();
      await isar.loans.clear();
      await isar.conditionSegments.clear();
      await isar.loanPayments.clear();
      await isar.strategys.clear();
      await isar.retirementProfiles.clear();
      await isar.retirementProducts.clear();
      await isar.retirementScenarios.clear();
      await isar.retirementHoldings.clear();
      await isar.appSettings.clear();
    });
    backup = BackupService(isar);
  });

  // ── T-01 ────────────────────────────────────────────────────────────────
  test('T-01 export incluye inversiones y schemaVersion=2', () async {
    await _seedInvestments(isar);

    final data = jsonDecode(await backup.exportJson()) as Map<String, dynamic>;

    expect(data['schemaVersion'], 2);
    expect(data['holdings'], isA<List>());
    expect((data['holdings'] as List).length, 1);
    expect((data['holdingContributions'] as List).length, 2);
    expect((data['priceSnapshots'] as List).length, 1);
    expect((data['investmentLots'] as List).length, 2);
    expect((data['importRecords'] as List).length, 1);

    final holding = (data['holdings'] as List).first as Map<String, dynamic>;
    expect(holding['ticker'], 'AAPL');
    expect(holding['broker'], 'IBKR');
    expect(holding['valuationMode'], 'nav');
    expect(holding['navBps'], 250000);
    expect(holding['navUpdatedAt'], isA<String>());
    expect(holding['manualValueBps'], 987654);
    expect(holding['investedBps'], 1500000);

    final migrated = (data['investmentLots'] as List).firstWhere(
      (e) => (e as Map)['origin'] == 'migrated',
    ) as Map<String, dynamic>;
    expect(migrated['remainingQtyBps'], 5000);
    expect(migrated['origin'], 'migrated');
  });

  // ── T-02 ────────────────────────────────────────────────────────────────
  test('T-02 round-trip reconstruye inversiones idénticas', () async {
    final holdingId = await _seedInvestments(isar);
    final json1 = await backup.exportJson();
    final before = _normalized(jsonDecode(json1) as Map<String, dynamic>);

    // Mutar: borrar todas las colecciones de inversiones.
    await isar.writeTxn(() async {
      await isar.holdings.clear();
      await isar.investmentLots.clear();
      await isar.holdingContributions.clear();
      await isar.priceSnapshots.clear();
    });
    expect(await isar.holdings.count(), 0);

    await backup.restoreJson(json1);

    // Reconstrucción tipada (no solo eco del JSON).
    final holding = (await isar.holdings.where().findAll()).single;
    expect(holding.id, holdingId);
    expect(holding.ticker, 'AAPL');
    expect(holding.name, 'Apple Inc.');
    expect(holding.assetClass, 'Acciones');
    expect(holding.quantityBps, 15000);
    expect(holding.avgCostBps, 123456);
    expect(holding.broker, 'IBKR');
    expect(holding.valuationMode, 'nav');
    expect(holding.navBps, 250000);
    expect(holding.navUpdatedAt, isNotNull);
    expect(holding.manualValueBps, 987654);
    expect(holding.manualUpdatedAt, isNotNull);
    expect(holding.investedBps, 1500000);

    expect(await isar.investmentLots.count(), 2);
    expect(await isar.holdingContributions.count(), 2);
    expect(await isar.priceSnapshots.count(), 1);
    expect(await isar.importRecords.count(), 1);

    final lots = await isar.investmentLots.where().findAll();
    final migratedLot = lots.firstWhere((l) => l.origin == 'migrated');
    expect(migratedLot.remainingQtyBps, 5000);
    expect(migratedLot.pricePerShareBps, 16000);

    // El estado re-exportado debe ser idéntico al original (menos exportedAt).
    final after = _normalized(
        jsonDecode(await backup.exportJson()) as Map<String, dynamic>);
    expect(after, before);
  });

  // ── T-03 ────────────────────────────────────────────────────────────────
  test('T-03 montos exactos (amountBps / *Bps intactos)', () async {
    final hid = await isar.writeTxn(
      () => isar.holdings.put(
        Holding(
          ticker: 'BIG',
          quantityBps: 123456789,
          avgCostBps: 99999999,
          investedBps: 987654321,
        ),
      ),
    );
    await isar.writeTxn(() async {
      await isar.investmentLots.put(
        InvestmentLot(
          holdingId: hid,
          ticker: 'BIG',
          quantityBps: 123456789,
          pricePerShareBps: 987654321,
          commissionBps: 100000001,
          remainingQtyBps: 123456781,
        ),
      );
      await isar.holdingContributions.put(
        HoldingContribution(
          holdingId: hid,
          amountBps: 15050,
          unitsBps: 999999,
          navBps: 123456789,
        ),
      );
      await isar.priceSnapshots.put(
        PriceSnapshot(ticker: 'BIG', priceBps: 987654321, changePctBps: 125),
      );
    });

    final json = await backup.exportJson();
    await isar.writeTxn(() async {
      await isar.holdings.clear();
      await isar.investmentLots.clear();
      await isar.holdingContributions.clear();
      await isar.priceSnapshots.clear();
    });
    await backup.restoreJson(json);

    final holding = (await isar.holdings.where().findAll()).single;
    expect(holding.quantityBps, 123456789);
    expect(holding.avgCostBps, 99999999);
    expect(holding.investedBps, 987654321);

    final lot = (await isar.investmentLots.where().findAll()).single;
    expect(lot.quantityBps, 123456789);
    expect(lot.pricePerShareBps, 987654321);
    expect(lot.commissionBps, 100000001);
    expect(lot.remainingQtyBps, 123456781);

    final contrib = (await isar.holdingContributions.where().findAll()).single;
    expect(contrib.amountBps, 15050);
    expect(contrib.unitsBps, 999999);
    expect(contrib.navBps, 123456789);

    final snap = (await isar.priceSnapshots.where().findAll()).single;
    expect(snap.priceBps, 987654321);
    expect(snap.changePctBps, 125);
  });

  // ── T-04 ────────────────────────────────────────────────────────────────
  test('T-04 v1 backward-compat: sin inversiones no falla', () async {
    final v1 = jsonEncode({
      'schemaVersion': 1,
      'exportedAt': '2026-01-01T00:00:00.000',
      'transactions': <dynamic>[],
      'categories': <dynamic>[],
      'budgets': <dynamic>[],
      'recurringRules': <dynamic>[],
      'savingsGoals': <dynamic>[],
      'savingsContributions': <dynamic>[],
      'settings': {'id': 0, 'userName': 'Viejo'},
    });

    // Base con inversiones que debe quedar vacía tras restaurar un v1.
    await _seedInvestments(isar);

    await backup.restoreJson(v1);

    expect(await isar.holdings.count(), 0);
    expect(await isar.investmentLots.count(), 0);
    expect(await isar.holdingContributions.count(), 0);
    expect(await isar.priceSnapshots.count(), 0);
    expect(await isar.importRecords.count(), 0);

    final settings = await isar.appSettings.get(0);
    expect(settings?.localeMode, 'es'); // default
    expect(settings?.userName, 'Viejo'); // resto preservado
  });

  // ── T-05 ────────────────────────────────────────────────────────────────
  test('T-05 localeMode persiste (es/en/system)', () async {
    for (final mode in const ['es', 'en', 'system']) {
      await isar.writeTxn(() async {
        await isar.appSettings.put(AppSettings(localeMode: mode)..id = 0);
      });
      final json = await backup.exportJson();

      // Mutar: forzar otro locale antes de restaurar.
      await isar.writeTxn(() async {
        await isar.appSettings.put(AppSettings(localeMode: 'es')..id = 0);
      });

      await backup.restoreJson(json);

      final settings = await isar.appSettings.get(0);
      expect(settings?.localeMode, mode, reason: 'localeMode=$mode');
    }
  });

  // ── T-06 ────────────────────────────────────────────────────────────────
  test('T-06 settings completos sobreviven round-trip', () async {
    final original = AppSettings(
      pinHash: 'hash123',
      biometricEnabled: true,
      reminderEnabled: true,
      reminderHour: 7,
      reminderMinute: 45,
      defaultCurrency: 'EUR',
      themeMode: 'dark',
      localeMode: 'en',
      themeChoiceMade: true,
      userName: 'Ana',
      isImported: true,
      onboardingDone: true,
      investmentsEnabled: true,
      navReminderEnabled: false,
      voiceEntryEnabled: true,
      lastExportDate: DateTime(2026, 3, 1, 8, 30),
      lastBackupDate: DateTime(2026, 3, 2, 9, 15),
      avatarPath: '/path/avatar.png',
      fabFracX: 0.42,
      fabFracY: 0.13,
      dbSchemaVersion: 1,
    )..id = 0;
    await isar.writeTxn(() async {
      await isar.appSettings.put(original);
    });

    final json = await backup.exportJson();
    await isar.writeTxn(() async {
      await isar.appSettings.clear();
    });
    await backup.restoreJson(json);

    final s = (await isar.appSettings.get(0))!;
    // spec 011 / FR-014: the PIN is local to the device and never restored.
    expect(s.pinHash, isNull);
    expect(s.biometricEnabled, isTrue);
    expect(s.reminderEnabled, isTrue);
    expect(s.reminderHour, 7);
    expect(s.reminderMinute, 45);
    expect(s.defaultCurrency, 'EUR');
    expect(s.themeMode, 'dark');
    expect(s.localeMode, 'en');
    expect(s.themeChoiceMade, isTrue);
    expect(s.userName, 'Ana');
    expect(s.isImported, isTrue);
    expect(s.onboardingDone, isTrue);
    expect(s.investmentsEnabled, isTrue);
    expect(s.navReminderEnabled, isFalse);
    expect(s.voiceEntryEnabled, isTrue);
    expect(s.lastExportDate, isNotNull);
    expect(
      s.lastExportDate!.isAtSameMomentAs(DateTime(2026, 3, 1, 8, 30)),
      isTrue,
    );
    expect(s.lastBackupDate, isNotNull);
    expect(
      s.lastBackupDate!.isAtSameMomentAs(DateTime(2026, 3, 2, 9, 15)),
      isTrue,
    );
    expect(s.avatarPath, '/path/avatar.png');
    expect(s.fabFracX, closeTo(0.42, 1e-9));
    expect(s.fabFracY, closeTo(0.13, 1e-9));
    expect(s.dbSchemaVersion, 1);
  });

  // ── T-07 ────────────────────────────────────────────────────────────────
  test('T-07 FK holdingId consistente tras restore', () async {
    await _seedInvestments(isar);
    final json = await backup.exportJson();
    await isar.writeTxn(() async {
      await isar.holdings.clear();
      await isar.investmentLots.clear();
      await isar.holdingContributions.clear();
      await isar.priceSnapshots.clear();
    });
    await backup.restoreJson(json);

    final holdingIds =
        (await isar.holdings.where().findAll()).map((h) => h.id).toSet();
    final lotFks = (await isar.investmentLots.where().findAll())
        .map((l) => l.holdingId)
        .toSet();
    final contribFks = (await isar.holdingContributions.where().findAll())
        .map((c) => c.holdingId)
        .toSet();

    expect(lotFks, isNotEmpty);
    expect(contribFks, isNotEmpty);
    expect(holdingIds.containsAll(lotFks), isTrue);
    expect(holdingIds.containsAll(contribFks), isTrue);
  });

  // ── T-08 ────────────────────────────────────────────────────────────────
  test('T-08 collections enumera las 16 (incluye préstamos)', () {
    const canonical = {
      'transactions',
      'categories',
      'budgets',
      'recurringRules',
      'savingsGoals',
      'savingsContributions',
      'holdings',
      'holdingContributions',
      'priceSnapshots',
      'investmentLots',
      'importRecords',
      'loans',
      'conditionSegments',
      'loanPayments',
      'strategies',
      'retirementProfiles',
      'retirementProducts',
      'retirementScenarios',
      'retirementHoldings',
      'settings',
    };
    expect(BackupService.collections.length, 20);
    expect(BackupService.collections.toSet(), canonical);
    expect(BackupService.schemaVersion, 2);
  });

  // ── T-09 ────────────────────────────────────────────────────────────────
  test('T-09 rechaza versión futura y acepta 1 y 2', () async {
    await expectLater(
      backup.restoreJson(jsonEncode({'schemaVersion': 3})),
      throwsA(isA<FormatException>()),
    );
    // Acepta v1 y v2 sin lanzar.
    await backup.restoreJson(jsonEncode({'schemaVersion': 1}));
    await backup.restoreJson(jsonEncode({'schemaVersion': 2}));
  });

  // ── T-10 ────────────────────────────────────────────────────────────────
  test('T-10 restore idempotente y full-replace', () async {
    await _seedInvestments(isar);
    final json = await backup.exportJson();

    await backup.restoreJson(json);
    final holdings = await isar.holdings.count();
    final lots = await isar.investmentLots.count();
    final contribs = await isar.holdingContributions.count();
    final snaps = await isar.priceSnapshots.count();

    // Restaurar dos veces deja el mismo estado.
    await backup.restoreJson(json);
    expect(await isar.holdings.count(), holdings);
    expect(await isar.investmentLots.count(), lots);
    expect(await isar.holdingContributions.count(), contribs);
    expect(await isar.priceSnapshots.count(), snaps);

    // Full-replace: data extra se descarta, conteos vuelven a los del backup.
    await isar.writeTxn(() async {
      await isar.holdings.put(Holding(ticker: 'ZZZ'));
    });
    expect(await isar.holdings.count(), holdings + 1);
    await backup.restoreJson(json);
    expect(await isar.holdings.count(), holdings);
  });

  // ── T-16 (Préstamos): export incluye las colecciones de préstamos ────────
  test('T-16 export incluye Loan/ConditionSegment/LoanPayment/Strategy',
      () async {
    await _seedLoans(isar);

    final data = jsonDecode(await backup.exportJson()) as Map<String, dynamic>;

    expect(data['schemaVersion'], 2); // backup format version unchanged
    expect((data['loans'] as List).length, 1);
    expect((data['conditionSegments'] as List).length, 2);
    expect((data['loanPayments'] as List).length, 2);
    expect((data['strategies'] as List).length, 1);

    final loan = (data['loans'] as List).first as Map<String, dynamic>;
    expect(loan['nombre'], 'Préstamo GG');
    expect(loan['banco'], 'Banco General');
    expect(loan['principalBps'], 3451500000);
    expect(loan['saldoInicialBps'], 3449000000);
    expect(loan['convencion'], 'conv30360');
    expect(loan['modo'], 'real');
    expect(loan['estado'], 'activo');
    expect(loan['fechaEmision'], isA<String>());

    final pay = (data['loanPayments'] as List)
        .firstWhere((e) => (e as Map)['recurringRuleId'] == 99) as Map;
    expect(pay['origen'], 'recurrente');
    expect(pay['interesRealBps'], 0);
  });

  // ── T-17 (Préstamos): round-trip reconstruye préstamos idénticos ─────────
  test('T-17 round-trip reconstruye préstamos idénticos', () async {
    final loanId = await _seedLoans(isar);
    final json1 = await backup.exportJson();
    final before = _normalized(jsonDecode(json1) as Map<String, dynamic>);

    await isar.writeTxn(() async {
      await isar.loans.clear();
      await isar.conditionSegments.clear();
      await isar.loanPayments.clear();
      await isar.strategys.clear();
    });
    expect(await isar.loans.count(), 0);

    await backup.restoreJson(json1);

    // Reconstrucción tipada (no solo eco del JSON).
    final loan = (await isar.loans.where().findAll()).single;
    expect(loan.id, loanId);
    expect(loan.nombre, 'Préstamo GG');
    expect(loan.banco, 'Banco General');
    expect(loan.principalBps, 3451500000);
    expect(loan.saldoInicialBps, 3449000000);
    expect(loan.ajusteInicialBps, 1700);
    expect(loan.feciBps, 25);
    expect(loan.diaPago, 15);
    expect(loan.baseAnual, 360);
    expect(loan.convencion, Convencion.conv30360);
    expect(loan.modo, ModoPrestamo.real);
    expect(loan.estado, EstadoPrestamo.activo);
    expect(loan.notas, 'Consumo');
    expect(loan.fechaEmision, DateTime(2022, 11, 30));

    final segs = await isar.conditionSegments
        .filter()
        .loanIdEqualTo(loanId)
        .sortByFechaInicio()
        .findAll();
    expect(segs.length, 2);
    expect(segs.first.tasaBps, 550);
    expect(segs.first.cuotaBps, 1700000);
    expect(segs.first.seguroBps, 24);
    expect(segs.first.comisionBps, 8);
    expect(segs.last.fechaInicio, DateTime(2023, 10, 1));
    expect(segs.last.tasaBps, 625);

    final pays = await isar.loanPayments
        .filter()
        .loanIdEqualTo(loanId)
        .sortByFecha()
        .findAll();
    expect(pays.length, 2);
    expect(pays.first.interesRealBps, 1307300);
    expect(pays.first.origen, OrigenPago.importado);
    expect(pays.first.importHash, 'hash-1');
    expect(pays.last.origen, OrigenPago.recurrente);
    expect(pays.last.recurringRuleId, 99);

    final strat = (await isar.strategys.where().findAll()).single;
    expect(strat.nombre, 'Abono 300');
    expect(strat.tipo, TipoEstrategia.abonoMensual);
    expect(strat.paramsJson, '{"montoBps":3000000}');

    // El estado re-exportado debe ser idéntico al original (menos exportedAt).
    final after = _normalized(
        jsonDecode(await backup.exportJson()) as Map<String, dynamic>);
    expect(after, before);
  });

  // ── T-18 (Préstamos): montos exactos intactos (int bps, sin float) ───────
  test('T-18 montos de préstamos exactos tras round-trip', () async {
    await _seedLoans(isar);
    final json = await backup.exportJson();
    await isar.writeTxn(() async {
      await isar.loans.clear();
      await isar.conditionSegments.clear();
      await isar.loanPayments.clear();
      await isar.strategys.clear();
    });
    await backup.restoreJson(json);

    final loan = (await isar.loans.where().findAll()).single;
    expect(loan.principalBps, 3451500000);
    expect(loan.saldoInicialBps, 3449000000);
    expect(loan.ajusteInicialBps, 1700);

    final pays = await isar.loanPayments.where().findAll();
    expect(pays.map((p) => p.cuotaBps).toSet(), {1721140});
  });

  // ── T-19 (Préstamos): snapshot sin claves de préstamos ⇒ colecciones vacías
  test('T-19 un snapshot previo (sin préstamos) restaura colecciones vacías',
      () async {
    await _seedLoans(isar);
    expect(await isar.loans.count(), 1);

    final legacy = jsonEncode({
      'schemaVersion': 2,
      'exportedAt': '2026-01-01T00:00:00.000',
      'transactions': <dynamic>[],
      'categories': <dynamic>[],
    });
    await backup.restoreJson(legacy);

    expect(await isar.loans.count(), 0);
    expect(await isar.conditionSegments.count(), 0);
    expect(await isar.loanPayments.count(), 0);
    expect(await isar.strategys.count(), 0);
  });

  // ── T-11 (existente, regresión) ─────────────────────────────────────────
  test('backup -> restore reconstructs identical data', () async {
    final catId = await isar.writeTxn(() => isar.categorys.put(
        Category(name: 'Gas', type: TransactionType.expense)..isGroup = false));
    final goalId = await isar.writeTxn(() => isar.savingsGoals
        .put(SavingsGoal(name: 'Viaje', targetBps: 1000000, savedBps: 250000)));
    await isar.writeTxn(() async {
      await isar.transactions.put(Transaction(
        date: DateTime(2026, 1, 5),
        amountBps: 15050,
        type: TransactionType.expense,
        categoryId: catId,
        description: 'Gas enero',
      ));
      await isar.budgets
          .put(Budget(categoryId: catId, amountPerQuincenaBps: 50000));
      await isar.recurringRules.put(RecurringRule(
        categoryId: catId,
        amountBps: 9999,
        frequency: RecurringFrequency.monthly,
        activationDay: 5,
        startDate: DateTime(2026, 1, 1),
        label: 'Netflix',
        isSubscription: true,
      ));
      await isar.savingsContributions.put(SavingsContribution(
          goalId: goalId, amountBps: 250000, date: DateTime(2026, 1, 10)));
      await isar.appSettings.put(AppSettings(userName: 'Erick')..id = 0);
    });

    final json = await backup.exportJson();
    final origTx = await isar.transactions.count();

    // Mutate: add extra transaction + change settings.
    await isar.writeTxn(() async {
      await isar.transactions.put(Transaction(
        date: DateTime(2026, 2, 1),
        amountBps: 1,
        type: TransactionType.expense,
        categoryId: catId,
      ));
    });
    expect(await isar.transactions.count(), origTx + 1);

    await backup.restoreJson(json);

    expect(await isar.transactions.count(), origTx);
    expect(await isar.categorys.count(), 1);
    expect(await isar.budgets.count(), 1);
    expect(await isar.recurringRules.count(), 1);
    expect(await isar.savingsGoals.count(), 1);
    expect(await isar.savingsContributions.count(), 1);
    final s = await isar.appSettings.get(0);
    expect(s?.userName, 'Erick');
    final rule = (await isar.recurringRules.where().findAll()).first;
    expect(rule.label, 'Netflix');
    expect(rule.isSubscription, isTrue);
  });

  // ── T-12 (existente, regresión) ─────────────────────────────────────────
  test('restore rejects invalid snapshot', () async {
    expect(
        () => backup.restoreJson('{"foo":1}'), throwsA(isA<FormatException>()));
  });

  // ── T-13 (spec 011): export omits all PIN material ──────────────────────
  test('T-13 export settings map has no pinHash key (no PIN material)',
      () async {
    await isar.writeTxn(() => isar.appSettings.put(
        AppSettings(pinHash: 'pbkdf2-sha256\$v1\$210000\$AAAA\$BBBB\$k1\$4')
          ..id = 0));

    final data = jsonDecode(await backup.exportJson()) as Map<String, dynamic>;
    final settings = data['settings'] as Map<String, dynamic>;
    expect(settings.containsKey('pinHash'), isFalse);
  });

  // ── T-14 (spec 011): restore ignores a legacy CLEAR pinHash ─────────────
  test('T-14 restore ignores a legacy clear pinHash (PIN stays null)',
      () async {
    final snap = jsonEncode({
      'schemaVersion': 2,
      'settings': {'id': 0, 'pinHash': '1234', 'userName': 'Ana'},
    });

    await backup.restoreJson(snap);

    final s = (await isar.appSettings.get(0))!;
    expect(s.pinHash, isNull); // never re-imported in clear
    expect(s.userName, 'Ana'); // other settings preserved
  });

  // ── T-15 (spec 011): restore ignores a v2 credential pinHash ────────────
  test('T-15 restore ignores a v2 credential pinHash (PIN stays null)',
      () async {
    final snap = jsonEncode({
      'schemaVersion': 2,
      'settings': {
        'id': 0,
        'pinHash': 'pbkdf2-sha256\$v1\$210000\$AAAA\$BBBB\$k1\$4',
      },
    });

    await backup.restoreJson(snap);

    final s = (await isar.appSettings.get(0))!;
    expect(s.pinHash, isNull);
  });
}
