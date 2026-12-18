import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/migrations/loans_migration.dart';
import 'package:noova_finance/data/migrations/migration_runner.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/condition_segment.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/investment_lot.dart';
import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_payment.dart';
import 'package:noova_finance/data/models/recurring_rule.dart';
import 'package:noova_finance/data/models/retirement_product.dart';
import 'package:noova_finance/data/models/strategy.dart';

/// V2 → V3 loans migration: idempotent, additive, no data loss on startup.
void main() {
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [
        AppSettingsSchema,
        HoldingSchema,
        InvestmentLotSchema,
        LoanSchema,
        ConditionSegmentSchema,
        LoanPaymentSchema,
        StrategySchema,
        RecurringRuleSchema,
        RetirementProductSchema,
      ],
      directory: Directory.systemTemp.path,
      name: 'test_loans_migration_${DateTime.now().microsecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() => isar.clear());
  });

  tearDownAll(() async => isar.close());

  test('loans migration constants and current schema version', () {
    expect(LoansMigration.targetVersion, 3);
    expect(MigrationRunner.currentVersion, greaterThanOrEqualTo(3));
  });

  test('LoansMigration.upgrade stamps 3 and is idempotent', () async {
    await isar.writeTxn(() => isar.appSettings.put(AppSettings()..id = 0));
    expect((await isar.appSettings.get(0))!.dbSchemaVersion, 0);

    await LoansMigration.upgrade(isar);
    expect((await isar.appSettings.get(0))!.dbSchemaVersion, 3);

    // Second run must be a no-op and not throw.
    await LoansMigration.upgrade(isar);
    expect((await isar.appSettings.get(0))!.dbSchemaVersion, 3);
  });

  test('MigrationRunner upgrades a V2 database to V3', () async {
    await isar.writeTxn(
      () => isar.appSettings.put(AppSettings(dbSchemaVersion: 2)..id = 0),
    );
    await MigrationRunner.run(isar);
    expect((await isar.appSettings.get(0))!.dbSchemaVersion,
        MigrationRunner.currentVersion);

    // Idempotent: a second startup keeps the current version.
    await MigrationRunner.run(isar);
    expect((await isar.appSettings.get(0))!.dbSchemaVersion,
        MigrationRunner.currentVersion);
  });

  test('MigrationRunner from an empty DB stamps the current version', () async {
    await isar.writeTxn(() => isar.appSettings.put(AppSettings()..id = 0));
    await MigrationRunner.run(isar);
    expect((await isar.appSettings.get(0))!.dbSchemaVersion,
        MigrationRunner.currentVersion);
  });

  test('startup (V2 → V3) does not lose existing loans data', () async {
    // Seed a full loan aggregate as if created at V2.
    final loanId = await isar.writeTxn(
      () => isar.loans.put(Loan(nombre: 'GG', principalBps: 3451500000)),
    );
    await isar.writeTxn(() => isar.conditionSegments.put(
          ConditionSegment(
              loanId: loanId,
              fechaInicio: DateTime(2022, 11, 30),
              tasaBps: 550),
        ));
    await isar.writeTxn(() => isar.loanPayments.put(
          LoanPayment(
              loanId: loanId,
              fecha: DateTime(2023, 1, 1),
              interesRealBps: 17211400),
        ));
    await isar.writeTxn(() => isar.strategys.put(
          Strategy(loanId: loanId, nombre: 'Abonar 300'),
        ));
    final ruleId = await isar.writeTxn(() => isar.recurringRules.put(
          RecurringRule(
            categoryId: 1,
            amountBps: 19035500,
            frequency: RecurringFrequency.monthly,
            activationDay: 1,
            startDate: DateTime(2023, 1, 1),
            loanId: loanId,
          ),
        ));
    await isar.writeTxn(
      () => isar.appSettings.put(AppSettings(dbSchemaVersion: 2)..id = 0),
    );

    await MigrationRunner.run(isar);

    expect((await isar.appSettings.get(0))!.dbSchemaVersion,
        MigrationRunner.currentVersion);
    expect((await isar.loans.get(loanId))!.nombre, 'GG');
    expect(await isar.conditionSegments.count(), 1);
    expect(await isar.loanPayments.count(), 1);
    expect(await isar.strategys.count(), 1);
    expect((await isar.recurringRules.get(ruleId))!.loanId, loanId);
  });

  test('a failed PIN migration does not jump the schema to V3', () async {
    await isar.writeTxn(
      () => isar.appSettings.put(AppSettings(pinHash: '1234')..id = 0),
    );
    await MigrationRunner.run(
      isar,
      pinHasher: (_) async => throw StateError('secure store down'),
    );
    // Still < 2 so the PIN migration retries next boot; never advanced to 3.
    expect((await isar.appSettings.get(0))!.dbSchemaVersion, lessThan(2));
  });
}
