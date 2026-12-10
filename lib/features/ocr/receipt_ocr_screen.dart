import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/decimal_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/services/receipt_parser.dart';
import '../../features/capture/capture_providers.dart';
import '../../features/transaction/providers/transaction_provider.dart';
import '../../shared/widgets/main_nav_bar.dart';
import '../../shared/widgets/date_picker_field.dart';

class ReceiptOcrScreen extends ConsumerStatefulWidget {
  const ReceiptOcrScreen({super.key});

  @override
  ConsumerState<ReceiptOcrScreen> createState() => _ReceiptOcrScreenState();
}

class _ReceiptOcrScreenState extends ConsumerState<ReceiptOcrScreen> {
  final _picker = ImagePicker();
  final _amount = TextEditingController();
  final _merchant = TextEditingController();
  final _notes = TextEditingController();

  List<Category> _categories = const [];
  int? _categoryId;
  DateTime _date = DateTime.now();
  String? _path;
  ParsedReceipt? _parsed;
  bool _busy = false;
  String? _error;
  String? _status;
  bool _manual = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final repo = await ref.read(categoryRepoProvider.future);
    final cats = await repo.getLeaves(TransactionType.expense);
    if (!mounted) return;
    setState(() {
      _categories = cats;
      _categoryId = cats.isEmpty ? null : cats.first.id;
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _merchant.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final pic = await _picker.pickImage(
          source: source, imageQuality: 90, maxWidth: 2200);
      if (pic == null) {
        if (mounted) setState(() => _status = 'No se seleccionó ninguna imagen.');
        return;
      }
      final file = File(pic.path);
      if (!await file.exists()) {
        if (mounted) setState(() => _error = 'La imagen no quedó accesible. Intenta de nuevo.');
        return;
      }
      if (!mounted) return;
      setState(() {
        _path = pic.path;
        _busy = true;
        _error = null;
        _parsed = null;
        _status = 'Imagen lista. Leyendo el recibo…';
        _amount.clear();
        _merchant.clear();
      });
      await _processImage(pic.path);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'No se pudo abrir/procesar la imagen: $e';
        _status = null;
      });
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: false,
      );
      final path = result?.files.single.path;
      if (path == null) {
        if (mounted) setState(() => _status = 'No se seleccionó ninguna imagen.');
        return;
      }
      if (!mounted) return;
      setState(() {
        _path = path;
        _manual = false;
        _busy = true;
        _error = null;
        _parsed = null;
        _status = 'Imagen lista. Leyendo el recibo…';
      });
      await _processImage(path);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'No se pudo abrir el archivo: $e';
      });
    }
  }

  Future<void> _processImage(String path) async {
    TextRecognizer? recognizer;
    try {
      recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final input = InputImage.fromFilePath(path);
      final recognized = await recognizer
          .processImage(input)
          .timeout(const Duration(seconds: 35));
      final raw = recognized.text.trim();
      final parsed = ReceiptParser.parse(raw);
      String? suggestion;
      if (parsed.merchant != null) {
        try {
          final cat = await ref.read(merchantCategorizerProvider.future);
          final match = await cat.categorize(parsed.merchant!);
          if (match.categoryId != null) suggestion = match.categoryId.toString();
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _parsed = parsed;
        _busy = false;
        _error = null;
        _status = raw.isEmpty
            ? 'No se detectó texto. Puedes completar los datos manualmente abajo.'
            : 'Texto leído. Revisa y corrige los datos antes de guardar.';
        _amount.text = parsed.amountBps == null
            ? ''
            : DecimalUtils.fromBps(parsed.amountBps!).toDouble().toStringAsFixed(2);
        _merchant.text = parsed.merchant ?? '';
        _date = parsed.date ?? DateTime.now();
        if (suggestion != null) {
          final id = int.tryParse(suggestion);
          if (id != null && _categories.any((c) => c.id == id)) _categoryId = id;
        }
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = 'El OCR tardó demasiado. Puedes reintentar o completar manualmente.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = 'No se pudo leer el texto. Puedes completar manualmente.';
        _error = '$e';
      });
    } finally {
      try {
        await recognizer?.close();
      } catch (_) {}
    }
  }

  Future<void> _save() async {
    final amount = DecimalUtils.tryParse(_amount.text) ?? Decimal.zero;
    if (amount <= Decimal.zero) {
      _snack('Revisa el monto del recibo.');
      return;
    }
    if (_categoryId == null) {
      _snack('Selecciona una categoría.');
      return;
    }
    final name = _merchant.text.trim();
    await ref.read(transactionServiceProvider).insert(
          date: _date,
          amount: amount,
          type: TransactionType.expense,
          categoryId: _categoryId!,
          description: name.isEmpty
              ? (_notes.text.trim().isEmpty ? 'Recibo OCR' : _notes.text.trim())
              : '$name${_notes.text.trim().isEmpty ? '' : ' · ${_notes.text.trim()}'}',
        );
    if (!mounted) return;
    context.pop();
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear recibo (OCR)')),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Foto del recibo',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    'Usa una foto nítida y con buena luz. El texto se procesa en tu dispositivo; revisa los datos antes de guardar.',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('ocrCamera'),
                          onPressed: _busy ? null : () => _pick(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Tomar foto'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('ocrGallery'),
                          onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Galería'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('ocrFilePicker'),
                          onPressed: _busy ? null : _pickFile,
                          icon: const Icon(Icons.folder_open_outlined),
                          label: const Text('Elegir archivo'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextButton.icon(
                          key: const ValueKey('ocrManual'),
                          onPressed: () => setState(() => _manual = true),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Entrada manual'),
                        ),
                      ),
                    ],
                  ),
                  if (_busy) ...[
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 4),
                    Text('Leyendo el recibo…', style: TextStyle(fontSize: 11, color: c.textSecondary)),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: TextStyle(fontSize: 12, color: c.danger)),
                  ],
                  if (_path != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: context.app.radii.brSm,
                      child: Image.file(File(_path!), height: 180, fit: BoxFit.contain),
                    ),
                  ],
                  if (_status != null) ...[
                    const SizedBox(height: 8),
                    Text(_status!, style: TextStyle(fontSize: 12, color: c.primary)),
                  ],
                ],
              ),
            ),
          ),
          if (_path != null || _manual) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Datos detectados (editables)',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('ocrMerchant'),
                      controller: _merchant,
                      decoration: const InputDecoration(labelText: 'Comercio', isDense: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('ocrAmount'),
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Monto', prefixText: 'USD ', isDense: true),
                    ),
                    const SizedBox(height: 8),
                    DatePickerField(value: _date, onChanged: (d) => setState(() => _date = d)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      key: const ValueKey('ocrCategory'),
                      value: _categoryId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Categoría', isDense: true),
                      items: [
                        for (final cat in _categories)
                          DropdownMenuItem(value: cat.id, child: Text(cat.name)),
                      ],
                      onChanged: (v) => setState(() => _categoryId = v),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('ocrNotes'),
                      controller: _notes,
                      decoration: const InputDecoration(labelText: 'Notas (opcional)', isDense: true),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('ocrSave'),
                        onPressed: _save,
                        icon: const Icon(Icons.check),
                        label: const Text('Guardar gasto'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if ((_parsed?.rawText ?? '').isNotEmpty)
              ExpansionTile(
                title: Text('Texto OCR leído', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SelectableText(_parsed!.rawText,
                        style: TextStyle(fontSize: 11, color: c.textSecondary)),
                  ),
                ],
              ),
          ],
          const SizedBox(height: 8),
          Text('OCR indicativo: confirma monto, fecha, comercio y categoría antes de guardar.',
              style: TextStyle(fontSize: 11, color: c.textSecondary)),
        ],
      ),
    );
  }
}
