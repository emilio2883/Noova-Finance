import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/app_flags.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/i18n_lite.dart';
import '../../../data/services/backup_crypto.dart';
import '../../../data/models/budget.dart';
import '../../../data/models/category.dart';
import '../../../data/models/recurring_rule.dart';
import '../../../data/models/transaction.dart';
import '../../../data/models/import_record.dart';
import '../../../data/models/holding.dart';
import '../../../data/models/holding_contribution.dart';
import '../../../data/models/price_snapshot.dart';
import '../../../data/models/investment_lot.dart';
import '../../../data/models/loan.dart';
import '../../../data/models/condition_segment.dart';
import '../../../data/models/loan_payment.dart';
import '../../../data/models/strategy.dart';
import '../../../data/models/savings_contribution.dart';
import '../../../data/models/savings_goal.dart';
import '../../../data/models/retirement_profile.dart';
import '../../../data/models/retirement_scenario.dart';
import '../../../data/models/retirement_holding.dart';
import '../../../data/providers.dart';
import '../../../data/services/sample_data_service.dart';
import '../../loans/loans_providers.dart';
import '../../retirement/retirement_providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

import '../settings_providers.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Datos y respaldos — importar/exportar, copia de seguridad, zona de peligro.
/// Reubica los handlers existentes SIN reescribir su lógica (Art. IV).
class SettingsDataScreen extends ConsumerWidget {
  const SettingsDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsDataTitle)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _backupStatusCard(context, ref),
            SettingsSectionLabel(l10n.settingsDataSectionImportExport),
            SettingsItemTile(
              key: const ValueKey('settings_item_import_excel'),
              icon: Icons.upload_file,
              title: l10n.settingsDataImportExcel,
              subtitle: l10n.settingsDataImportExcelSub,
              onTap: () => context.push('/import'),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_export_excel'),
              icon: Icons.download,
              title: l10n.settingsDataExportExcel,
              subtitle: l10n.settingsDataExportExcelSub,
              onTap: () => _export(context, ref),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_export_csv'),
              icon: Icons.table_view,
              title: l10n.settingsDataExportCsv,
              subtitle: l10n.settingsDataExportCsvSub,
              onTap: () => _exportCsv(context, ref),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_export_pdf'),
              icon: Icons.picture_as_pdf,
              title: l10n.settingsDataExportPdf,
              subtitle: l10n.settingsDataExportPdfSub,
              onTap: () => _exportPdf(context, ref),
            ),
            SettingsSectionLabel(l10n.settingsDataSectionBackup),
            SettingsItemTile(
              key: const ValueKey('settings_item_backup'),
              icon: Icons.backup_outlined,
              title: l10n.settingsDataBackupTitle,
              subtitle: l10n.settingsDataBackupSub,
              onTap: () => _backup(context, ref),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_restore'),
              icon: Icons.restore,
              title: l10n.settingsDataRestoreTitle,
              subtitle: l10n.settingsDataRestoreSub,
              onTap: () => _restore(context, ref),
            ),
            SettingsSectionLabel(l10n.settingsDataSectionTests),
            Consumer(
              builder: (ctx, ref2, _) {
                final s = ref2.watch(appSettingsProvider);
                final on = s.maybeWhen(
                  data: (v) => v.sampleDataLoaded,
                  orElse: () => false,
                );
                return SwitchListTile(
                  key: const ValueKey('settings_item_sample_switch'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  secondary: const Icon(Icons.science_outlined),
                  title: Text(
                    _tr(context, 'Cargar datos de ejemplo', 'Load sample data'),
                  ),
                  subtitle: Text(
                    _tr(
                      context,
                      'Actívalo para probar con datos; apágalo para quitarlos',
                      'Turn on to try with data; turn off to remove it',
                    ),
                  ),
                  value: on,
                  onChanged: (v) => _toggleSample(context, ref2, v),
                );
              },
            ),
            SettingsSectionLabel(l10n.settingsDataSectionDanger),
            SettingsItemTile(
              key: const ValueKey('settings_item_reset_data'),
              icon: Icons.delete_forever,
              title: l10n.settingsDataResetTitle,
              subtitle: l10n.settingsDataResetSub,
              color: context.app.colors.expense,
              onTap: () => _resetData(context, ref),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: context.app.colors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.settingsDataPrivacyNote,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.app.colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final range = await _pickRange(context);
      if (range == null) return;
      final exporter = await ref.read(excelExporterProvider.future);
      final bytes = await exporter.export(start: range.start, end: range.end);

      final dir = await getApplicationDocumentsDirectory();
      final now = DateTime.now();
      final name =
          'noova_finance_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.xlsx';
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(bytes);

      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final settings = await settingsRepo.get();
      settings.lastExportDate = DateTime.now();
      await settingsRepo.update(settings);

      if (!context.mounted) return;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.settingsDataExportReadyTitle),
          content: Text(l10n.settingsDataFileSaved(file.path)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                OpenFilex.open(file.path);
              },
              child: Text(l10n.settingsDataOpenButton),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Share.shareXFiles([
                  XFile(file.path),
                ], text: l10n.settingsDataShareBackupText);
              },
              child: Text(l10n.settingsDataShareButton),
            ),
          ],
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsDataErrorExport(e.toString()))),
      );
    }
  }

  Future<void> _resetData(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsDataResetTitle),
        content: Text(l10n.settingsDataResetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: context.app.colors.expense,
            ),
            child: Text(l10n.settingsDataResetConfirm),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final isar = await ref.read(isarProvider.future);
    await isar.writeTxn(() async {
      await isar.transactions.clear();
      await isar.budgets.clear();
      await isar.recurringRules.clear();
      await isar.savingsContributions.clear();
      await isar.savingsGoals.clear();
      await isar.importRecords.clear();
      await isar.holdings.clear();
      await isar.holdingContributions.clear();
      await isar.priceSnapshots.clear();
      await isar.investmentLots.clear();
      await isar.loans.clear();
      await isar.conditionSegments.clear();
      await isar.loanPayments.clear();
      await isar.strategys.clear();
      await isar.retirementProfiles.clear();
      await isar.retirementScenarios.clear();
      await isar.retirementHoldings.clear();
      await isar.categorys.clear();
    });
    // Reset profile/preferences so the app behaves like a brand-new install.
    final settingsRepo = await ref.read(settingsRepoProvider.future);
    final settings = await settingsRepo.get();
    settings.userName = null;
    settings.isImported = false;
    settings.onboardingDone = false;
    settings.pinHash = null;
    settings.biometricEnabled = false;
    settings.pinFailedAttempts = 0;
    settings.pinLockoutUntil = null;
    settings.investmentsEnabled = false;
    settings.voiceEntryEnabled = false;
    settings.navReminderEnabled = false;
    settings.loansEnabled = false;
    settings.retirementEnabled = false;
    settings.sampleDataLoaded = false;
    settings.walletCaptureEnabled = false;
    await settingsRepo.update(settings);
    AppFlags.onboardingDone = false;
    AppFlags.investmentsEnabled = false;
    AppFlags.voiceEntryEnabled = false;
    AppFlags.loansEnabled = false;
    AppFlags.retirementEnabled = false;
    ref.read(investmentsEnabledProvider.notifier).state = false;
    ref.read(voiceEntryEnabledProvider.notifier).state = false;
    ref.read(loansEnabledProvider.notifier).state = false;
    ref.read(retirementEnabledProvider.notifier).state = false;
    ref.invalidate(settingsRepoProvider);

    ref.invalidate(categoryRepoProvider);
    ref.invalidate(transactionRepoProvider);
    ref.invalidate(budgetRepoProvider);
    ref.invalidate(recurringRepoProvider);
    ref.invalidate(savingsGoalRepoProvider);
    ref.invalidate(holdingRepoProvider);
    ref.invalidate(holdingContributionRepoProvider);
    ref.invalidate(priceSnapshotRepoProvider);
    ref.invalidate(investmentLotRepoProvider);
    ref.invalidate(holdingsProvider);
    ref.invalidate(latestPricesProvider);
    ref.invalidate(holdingLotsProvider);
    ref.invalidate(portfolioProvider);
    ref.invalidate(priceHistoryProvider);
    ref.invalidate(loanRepoProvider);
    ref.invalidate(conditionSegmentRepoProvider);
    ref.invalidate(loanPaymentRepoProvider);
    ref.invalidate(strategyRepoProvider);
    ref.invalidate(loansListProvider);
    ref.invalidate(loansDebtProvider);
    ref.invalidate(dashboardProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.settingsDataResetDone)));
    }
  }

  void _snack(ScaffoldMessengerState messenger, String msg) {
    messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<DateTimeRange?> _pickRange(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    return showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: QuincenaUtils.monthStart(now),
        end: QuincenaUtils.monthEnd(now),
      ),
      helpText: l10n.settingsDataPickRangeHelp,
    );
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final range = await _pickRange(context);
      if (range == null) return;
      final exp = await ref.read(csvExporterProvider.future);
      final f = await exp.saveAndShare(start: range.start, end: range.end);
      _snack(
        messenger,
        l10n.settingsDataCsvGenerated(
          f.path.split(Platform.pathSeparator).last,
        ),
      );
    } catch (e) {
      _snack(messenger, l10n.settingsDataErrorExportCsv(e.toString()));
    }
  }

  Future<void> _exportPdf(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final locale = Localizations.localeOf(context);
    try {
      final range = await _pickRange(context);
      if (range == null) return;
      final exp = await ref.read(pdfExporterProvider.future);
      final f = await exp.exportAndShare(
        start: range.start,
        end: range.end,
        l10n: l10n,
        locale: locale,
      );
      _snack(
        messenger,
        l10n.settingsDataPdfGenerated(
          f.path.split(Platform.pathSeparator).last,
        ),
      );
    } catch (e) {
      _snack(messenger, l10n.settingsDataErrorExportPdf(e.toString()));
    }
  }

  Future<String?> _askPassword(
    BuildContext context,
    ScaffoldMessengerState messenger, {
    required bool confirm,
  }) async {
    final c1 = TextEditingController();
    final c2 = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          confirm
              ? tr(context, 'Proteger respaldo', 'Protect backup')
              : tr(context, 'Contraseña del respaldo', 'Backup password'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              confirm
                  ? tr(
                      context,
                      'El respaldo se cifrará con esta contraseña. Sin ella no se podrá restaurar.',
                      'The backup will be encrypted with this password. Without it, it cannot be restored.',
                    )
                  : tr(
                      context,
                      'Escribe la contraseña con la que se cifró el respaldo.',
                      'Enter the password used to encrypt the backup.',
                    ),
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: c1,
              obscureText: true,
              autofocus: true,
              decoration: InputDecoration(
                labelText: tr(context, 'Contraseña', 'Password'),
              ),
            ),
            if (confirm) ...[
              const SizedBox(height: 8),
              TextField(
                controller: c2,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: tr(
                    context,
                    'Confirmar contraseña',
                    'Confirm password',
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(context, 'Cancelar', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(context, 'Aceptar', 'OK')),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    if (!context.mounted) return null;
    final p = c1.text;
    if (p.length < 4) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'La contraseña debe tener al menos 4 caracteres.',
              'Password must be at least 4 characters.',
            ),
          ),
        ),
      );
      return null;
    }
    if (confirm && p != c2.text) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'Las contraseñas no coinciden.',
              'Passwords do not match.',
            ),
          ),
        ),
      );
      return null;
    }
    return p;
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final pw = await _askPassword(context, messenger, confirm: true);
    if (pw == null) return;
    try {
      final svc = await ref.read(backupServiceProvider.future);
      final f = await svc.exportAndShare(password: pw);
      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final settings = await settingsRepo.get();
      settings.lastBackupDate = DateTime.now();
      await settingsRepo.update(settings);
      _snack(
        messenger,
        l10n.settingsDataBackupCreated(
          f.path.split(Platform.pathSeparator).last,
        ),
      );
    } catch (e) {
      _snack(messenger, l10n.settingsDataErrorBackup(e.toString()));
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withReadStream: true,
      );
      if (picked == null || picked.files.isEmpty) return;
      final chosen = picked.files.single;
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.settingsDataRestoreTitle),
          content: Text(l10n.settingsDataRestoreBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.settingsDataRestoreConfirm),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final svc = await ref.read(backupServiceProvider.future);
      // Prefer reading from path (more reliable than withData on Android).
      List<int>? bytes = chosen.bytes;
      if (bytes == null && chosen.path != null) {
        try {
          bytes = await File(chosen.path!).readAsBytes();
        } catch (_) {}
      }
      if (bytes == null && chosen.readStream != null) {
        final acc = <int>[];
        await for (final chunk in chosen.readStream!) {
          acc.addAll(chunk);
        }
        bytes = acc;
      }
      if (bytes == null) {
        _snack(messenger, l10n.settingsDataReadFileError);
        return;
      }
      var raw = utf8.decode(bytes, allowMalformed: true);
      if (raw.startsWith('\uFEFF')) raw = raw.substring(1);
      String? pw;
      if (BackupCrypto.isEncrypted(raw)) {
        if (!context.mounted) return;
        pw = await _askPassword(context, messenger, confirm: false);
        if (pw == null) return;
      }
      await svc.restoreJson(raw, password: pw);
      ref.invalidate(settingsRepoProvider);
      ref.invalidate(categoryRepoProvider);
      ref.invalidate(transactionRepoProvider);
      ref.invalidate(dashboardProvider);
      // Inversiones (FR-015): reflejar los datos restaurados sin reiniciar la
      // app. Se invalidan repos y providers derivados (holdings, precios, lotes).
      ref.invalidate(holdingRepoProvider);
      ref.invalidate(holdingContributionRepoProvider);
      ref.invalidate(priceSnapshotRepoProvider);
      ref.invalidate(investmentLotRepoProvider);
      ref.invalidate(holdingsProvider);
      ref.invalidate(latestPricesProvider);
      ref.invalidate(holdingLotsProvider);
      final isar2 = await ref.read(isarProvider.future);
      final nTx = await isar2.transactions.count();
      final nCat = await isar2.categorys.count();
      final nGoal = await isar2.savingsGoals.count();
      final nHold = await isar2.holdings.count();
      _snack(messenger, l10n.settingsDataRestoreDone);
      _snack(
        messenger,
        'Restaurado: $nTx movimientos · $nCat categorías · '
        '$nGoal metas · $nHold activos',
      );
      // The PIN is local to the device and is never restored (FR-014).
      _snack(messenger, l10n.settingsDataPinReconfigureAfterRestore);
    } on FormatException {
      _snack(
        messenger,
        'El archivo no es un respaldo válido de Noova Finance (.noova).',
      );
    } catch (e) {
      _snack(messenger, l10n.settingsDataErrorRestore(e.toString()));
    }
  }

  Future<void> _toggleSample(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final isar = await ref.read(isarProvider.future);
      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final s = await settingsRepo.get();
      if (value) {
        final added = await SampleDataService(isar).seed();
        s.onboardingDone = true;
        s.investmentsEnabled = true;
        s.voiceEntryEnabled = true;
        s.loansEnabled = true;
        s.sampleDataLoaded = true;
        await settingsRepo.update(s);
        AppFlags.onboardingDone = true;
        AppFlags.investmentsEnabled = true;
        AppFlags.voiceEntryEnabled = true;
        AppFlags.loansEnabled = true;
        ref.read(investmentsEnabledProvider.notifier).state = true;
        ref.read(voiceEntryEnabledProvider.notifier).state = true;
        ref.read(loansEnabledProvider.notifier).state = true;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              added
                  ? l10n.settingsDataSampleLoaded
                  : l10n.settingsDataSampleAlready,
            ),
          ),
        );
      } else {
        await isar.writeTxn(() async {
          await isar.transactions.clear();
          await isar.budgets.clear();
          await isar.recurringRules.clear();
          await isar.savingsContributions.clear();
          await isar.savingsGoals.clear();
          await isar.importRecords.clear();
          await isar.holdings.clear();
          await isar.holdingContributions.clear();
          await isar.priceSnapshots.clear();
          await isar.investmentLots.clear();
          await isar.loans.clear();
          await isar.conditionSegments.clear();
          await isar.loanPayments.clear();
          await isar.strategys.clear();
          await isar.retirementProfiles.clear();
          await isar.retirementScenarios.clear();
          await isar.retirementHoldings.clear();
          await isar.categorys.clear();
        });
        s.investmentsEnabled = false;
        s.voiceEntryEnabled = false;
        s.navReminderEnabled = false;
        s.loansEnabled = false;
        s.retirementEnabled = false;
        s.sampleDataLoaded = false;
        s.walletCaptureEnabled = false;
        await settingsRepo.update(s);
        AppFlags.investmentsEnabled = false;
        AppFlags.voiceEntryEnabled = false;
        AppFlags.loansEnabled = false;
        AppFlags.retirementEnabled = false;
        ref.read(investmentsEnabledProvider.notifier).state = false;
        ref.read(voiceEntryEnabledProvider.notifier).state = false;
        ref.read(loansEnabledProvider.notifier).state = false;
        ref.read(retirementEnabledProvider.notifier).state = false;
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsDataSampleCleared)),
        );
      }
      ref.invalidate(appSettingsProvider);
      ref.invalidate(settingsRepoProvider);
      ref.invalidate(categoryRepoProvider);
      ref.invalidate(transactionRepoProvider);
      ref.invalidate(budgetRepoProvider);
      ref.invalidate(recurringRepoProvider);
      ref.invalidate(savingsGoalRepoProvider);
      ref.invalidate(holdingRepoProvider);
      ref.invalidate(holdingContributionRepoProvider);
      ref.invalidate(priceSnapshotRepoProvider);
      ref.invalidate(investmentLotRepoProvider);
      ref.invalidate(holdingsProvider);
      ref.invalidate(latestPricesProvider);
      ref.invalidate(holdingLotsProvider);
      ref.invalidate(portfolioProvider);
      ref.invalidate(priceHistoryProvider);
      ref.invalidate(loanRepoProvider);
      ref.invalidate(conditionSegmentRepoProvider);
      ref.invalidate(loanPaymentRepoProvider);
      ref.invalidate(strategyRepoProvider);
      ref.invalidate(loansListProvider);
      ref.invalidate(loansDebtProvider);
      ref.invalidate(dashboardProvider);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsDataSampleErrorLoad(e.toString()))),
      );
    }
  }

  Widget _backupStatusCard(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final app = context.app;
    return Card(
      key: const ValueKey('settings_backup_status'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder(
          future: ref.read(settingsRepoProvider.future).then((r) => r.get()),
          builder: (ctx, snap) {
            final st = snap.data;
            final last = st?.lastBackupDate;
            String msg;
            if (last == null) {
              msg = l10n.settingsDataNoBackups;
            } else {
              final days = DateTime.now().difference(last).inDays;
              msg = days <= 0
                  ? l10n.settingsDataLastBackupToday
                  : l10n.settingsDataLastBackupDays(days);
            }
            final warn =
                last == null || DateTime.now().difference(last).inDays >= 7;
            return Row(
              children: [
                Icon(
                  Icons.backup_outlined,
                  size: 18,
                  color: warn ? app.colors.warning : app.colors.income,
                ),
                SizedBox(width: app.spacing.sm),
                Expanded(
                  child: Text(
                    msg,
                    style: TextStyle(
                      fontSize: 12,
                      color: warn
                          ? app.colors.warning
                          : app.colors.textSecondary,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
