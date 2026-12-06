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
import '../../../data/models/budget.dart';
import '../../../data/models/category.dart';
import '../../../data/models/recurring_rule.dart';
import '../../../data/models/transaction.dart';
import '../../../data/models/import_record.dart';
import '../../../data/models/holding.dart';
import '../../../data/models/holding_contribution.dart';
import '../../../data/models/price_snapshot.dart';
import '../../../data/models/investment_lot.dart';
import '../../../data/models/savings_contribution.dart';
import '../../../data/models/savings_goal.dart';
import '../../../data/providers.dart';
import '../../../data/services/sample_data_service.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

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
            SettingsSectionLabel('PRUEBAS'),
            SettingsItemTile(
              key: const ValueKey('settings_item_sample_data'),
              icon: Icons.science_outlined,
              title: 'Cargar datos de ejemplo',
              subtitle: 'Rellena la app con datos de prueba (para tester)',
              onTap: () => _loadSample(context, ref),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_clear_sample'),
              icon: Icons.delete_sweep_outlined,
              title: 'Borrar datos de ejemplo',
              subtitle: 'Quita los datos de prueba sin rehacer el onboarding',
              color: context.app.colors.warning,
              onTap: () => _clearSample(context, ref),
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
                  Icon(Icons.lock_outline,
                      size: 16, color: context.app.colors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tus datos se guardan solo en tu dispositivo y no se envían a ningún servidor.',
                      style: TextStyle(
                          fontSize: 12, color: context.app.colors.textSecondary),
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
                Share.shareXFiles([XFile(file.path)],
                    text: l10n.settingsDataShareBackupText);
              },
              child: Text(l10n.settingsDataShareButton),
            ),
          ],
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsDataErrorExport(e.toString()))));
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
              child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: context.app.colors.expense),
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
    await settingsRepo.update(settings);
    AppFlags.onboardingDone = false;
    AppFlags.investmentsEnabled = false;
    AppFlags.voiceEntryEnabled = false;
    ref.read(investmentsEnabledProvider.notifier).state = false;
    ref.read(voiceEntryEnabledProvider.notifier).state = false;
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
    ref.invalidate(dashboardProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsDataResetDone)),
      );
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
              f.path.split(Platform.pathSeparator).last));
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
              f.path.split(Platform.pathSeparator).last));
    } catch (e) {
      _snack(messenger, l10n.settingsDataErrorExportPdf(e.toString()));
    }
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final svc = await ref.read(backupServiceProvider.future);
      final f = await svc.exportAndShare();
      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final settings = await settingsRepo.get();
      settings.lastBackupDate = DateTime.now();
      await settingsRepo.update(settings);
      _snack(
          messenger,
          l10n.settingsDataBackupCreated(
              f.path.split(Platform.pathSeparator).last));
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
        withData: true,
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
                child: Text(l10n.commonCancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.settingsDataRestoreConfirm)),
          ],
        ),
      );
      if (ok != true) return;
      final svc = await ref.read(backupServiceProvider.future);
      final bytes = chosen.bytes;
      String? raw;
      if (bytes != null) {
        raw = utf8.decode(bytes, allowMalformed: true);
      } else if (chosen.path != null) {
        raw = await File(chosen.path!).readAsString();
      } else {
        _snack(messenger, l10n.settingsDataReadFileError);
        return;
      }
      if (raw.startsWith('\uFEFF')) raw = raw.substring(1);
      await svc.restoreJson(raw);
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
          '$nGoal metas · $nHold activos');
      // The PIN is local to the device and is never restored (FR-014).
      _snack(messenger, l10n.settingsDataPinReconfigureAfterRestore);
    } on FormatException {
      _snack(messenger,
          'El archivo no es un respaldo válido de Noova Finance (.noova).');
    } catch (e) {
      _snack(messenger, l10n.settingsDataErrorRestore(e.toString()));
    }
  }

  Future<void> _loadSample(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cargar datos de ejemplo'),
        content: const Text(
            'Se agregarán categorías, movimientos, presupuestos, metas, suscripciones e inversiones de ejemplo. '
            'Úsalo en una instalación de prueba. ¿Continuar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cargar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final isar = await ref.read(isarProvider.future);
      final added = await SampleDataService(isar).seed();
      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final s = await settingsRepo.get();
      s.onboardingDone = true;
      s.investmentsEnabled = true;
      s.voiceEntryEnabled = true;
      await settingsRepo.update(s);
      AppFlags.onboardingDone = true;
      AppFlags.investmentsEnabled = true;
      AppFlags.voiceEntryEnabled = true;
      ref.read(investmentsEnabledProvider.notifier).state = true;
      ref.read(voiceEntryEnabledProvider.notifier).state = true;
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
      ref.invalidate(dashboardProvider);
      messenger.showSnackBar(SnackBar(
          content: Text(added
              ? 'Datos de ejemplo cargados ✓'
              : 'Ya existen datos de ejemplo; no se duplicaron.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error al cargar ejemplos: $e')));
    }
  }

  /// Quita los datos de ejemplo conservando perfil, PIN y preferencias.
  /// No reinicia el onboarding (a diferencia de "Borrar todos los datos").
  Future<void> _clearSample(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar datos de ejemplo'),
        content: const Text(
            'Se eliminarán TODOS los datos de prueba (movimientos, categorías, '
            'presupuestos, metas, suscripciones e inversiones). '
            'Tu perfil, PIN y preferencias se conservan y NO tendrás que '
            'rehacer el onboarding. ¿Continuar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: context.app.colors.expense),
            child: const Text('Borrar ejemplos'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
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
        await isar.categorys.clear();
      });
      // Keep identity/security/onboarding; only zero the feature switches so
      // Inicio queda limpio (sin Inversiones) hasta que el usuario las active.
      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final settings = await settingsRepo.get();
      settings.investmentsEnabled = false;
      settings.voiceEntryEnabled = false;
      settings.navReminderEnabled = false;
      await settingsRepo.update(settings);
      AppFlags.investmentsEnabled = false;
      AppFlags.voiceEntryEnabled = false;
      ref.read(investmentsEnabledProvider.notifier).state = false;
      ref.read(voiceEntryEnabledProvider.notifier).state = false;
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
      ref.invalidate(dashboardProvider);
      messenger.showSnackBar(
          const SnackBar(content: Text('Datos de ejemplo eliminados ✓')));
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text('Error al borrar ejemplos: $e')));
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
                Icon(Icons.backup_outlined,
                    size: 18,
                    color: warn ? app.colors.warning : app.colors.income),
                SizedBox(width: app.spacing.sm),
                Expanded(
                  child: Text(msg,
                      style: TextStyle(
                          fontSize: 12,
                          color: warn
                              ? app.colors.warning
                              : app.colors.textSecondary)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
