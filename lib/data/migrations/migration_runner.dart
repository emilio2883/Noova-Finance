import 'package:isar/isar.dart';

import '../models/app_settings.dart';
import 'lots_migration.dart';

/// Runs app-level, versioned data migrations once at startup.
///
/// The applied version is persisted in `AppSettings.dbSchemaVersion` (0 =
/// pre-lots, 1 = lots migration applied). Calling [run] repeatedly is cheap
/// and idempotent when already up to date.
class MigrationRunner {
  const MigrationRunner._();

  /// Latest data-schema version known to this build.
  static const int currentVersion = LotsMigration.targetVersion;

  static Future<void> run(Isar isar) async {
    final settings = (await isar.appSettings.get(0)) ?? (AppSettings()..id = 0);
    var version = settings.dbSchemaVersion;

    if (version < 1) {
      await LotsMigration.upgrade(isar);
      version = 1;
    }
    // Future migrations: if (version < 2) { MigrationV2.upgrade(isar); version = 2; }

    if (settings.dbSchemaVersion != version) {
      settings
        ..dbSchemaVersion = version
        ..id = 0;
      await isar.writeTxn(() => isar.appSettings.put(settings));
    }
  }
}
