import 'package:isar_community/isar.dart';

import '../models/app_settings.dart';
import '../services/pin_hasher.dart';

/// App-level data migration (schema version V1 → V2) that upgrades a legacy
/// clear PIN into a hardened v2 credential (PBKDF2 + salt + pepper).
///
/// Idempotent (a v2 credential is not legacy → no-op) and non-blocking: if
/// hashing fails unexpectedly, the legacy value is left intact and the caller
/// keeps `dbSchemaVersion < 2` so it retries on the next boot; the lock then
/// uses the legacy compatibility route (plan §3-D4/D5).
class PinSecurityMigration {
  const PinSecurityMigration._();

  static const int targetVersion = 2;

  /// Returns `true` when there is nothing left to migrate (no PIN, already v2,
  /// or hashing succeeded). Returns `false` when hashing failed so the caller
  /// does not advance the schema version (non-blocking fallback).
  static Future<bool> upgrade(
    Isar isar, {
    Future<String> Function(String pin)? hasher,
  }) async {
    final stored = (await isar.appSettings.get(0))?.pinHash;
    if (stored == null || stored.isEmpty) return true;
    if (!PinHasher.isLegacyPin(stored)) return true; // v2 / unknown format

    try {
      final v2 = await (hasher ?? PinHasher.hash)(stored);
      await isar.writeTxn(() async {
        final cur = await isar.appSettings.get(0);
        if (cur != null) {
          cur.pinHash = v2;
          await isar.appSettings.put(cur);
        }
      });
      return true;
    } catch (_) {
      return false; // leave legacy untouched; retry next boot
    }
  }
}
