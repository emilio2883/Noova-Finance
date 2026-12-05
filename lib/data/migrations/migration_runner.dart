import 'package:isar/isar.dart';

import '../models/app_settings.dart';
import 'lots_migration.dart';
import 'pin_security_migration.dart';

/// Runs app-level, versioned data migrations once at startup.
///
/// The applied version is persisted in `AppSettings.dbSchemaVersion`
/// (0 = pre-lots, 1 = lots migration applied, 2 = PIN hardened). Calling [run]
/// repeatedly is cheap and idempotent when already up to date.
class MigrationRunner {
  const MigrationRunner._();

  /// Latest data-schema version known to this build.
  static const int currentVersion = PinSecurityMigration.targetVersion;

  /// [pinHasher] is injectable for tests to force the secure-store failure path;
  /// production uses [PinHasher.hash] via the migration default.
  static Future<void> run(
    Isar isar, {
    Future<String> Function(String pin)? pinHasher,
  }) async {
    final settings = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
    var version = settings.dbSchemaVersion;

    if (version < 1) {
      await LotsMigration.upgrade(isar);
      version = 1;
    }
    if (version < 2) {
      // Only advance to 2 when the PIN migration completed. A failed hash leaves
      // the legacy PIN intact and retries on the next boot (non-blocking).
      final ok = await PinSecurityMigration.upgrade(isar, hasher: pinHasher);
      if (ok) version = 2;
    }

    // Re-read so a pinHash written by the migration is not clobbered by the
    // stale in-memory instance loaded above.
    final fresh = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
    if (fresh.dbSchemaVersion != version) {
      fresh
        ..dbSchemaVersion = version
        ..id = 0;
      await isar.writeTxn(() => isar.appSettings.put(fresh));
    }
  }
}
