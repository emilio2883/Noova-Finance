import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../../core/app_flags.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/budget.dart';
import '../../../data/models/category.dart';
import '../../../data/models/recurring_rule.dart';
import '../../../data/models/transaction.dart';
import '../../../data/models/import_record.dart';
import '../../../data/models/savings_contribution.dart';
import '../../../data/models/savings_goal.dart';
import '../../../data/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

/// Datos y respaldos — importar/exportar, copia de seguridad, zona de peligro.
/// Reubica los handlers existentes SIN reescribir su lógica (Art. IV).
class SettingsDataScreen extends ConsumerWidget {
  const SettingsDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Datos y respaldos')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _backupStatusCard(context, ref),
            const SettingsSectionLabel('Importar/Exportar'),
            SettingsItemTile(
              key: const ValueKey('settings_item_import_excel'),
              icon: Icons.upload_file,
              title: 'Importar Excel',
              subtitle: 'Cargar archivo Excel de tu Estado Financiero',
              onTap: () => context.push('/import'),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_export_excel'),
              icon: Icons.download,
              title: 'Exportar a Excel',
              subtitle: 'Guardar .xlsx en el dispositivo y abrir con Excel',
              onTap: () => _export(context, ref),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_export_csv'),
              icon: Icons.table_view,
              title: 'Exportar CSV',
              subtitle: 'Transacciones en .csv (abre en Excel)',
              onTap: () => _exportCsv(context, ref),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_export_pdf'),
              icon: Icons.picture_as_pdf,
              title: 'Exportar PDF (reporte)',
              subtitle: 'Reporte resumido del mes por categoría',
              onTap: () => _exportPdf(context, ref),
            ),
            const SettingsSectionLabel('Copia de seguridad'),
            SettingsItemTile(
              key: const ValueKey('settings_item_backup'),
              icon: Icons.backup_outlined,
              title: 'Respaldar datos',
              subtitle: 'Copia de seguridad local (.noova)',
              onTap: () => _backup(context, ref),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_restore'),
              icon: Icons.restore,
              title: 'Restaurar datos',
              subtitle: 'Recuperar desde un respaldo .noova',
              onTap: () => _restore(context, ref),
            ),
            const SettingsSectionLabel('Zona de peligro'),
            SettingsItemTile(
              key: const ValueKey('settings_item_reset_data'),
              icon: Icons.delete_forever,
              title: 'Borrar todos los datos',
              subtitle:
                  'Deja la app en cero: datos, categorías, metas y nombre',
              color: context.app.colors.expense,
              onTap: () => _resetData(context, ref),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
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
          title: const Text('Exportación lista'),
          content: Text('Archivo guardado en:\n${file.path}'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                OpenFilex.open(file.path);
              },
              child: const Text('Abrir'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Share.shareXFiles([XFile(file.path)],
                    text: 'Respaldo Noova Finance');
              },
              child: const Text('Compartir'),
            ),
          ],
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error al exportar: $e')));
    }
  }

  Future<void> _resetData(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar todos los datos'),
        content: const Text(
            'Se eliminarán TODOS los datos: transacciones, categorías y subcategorías, presupuestos, metas y aportes, recurrentes, suscripciones e historial de importaciones. También se restablece tu nombre y perfil, y se reinicia el onboarding. La app quedará como nueva. Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: context.app.colors.expense),
            child: const Text('Borrar todo'),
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
    await settingsRepo.update(settings);
    AppFlags.onboardingDone = false;

    ref.invalidate(categoryRepoProvider);
    ref.invalidate(transactionRepoProvider);
    ref.invalidate(budgetRepoProvider);
    ref.invalidate(recurringRepoProvider);
    ref.invalidate(savingsGoalRepoProvider);
    ref.invalidate(dashboardProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('App restablecida: todos los datos fueron eliminados')),
      );
    }
  }

  void _snack(ScaffoldMessengerState messenger, String msg) {
    messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<DateTimeRange?> _pickRange(BuildContext context) {
    final now = DateTime.now();
    return showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: QuincenaUtils.monthStart(now),
        end: QuincenaUtils.monthEnd(now),
      ),
      helpText: 'Elige el rango de meses a exportar',
    );
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final range = await _pickRange(context);
      if (range == null) return;
      final exp = await ref.read(csvExporterProvider.future);
      final f = await exp.saveAndShare(start: range.start, end: range.end);
      _snack(messenger,
          'CSV generado: ${f.path.split(Platform.pathSeparator).last}');
    } catch (e) {
      _snack(messenger, 'Error al exportar CSV: $e');
    }
  }

  Future<void> _exportPdf(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final range = await _pickRange(context);
      if (range == null) return;
      final exp = await ref.read(pdfExporterProvider.future);
      final f = await exp.exportAndShare(start: range.start, end: range.end);
      _snack(messenger,
          'PDF generado: ${f.path.split(Platform.pathSeparator).last}');
    } catch (e) {
      _snack(messenger, 'Error al exportar PDF: $e');
    }
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final svc = await ref.read(backupServiceProvider.future);
      final f = await svc.exportAndShare();
      final settingsRepo = await ref.read(settingsRepoProvider.future);
      final settings = await settingsRepo.get();
      settings.lastBackupDate = DateTime.now();
      await settingsRepo.update(settings);
      _snack(messenger,
          'Respaldo creado: ${f.path.split(Platform.pathSeparator).last}');
    } catch (e) {
      _snack(messenger, 'Error al respaldar: $e');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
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
          title: const Text('Restaurar datos'),
          content: const Text(
              'Esto reemplazará TODOS los datos actuales con el contenido del respaldo. ¿Continuar?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Restaurar')),
          ],
        ),
      );
      if (ok != true) return;
      final svc = await ref.read(backupServiceProvider.future);
      final bytes = chosen.bytes;
      if (bytes != null) {
        await svc.restoreJson(utf8.decode(bytes));
      } else if (chosen.path != null) {
        await svc.restoreFile(File(chosen.path!));
      } else {
        _snack(messenger, 'No se pudo leer el archivo seleccionado');
        return;
      }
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
      _snack(messenger, 'Datos restaurados');
    } catch (e) {
      _snack(messenger, 'Error al restaurar: $e');
    }
  }

  Widget _backupStatusCard(BuildContext context, WidgetRef ref) {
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
              msg = 'Sin respaldos aún';
            } else {
              final days = DateTime.now().difference(last).inDays;
              msg = days <= 0
                  ? 'Último respaldo: hoy'
                  : 'Último respaldo: hace $days día(s)';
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
