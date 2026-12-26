import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/migrations/retirement_migration.dart';
import 'package:noova_finance/data/seed/retirement_catalogs.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/retirement_holding.dart';
import 'package:noova_finance/data/models/retirement_product.dart';
import 'package:noova_finance/data/models/retirement_profile.dart';
import 'package:noova_finance/data/models/retirement_scenario.dart';
import 'package:noova_finance/data/repositories/retirement_repos.dart';

void main() {
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    isar = await Isar.open(
      [
        AppSettingsSchema,
        RetirementProfileSchema,
        RetirementProductSchema,
        RetirementScenarioSchema,
        RetirementHoldingSchema,
      ],
      directory: Directory.systemTemp.path,
      name: 'test_retirement_\${DateTime.now().microsecondsSinceEpoch}',
    );
  });

  tearDown(() => isar.close(deleteFromDisk: true));

  test(
    'migration seeds the full catalogue (all country packs) and is idempotent',
    () async {
      final expected = buildAllRetirementSeed().length;
      await RetirementMigration.upgrade(isar);
      expect(await isar.retirementProducts.count(), expected);
      await RetirementMigration.upgrade(isar);
      expect(await isar.retirementProducts.count(), expected);
    },
  );

  test('profile, scenarios and holding persist', () async {
    final profiles = RetirementProfileRepository(isar);
    final p = RetirementProfile(
      nombre: 'Test',
      edadActual: 35,
      edadRetiro: 65,
      ingresoMensualBps: 2500 * 10000,
      ahorroActualBps: 15000 * 10000,
      aporteMensualBps: 400 * 10000,
      ingresoDeseadoBps: 1750 * 10000,
    );
    final id = await profiles.save(p);
    final loaded = await profiles.getActive();
    expect(loaded?.id, id);
    expect(loaded?.edadRetiro, 65);

    final scenarios = RetirementScenarioRepository(isar);
    await scenarios.saveAll(id, [
      RetirementScenario(
        profileId: id,
        nombre: RetirementScenarioName.base,
        readiness: 50,
      ),
    ]);
    expect((await scenarios.byProfile(id)).length, 1);

    final holdings = RetirementHoldingRepository(isar);
    await holdings.insert(
      RetirementHolding(profileId: id, productId: 1, investmentHoldingId: 42),
    );
    final loadedHoldings = await holdings.byProfile(id);
    expect(loadedHoldings.length, 1);
    expect(loadedHoldings.first.investmentHoldingId, 42);
  });
}
