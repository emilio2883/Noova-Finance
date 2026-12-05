import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/app_flags.dart';
import 'core/router.dart';
import 'core/services/notification_service.dart';
import 'l10n/app_localizations.dart';
import 'data/database.dart';
import 'data/migrations/migration_runner.dart';
import 'data/repositories/recurring_repo.dart';
import 'data/repositories/savings_goal_repo.dart';
import 'data/repositories/settings_repo.dart';
import 'data/repositories/transaction_repo.dart';
import 'data/models/recurring_rule.dart';
import 'data/models/transaction.dart';
import 'data/services/recurring_generator.dart';
import 'data/services/backup_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Offline startup: open DB, generate overdue recurring txns (T039),
  // cache PIN state, init local notifications.
  final isar = await AppDatabase.instance;

  // Versioned, idempotent data migration (lots backfill). Cheap when current.
  await MigrationRunner.run(isar);

  final generator = RecurringGenerator(
    RecurringRepository(isar),
    TransactionRepository(isar),
  );
  await generator.generateDue();
  await SavingsGoalRepository(isar).generateRecurring();

  // Auto-backup on open (offline safety net): keep a rolling local snapshot.
  // Best-effort; never blocks startup.
  try {
    final backupSvc = BackupService(isar);
    final json = await backupSvc.exportJson();
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/noova_auto_backup.noova');
    if (await f.exists()) {
      await f.copy('${dir.path}/noova_auto_backup.prev.noova');
    }
    await f.writeAsString(json);
  } catch (_) {}

  final settingsRepo = SettingsRepository(isar);
  final settings = await settingsRepo.get();
  UnlockState.instance.pinRequired = settings.pinHash?.isNotEmpty ?? false;
  // Existing users with data should not be forced through onboarding.
  if (!settings.onboardingDone && await isar.transactions.count() > 0) {
    settings.onboardingDone = true;
    await settingsRepo.update(settings);
  }
  AppFlags.onboardingDone = settings.onboardingDone;
  AppFlags.investmentsEnabled = settings.investmentsEnabled;
  AppFlags.voiceEntryEnabled = settings.voiceEntryEnabled;

  await NotificationService.init();

  // Re-schedule bill/subscription reminders for active rules (offline).
  try {
    final recRepo = RecurringRepository(isar);
    final rules = await recRepo.getActive();
    final now = DateTime.now();
    final sys = WidgetsBinding.instance.platformDispatcher.locale;
    final l10n =
        lookupAppLocalizations(Locale(sys.languageCode == 'en' ? 'en' : 'es'));
    for (final r in rules) {
      final when = _nextBillDate(r, now);
      if (when == null) continue;
      final remind = when.subtract(Duration(days: r.reminderDaysBefore));
      if (remind.isAfter(now)) {
        await NotificationService.scheduleBillReminder(
          id: 2000 + r.id,
          when: remind,
          title: l10n.notifPaymentScheduled,
          body: l10n.notifBillBody(
            r.label ?? l10n.notifRecurring,
            r.type == TransactionType.expense
                ? l10n.notifCharge
                : l10n.notifIncome,
          ),
          l10n: l10n,
        );
      }
    }
  } catch (_) {
    // Notifications are best-effort; never block startup.
  }

  runApp(
    const ProviderScope(
      child: NoovaApp(),
    ),
  );
}

DateTime? _nextBillDate(RecurringRule r, DateTime now) {
  var y = now.year, m = now.month;
  final startDay =
      DateTime(r.startDate.year, r.startDate.month, r.startDate.day);
  for (var i = 0; i < 3; i++) {
    final last = DateTime(y, m + 1, 0).day;
    final day = r.activationDay > last ? last : r.activationDay;
    final d = DateTime(y, m, day);
    final okStart = !d.isBefore(startDay);
    final okEnd = r.endDate == null || !d.isAfter(r.endDate!);
    final okNow = !d.isBefore(DateTime(now.year, now.month, now.day));
    if (okStart && okEnd && okNow) return d;
    m++;
    if (m > 12) {
      m = 1;
      y++;
    }
  }
  return null;
}
