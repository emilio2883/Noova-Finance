import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/migrations/lots_migration.dart';
import 'package:noova_finance/data/migrations/migration_runner.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/investment_lot.dart';
import 'package:noova_finance/data/models/retirement_product.dart';

/// SC-004 — versioned, idempotent and reversible lots migration.
void main() {
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [AppSettingsSchema, HoldingSchema, InvestmentLotSchema, RetirementProductSchema],
      directory: Directory.systemTemp.path,
      name: 'test_lots_migration_${DateTime.now().millisecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() async {
      await isar.appSettings.clear();
      await isar.holdings.clear();
      await isar.investmentLots.clear();
    });
  });

  tearDownAll(() async => isar.close());

  Future<Holding> seed(
    String ticker, {
    String mode = 'market',
    int qty = 100000,
    int avg = 1500000,
  }) async {
    final h = Holding(
      ticker: ticker,
      valuationMode: mode,
      quantityBps: qty,
      avgCostBps: avg,
      currency: 'USD',
    )..createdAt = DateTime(2025, 1, 10);
    h.id = await isar.writeTxn(() => isar.holdings.put(h));
    return h;
  }

  Future<List<InvestmentLot>> allLots() =>
      isar.investmentLots.where().findAll();

  test('upgrade creates a migrated lot equivalent to a market holding',
      () async {
    final h = await seed('AAPL');
    await LotsMigration.upgrade(isar);

    final lots = await allLots();
    expect(lots.length, 1);
    final lot = lots.single;
    expect(lot.origin, 'migrated');
    expect(lot.holdingId, h.id);
    expect(lot.ticker, 'AAPL');
    expect(lot.quantityBps, 100000);
    expect(lot.pricePerShareBps, 1500000);
    expect(lot.commissionBps, 0);
    expect(lot.purchaseDate, DateTime(2025, 1, 10));

    final updated = (await isar.holdings.get(h.id))!;
    expect(updated.quantityBps, 100000);
    expect(updated.avgCostBps, 1500000);
    expect(updated.investedBps, 15000000); // exact cost preserved
  });

  test('upgrade is idempotent (no duplicate lots on re-run)', () async {
    await seed('AAPL');
    await LotsMigration.upgrade(isar);
    await LotsMigration.upgrade(isar);
    expect((await allLots()).length, 1);
  });

  test('does NOT create a lot for a market holding with 0 qty and 0 cost',
      () async {
    await seed('ZERO', qty: 0, avg: 0);
    await LotsMigration.upgrade(isar);
    expect((await allLots()), isEmpty);
  });

  test('does NOT create lots for nav / manual holdings', () async {
    await seed('FUND', mode: 'nav');
    await seed('CD', mode: 'manual');
    await LotsMigration.upgrade(isar);
    expect((await allLots()), isEmpty);
  });

  test(
      'downgrade removes migrated lots; holdings remain readable; '
      're-upgrade is idempotent', () async {
    final h = await seed('AAPL');
    await LotsMigration.upgrade(isar);
    expect((await allLots()).length, 1);

    await LotsMigration.downgrade(isar);
    expect((await allLots()), isEmpty);
    final readable = (await isar.holdings.get(h.id))!;
    expect(readable.quantityBps, 100000);
    expect(readable.avgCostBps, 1500000);

    await LotsMigration.upgrade(isar);
    expect((await allLots()).length, 1); // recreated once, not duplicated
  });

  test('MigrationRunner sets dbSchemaVersion=3 and runs upgrade once',
      () async {
    await seed('AAPL');
    await isar.writeTxn(() => isar.appSettings.put(AppSettings()..id = 0));

    await MigrationRunner.run(isar);
    var s = await isar.appSettings.get(0);
    expect(s!.dbSchemaVersion, MigrationRunner.currentVersion);
    expect((await allLots()).length, 1);

    // Second run: still version 3, still a single lot.
    await MigrationRunner.run(isar);
    s = await isar.appSettings.get(0);
    expect(s!.dbSchemaVersion, MigrationRunner.currentVersion);
    expect((await allLots()).length, 1);
  });

  test('MigrationRunner from an empty DB just stamps the version', () async {
    await isar.writeTxn(() => isar.appSettings.put(AppSettings()..id = 0));
    await MigrationRunner.run(isar);
    final s = await isar.appSettings.get(0);
    expect(s!.dbSchemaVersion, MigrationRunner.currentVersion);
    expect((await allLots()), isEmpty);
  });
}
