import 'package:isar_community/isar.dart';

import '../models/app_settings.dart';

/// App-level data migration for the loans feature (schema version V2 → V3).
///
/// The Isar schema change is purely **additive**: 4 new collections
/// (`Loan`, `ConditionSegment`, `LoanPayment`, `Strategy`) plus one optional
/// field (`RecurringRule.loanId`). Isar migrates this automatically without any
/// destructive transformation, so there is **no data backfill** to perform.
///
/// This class is therefore a **version firewall**: idempotent (a version `>= 3`
/// is a no-op) and data-preserving (it touches nothing but `dbSchemaVersion`).
class LoansMigration {
  const LoansMigration._();

  static const int targetVersion = 3;

  /// V2 → V3. Stamps `AppSettings.dbSchemaVersion = 3` once.
  ///
  /// Idempotent: re-running when already at `targetVersion` (or newer) returns
  /// immediately without any write.
  static Future<void> upgrade(Isar isar) async {
    final settings = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
    if (settings.dbSchemaVersion >= targetVersion) return; // idempotent

    await isar.writeTxn(() async {
      final cur = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
      cur
        ..dbSchemaVersion = targetVersion
        ..id = 0;
      await isar.appSettings.put(cur);
    });
  }
}
