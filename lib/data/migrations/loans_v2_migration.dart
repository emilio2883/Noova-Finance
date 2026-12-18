import 'package:isar_community/isar.dart';

import '../models/app_settings.dart';

/// App-level migration for Préstamos v2 (schema V4 → V5). Additive: adds
/// LoanCollateral/LoanValuation collections and new Loan fields. Existing rows
/// remain untouched; no destructive rewrite.
class LoansV2Migration {
  const LoansV2Migration._();

  static const int targetVersion = 5;

  static Future<void> upgrade(Isar isar) async {
    final current = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
    if (current.dbSchemaVersion >= targetVersion) return;
    await isar.writeTxn(() async {
      final s = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
      s
        ..dbSchemaVersion = targetVersion
        ..id = 0;
      await isar.appSettings.put(s);
    });
  }
}
