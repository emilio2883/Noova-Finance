import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:decimal/decimal.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/decimal_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/services/qr_invoice_parser.dart';
import '../../features/transaction/providers/transaction_provider.dart';
import '../../shared/widgets/date_picker_field.dart';
import '../../shared/widgets/main_nav_bar.dart';

class QrInvoiceScreen extends ConsumerStatefulWidget {
  const QrInvoiceScreen({super.key});

  @override
  ConsumerState<QrInvoiceScreen> createState() => _QrInvoiceScreenState();
}

class _QrInvoiceScreenState extends ConsumerState<QrInvoiceScreen> {
  final _raw = TextEditingController();
  final _amount = TextEditingController();
  final _merchant = TextEditingController();
  final _notes = TextEditingController();
  List<Category> _categories = const [];
  int? _categoryId;
  DateTime _date = DateTime.now();
  String? _cufe;
  bool _deductible = true;
  bool _scanning = true;
  bool _handled = false;
  String? _status;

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
    _raw.dispose();
    _amount.dispose();
    _merchant.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _apply(String raw) {
    if (_handled) return;
    final parsed = QrInvoiceParser.parse(raw);
    if (!mounted) return;
    setState(() {
      _handled = true;
      _cufe = parsed.cufe;
      _raw.text = raw;
      _merchant.text = parsed.merchant ?? '';
      _amount.text = parsed.amountBps == null
          ? ''
          : DecimalUtils.fromBps(parsed.amountBps!).toDouble().toStringAsFixed(2);
      _date = parsed.date ?? DateTime.now();
      _status = parsed.hasCufe
          ? 'CUFE detectado. Revisa monto, fecha y categoría.'
          : 'QR leído, pero no se detectó CUFE. Puedes completar los datos manualmente.';
    });
  }

  void _pasteParse() {
    final raw = _raw.text.trim();
    if (raw.isEmpty) {
      setState(() => _status = 'Pega primero el contenido del QR.');
      return;
    }
    _handled = false;
    _apply(raw);
  }

  Future<void> _save() async {
    final amount = DecimalUtils.tryParse(_amount.text) ?? Decimal.zero;
    if (amount <= Decimal.zero) {
      _snack('Revisa el monto de la factura.');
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
              ? (_notes.text.trim().isEmpty ? 'Factura electrónica' : _notes.text.trim())
              : '$name${_notes.text.trim().isEmpty ? '' : ' · ${_notes.text.trim()}'}',
          isTaxDeductible: _deductible,
          cufe: _cufe,
          taxDocumentType: _deductible ? 'Factura electrónica (CUFE)' : null,
        );
    if (!mounted) return;
    context.pop();
  }

  void _snack(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('QR / CUFE · Factura deducible')),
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
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Escanear QR de factura DGI',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      IconButton(
                        tooltip: _scanning ? 'Pausar cámara' : 'Activar cámara',
                        icon: Icon(_scanning ? Icons.pause_circle_outline : Icons.qr_code_scanner),
                        onPressed: () => setState(() => _scanning = !_scanning),
                      ),
                    ],
                  ),
                  Text('Escanea el QR del CUFE o pega el texto/URL del QR si la cámara no está disponible.',
                      style: TextStyle(fontSize: 12, color: c.textSecondary)),
                  const SizedBox(height: 8),
                  if (_scanning)
                    ClipRRect(
                      borderRadius: context.app.radii.brMd,
                      child: SizedBox(
                        height: 220,
                        child: MobileScanner(
                          onDetect: (capture) {
                            for (final b in capture.barcodes) {
                              final raw = b.rawValue;
                              if (raw != null && raw.trim().isNotEmpty) {
                                _apply(raw);
                                break;
                              }
                            }
                          },
                          errorBuilder: (context, error, child) => Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text('Cámara no disponible: usa el pegado manual.',
                                  style: TextStyle(color: c.warning, fontSize: 12)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_status != null) ...[
                    const SizedBox(height: 8),
                    Text(_status!, style: TextStyle(fontSize: 12, color: c.primary)),
                  ],
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Contenido del QR (alternativa manual)',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    key: const ValueKey('qrRaw'),
                    controller: _raw,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                        hintText: 'Pega aquí la URL/texto del QR', isDense: true),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    key: const ValueKey('qrParse'),
                    onPressed: _pasteParse,
                    icon: const Icon(Icons.qr_code_2, size: 18),
                    label: const Text('Procesar texto QR'),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Datos de la factura', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('qrMerchant'),
                    controller: _merchant,
                    decoration: const InputDecoration(labelText: 'Comercio / emisor', isDense: true),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('qrAmount'),
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Monto', prefixText: 'USD ', isDense: true),
                  ),
                  const SizedBox(height: 8),
                  if (_cufe != null)
                    SelectableText('CUFE: $_cufe',
                        style: TextStyle(fontSize: 11, color: c.textSecondary)),
                  const SizedBox(height: 8),
                  DatePickerField(value: _date, onChanged: (d) => setState(() => _date = d)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    key: const ValueKey('qrCategory'),
                    value: _categoryId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Categoría', isDense: true),
                    items: [
                      for (final cat in _categories)
                        DropdownMenuItem(value: cat.id, child: Text(cat.name)),
                    ],
                    onChanged: (v) => setState(() => _categoryId = v),
                  ),
                  const SizedBox(height: 4),
                  CheckboxListTile(
                    key: const ValueKey('qrDeductible'),
                    contentPadding: EdgeInsets.zero,
                    value: _deductible,
                    onChanged: (v) => setState(() => _deductible = v ?? true),
                    title: const Text('Marcar como gasto deducible', style: TextStyle(fontSize: 13)),
                    subtitle: Text('Guarda CUFE y tipo de documento para tu declaración.',
                        style: TextStyle(fontSize: 11, color: c.textSecondary)),
                  ),
                  TextField(
                    key: const ValueKey('qrNotes'),
                    controller: _notes,
                    decoration: const InputDecoration(labelText: 'Notas (opcional)', isDense: true),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('qrSave'),
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: const Text('Guardar gasto deducible'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text('El QR identifica el documento (CUFE); el monto/fecha pueden requerir revisión. No es asesoría fiscal.',
              style: TextStyle(fontSize: 11, color: c.textSecondary)),
        ],
      ),
    );
  }
}
