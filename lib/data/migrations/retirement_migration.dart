import 'package:isar_community/isar.dart';

import '../models/app_settings.dart';
import '../models/retirement_product.dart';
import '../seed/retirement_products_seed.dart';

/// App-level migration for the Mi Retiro module (schema V3 → V4).
///
/// Additive: 4 new collections. Seeds the indicative 7-product catalogue the
/// first time the feature is available (idempotent: only when empty).
class RetirementMigration {
  const RetirementMigration._();

  static const int targetVersion = 4;

  static Future<void> upgrade(Isar isar) async {
    final settings = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
    if (settings.dbSchemaVersion < targetVersion) {
      await isar.writeTxn(() async {
        final cur = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
        cur
          ..dbSchemaVersion = targetVersion
          ..id = 0;
        await isar.appSettings.put(cur);
      });
    }
    final count = await isar.retirementProducts.count();
    if (count == 0) {
      final seed = buildRetirementSeed();
      await isar.writeTxn(() => isar.retirementProducts.putAll(seed));
    }
  }
}
