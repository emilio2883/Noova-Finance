import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';

import '../../data/models/import_record.dart';
import '../../data/providers.dart';
import '../../data/services/excel_importer.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'import_preview_screen.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

/// Excel import: pick file -> import -> log + history (US2).
/// Keep a record of every imported file so multiple sources can be tracked.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  bool _importing = false;
  ImportResult? _result;
  String? _lastFile;
  List<ImportRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final isar = await ref.read(isarProvider.future);
    final recs = await isar.importRecords.where().findAll();
    recs.sort((a, b) => b.importedAt.compareTo(a.importedAt));
    if (mounted) setState(() => _records = recs);
  }

  Future<void> _pickAndImport() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withReadStream: true,
    );
    if (picked == null || picked.files.isEmpty) return;
    final f0 = picked.files.single;
    // Prefer reading from path (more reliable than withData on Android).
    List<int>? bytes = f0.bytes;
    if (bytes == null && f0.path != null) {
      try {
        bytes = await File(f0.path!).readAsBytes();
      } catch (_) {}
    }
    if (bytes == null && f0.readStream != null) {
      final acc = <int>[];
      await for (final chunk in f0.readStream!) {
        acc.addAll(chunk);
      }
      bytes = acc;
    }
    if (bytes == null) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        final msg = Localizations.localeOf(context).languageCode == 'en'
            ? 'Could not read the file'
            : 'No se pudo leer el archivo';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.importError(msg))));
      }
      return;
    }
    final fileName = f0.name;

    setState(() {
      _importing = true;
      _result = null;
      _lastFile = fileName;
    });

    final importer = await ref.read(excelImporterProvider.future);

    ImportPreview preview;
    try {
      preview = await importer.preview(bytes, sourceName: fileName);
    } catch (e) {
      if (mounted) {
        setState(() {
          _importing = false;
          _result = ImportResult()
            ..success = false
            ..error = e.toString();
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _importing = false);
    final adjusted = await Navigator.of(context).push<ImportPreview>(
      MaterialPageRoute(builder: (_) => ImportPreviewScreen(preview: preview)),
    );
    if (adjusted == null) return;
    if (mounted) setState(() => _importing = true);

    ImportResult result;
    try {
      result = await importer.importPlan(adjusted);
    } catch (e) {
      result = ImportResult()
        ..success = false
        ..error = e.toString();
    }

    if (result.success) {
      try {
        final isar = await ref.read(isarProvider.future);
        await isar.writeTxn(() async {
          await isar.importRecords.put(ImportRecord(
            fileName: fileName,
            imported: result.imported,
            skipped: result.skippedDuplicates,
            importedAt: DateTime.now(),
          ));
        });
        final settingsRepo = await ref.read(settingsRepoProvider.future);
        final settings = await settingsRepo.get();
        settings.isImported = true;
        await settingsRepo.update(settings);
      } catch (_) {
        // A record-save failure must not block the UI or the loaded data.
      }
    }

    if (mounted) {
      setState(() {
        _importing = false;
        _result = result;
      });
      // Refresh every data view so new rows (e.g. Impuestos) show immediately.
      ref.invalidate(dashboardProvider);
      ref.invalidate(categoryRepoProvider);
      ref.invalidate(transactionRepoProvider);
      await _loadRecords();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.importTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/settings'),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/settings'),
            child: Text(l10n.settingsTitle),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.importIntroBody,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _importing ? null : _pickAndImport,
            icon: _importing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file),
            label:
                Text(_importing ? l10n.importImporting : l10n.importSelectFile),
          ),
          if (result != null) ...[
            const SizedBox(height: 20),
            if (result.success)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle,
                              color: context.app.colors.income),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(l10n.importCompleted,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(l10n.importFileLabel(_lastFile ?? '')),
                      Text(l10n.importTransactionsImported(result.imported)),
                      Text(l10n
                          .importDuplicatesSkipped(result.skippedDuplicates)),
                      if (result.unknownRows.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                            l10n.importUnknownRows(
                                result.unknownRows.join(", ")),
                            style: TextStyle(
                                color: context.app.colors.textSecondary)),
                      ],
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go('/settings'),
                          icon: const Icon(Icons.check),
                          label: Text(l10n.importBackToSettings),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.importError(result.error.toString()),
                      style: TextStyle(color: context.app.colors.expense)),
                ),
              ),
          ],
          const SizedBox(height: 24),
          Text(l10n.importHistoryTitle,
              style: TextStyle(
                  color: context.app.colors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1.5)),
          const SizedBox(height: 8),
          if (_records.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(l10n.importNoImports,
                  style: TextStyle(
                      fontSize: 12, color: context.app.colors.textSecondary)),
            )
          else
            for (final r in _records)
              Card(
                child: ListTile(
                  leading: Icon(Icons.description_outlined,
                      color: context.app.colors.primary),
                  title: Text(r.fileName, style: const TextStyle(fontSize: 14)),
                  subtitle: Text(
                    l10n.importRecordSubtitle(
                      '${r.importedAt.day}/${r.importedAt.month}/${r.importedAt.year}',
                      r.imported,
                      r.skipped,
                    ),
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: IconButton(
                    tooltip: l10n.importDeleteHistoryTooltip,
                    icon: Icon(Icons.delete_outline,
                        color: context.app.colors.expense),
                    onPressed: () async {
                      final isar = await ref.read(isarProvider.future);
                      await isar
                          .writeTxn(() => isar.importRecords.delete(r.id));
                      await _loadRecords();
                    },
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
