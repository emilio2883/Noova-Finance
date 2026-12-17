import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/migrations/migration_runner.dart';
import 'package:noova_finance/data/models/app_settings.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/investment_lot.dart';
import 'package:noova_finance/data/models/retirement_product.dart';
import 'package:noova_finance/data/services/pin_hasher.dart';

/// Deterministic in-memory pepper store for migration tests.
class _FakePepperStore implements PepperStore {
  final Map<String, String> store = {};

  @override
  Future<String?> read(String kid) async => store[kid];

  @override
  Future<void> write(String kid, String value) async => store[kid] = value;
}

void main() {
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [AppSettingsSchema, HoldingSchema, InvestmentLotSchema, RetirementProductSchema],
      directory: Directory.systemTemp.path,
      name: 'pin_migration_${DateTime.now().microsecondsSinceEpoch}',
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

  test('legacy clear PIN migrates to v2 and still verifies (US2)', () async {
    await isar.writeTxn(
        () => isar.appSettings.put(AppSettings(pinHash: '1234')..id = 0));
    final store = _FakePepperStore();

    await MigrationRunner.run(
      isar,
      pinHasher: (pin) =>
          PinHasher.hash(pin, iterations: 1000, pepperStore: store),
    );

    final s = (await isar.appSettings.get(0))!;
    expect(s.dbSchemaVersion, MigrationRunner.currentVersion);
    expect(PinHasher.isLegacyPin(s.pinHash!), isFalse);
    expect(s.pinHash, isNot(equals('1234')));
    expect(
        await PinHasher.verify('1234', s.pinHash!, pepperStore: store), isTrue);
    expect(await PinHasher.verify('9999', s.pinHash!, pepperStore: store),
        isFalse);
  });

  test('idempotent: second startup does not re-hash (value stays stable)',
      () async {
    await isar.writeTxn(
        () => isar.appSettings.put(AppSettings(pinHash: '1234')..id = 0));
    final store = _FakePepperStore();
    Future<String> hasher(String pin) =>
        PinHasher.hash(pin, iterations: 1000, pepperStore: store);

    await MigrationRunner.run(isar, pinHasher: hasher);
    final v2 = (await isar.appSettings.get(0))!.pinHash;

    await MigrationRunner.run(isar, pinHasher: hasher);
    final v2b = (await isar.appSettings.get(0))!.pinHash;

    expect(v2b, v2); // unchanged, not re-derived
    expect(await PinHasher.verify('1234', v2b!, pepperStore: store), isTrue);
  });

  test('fallback: hashing failure leaves legacy intact, does not advance to 2',
      () async {
    await isar.writeTxn(
        () => isar.appSettings.put(AppSettings(pinHash: '1234')..id = 0));

    await MigrationRunner.run(
      isar,
      pinHasher: (_) async => throw StateError('secure store down'),
    );

    final s = (await isar.appSettings.get(0))!;
    expect(s.pinHash, '1234'); // legacy preserved, not corrupted
    expect(s.dbSchemaVersion, lessThan(2)); // retried on next boot
    // Legacy compatibility route still verifies the original PIN.
    expect(
      PinHasher.constantTimeEquals('1234'.codeUnits, s.pinHash!.codeUnits),
      isTrue,
    );
  });

  test('other settings preserved through migration', () async {
    await isar.writeTxn(() => isar.appSettings.put(
        AppSettings(pinHash: '1234', userName: 'Ana', themeMode: 'dark')
          ..id = 0));
    final store = _FakePepperStore();

    await MigrationRunner.run(
      isar,
      pinHasher: (pin) =>
          PinHasher.hash(pin, iterations: 1000, pepperStore: store),
    );

    final s = (await isar.appSettings.get(0))!;
    expect(s.userName, 'Ana');
    expect(s.themeMode, 'dark');
  });

  test('no PIN configured: migration just stamps dbSchemaVersion = 3',
      () async {
    await isar.writeTxn(() => isar.appSettings.put(AppSettings()..id = 0));

    await MigrationRunner.run(isar);

    final s = (await isar.appSettings.get(0))!;
    expect(s.dbSchemaVersion, MigrationRunner.currentVersion);
    expect(s.pinHash, isNull);
  });
}
