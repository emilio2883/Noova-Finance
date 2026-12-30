import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/app_flags.dart';
import 'core/utils/i18n_lite.dart';
import 'core/router.dart';
import 'core/services/notification_service.dart';
import 'l10n/app_localizations.dart';
import 'data/database.dart';
import 'data/migrations/migration_runner.dart';
import 'data/repositories/recurring_repo.dart';
import 'data/repositories/savings_goal_repo.dart';
import 'data/repositories/settings_repo.dart';
import 'data/repositories/transaction_repo.dart';
import 'data/repositories/loan_repo.dart';
import 'data/repositories/condition_segment_repo.dart';
import 'data/repositories/loan_payment_repo.dart';
import 'data/models/recurring_rule.dart';
import 'data/models/transaction.dart';
import 'data/services/recurring_generator.dart';
import 'data/services/backup_service.dart';
import 'data/migrations/loan_categories_migration.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Offline startup: open DB, generate overdue recurring txns (T039),
    // cache PIN state, init local notifications.
    final isar = await AppDatabase.instance;

    // Versioned, idempotent data migration (lots backfill). Cheap when current.
    await MigrationRunner.run(isar);

    // Idempotent cleanup: legacy loan-payment mirror transactions move under
    // the loan's own subcategory (Prestamo → <loan>). No-op when already clean.
    await LoanCategoriesMigration.upgrade(isar);

    // Recurring generation and savings goals are deferred to _postStartup so
    // they never block the first frame (large imported datasets made cold start
    // look frozen on Android).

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
    AppFlags.loansEnabled = settings.loansEnabled;
    AppFlags.retirementEnabled = settings.retirementEnabled;

    await NotificationService.init();

    AppFlags.showSplash = true; // branded launch intro (spec 039)

    runApp(const ProviderScope(child: NoovaApp()));

    // Background, best-effort: never blocks the first frame.
    unawaited(_postStartup(isar));
  } catch (e, st) {
    // Never crash to a blank screen: show a recoverable error instead.
    runApp(_StartupFailure(error: e, stack: st));
  }
}

/// Background startup tasks — auto-backup + reminders, off the UI path.
Future<void> _postStartup(Isar isar) async {
  // Deferred off the first-frame path: on large imported datasets these
  // queries can take seconds and previously delayed the first frame.
  try {
    final generator = RecurringGenerator(
      RecurringRepository(isar),
      TransactionRepository(isar),
      loanRepo: LoanRepository(isar),
      conditionSegmentRepo: ConditionSegmentRepository(isar),
      loanPaymentRepo: LoanPaymentRepository(isar),
    );
    await generator.generateDue();
    await SavingsGoalRepository(isar).generateRecurring();
  } catch (_) {
    // Best-effort: retried on next launch.
  }
  await _autoBackup(isar);
  await _scheduleReminders(isar);
}

/// Rolling local snapshot (offline safety net), throttled to ~once per day.
Future<void> _autoBackup(Isar isar) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/noova_auto_backup.noova');
    if (await f.exists()) {
      final age = DateTime.now().difference(await f.lastModified());
      if (age.inHours < 20) return; // Already backed up today.
      await f.copy('${dir.path}/noova_auto_backup.prev.noova');
    }
    final json = await BackupService(isar).exportJson();
    await f.writeAsString(json);
  } catch (_) {
    // Best-effort; ignore.
  }
}

/// Re-schedule bill/subscription reminders for active rules (offline).
Future<void> _scheduleReminders(Isar isar) async {
  try {
    final recRepo = RecurringRepository(isar);
    final rules = await recRepo.getActive();
    final now = DateTime.now();
    final sys = WidgetsBinding.instance.platformDispatcher.locale;
    final l10n = lookupAppLocalizations(
      Locale(sys.languageCode == 'en' ? 'en' : 'es'),
    );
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
}

DateTime? _nextBillDate(RecurringRule r, DateTime now) {
  var y = now.year, m = now.month;
  final startDay = DateTime(
    r.startDate.year,
    r.startDate.month,
    r.startDate.day,
  );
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

/// Minimal recovery screen shown if startup (DB open / migrations) fails, so
/// the app never presents a blank/broken window.
class _StartupFailure extends StatelessWidget {
  final Object error;
  final StackTrace stack;
  const _StartupFailure({required this.error, required this.stack});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                Text(
                  tr(
                    context,
                    'No se pudo iniciar Noova Finance',
                    'Could not start Noova Finance',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    context,
                    'Cierra y vuelve a abrir la app. Si el problema continúa, '
                        'reinstala o restaura un respaldo reciente.',
                    'Close and reopen the app. If the problem persists, '
                        'reinstall or restore a recent backup.',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  '$error',
                  style: const TextStyle(fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
