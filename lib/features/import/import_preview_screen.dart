import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/core/utils/money_format.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/services/excel_importer.dart';
import 'package:noova_finance/theme/app_theme.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Import ETL — Transform + Validate stage.
///
/// Shows the taxonomy detected from the workbook and lets the user edit it
/// (add / rename / delete / move / change type) BEFORE anything is written.
/// Pops with the edited [ImportPreview] when the user confirms.
class ImportPreviewScreen extends StatefulWidget {
  final ImportPreview preview;
  const ImportPreviewScreen({super.key, required this.preview});

  @override
  State<ImportPreviewScreen> createState() => _ImportPreviewScreenState();
}

class _ImportPreviewScreenState extends State<ImportPreviewScreen> {
  ImportPreview get p => widget.preview;

  int _countFor(ImportCategory c) =>
      p.movements.where((m) => m.categoryKey == c.key).length;

  String _typeLabel(BuildContext context, TransactionType t) =>
      t == TransactionType.income
          ? _tr(context, 'Ingreso', 'Income')
          : _tr(context, 'Gasto', 'Expense');

  void _toggleType(ImportCategory c) {
    setState(() {
      final next = c.type == TransactionType.income
          ? TransactionType.expense
          : TransactionType.income;
      c.type = next;
      if (c.isGroup) {
        for (final child in p.childrenOf(c.key)) {
          child.type = next;
        }
      } else if (c.parentKey != null) {
        // A subcategory cannot live under a principal of the opposite type;
        // detach it so it shows correctly (as top-level) in Categories.
        ImportCategory? parent;
        for (final x in p.categories) {
          if (x.key == c.parentKey) {
            parent = x;
            break;
          }
        }
        if (parent != null && parent.type != next) c.parentKey = null;
      }
    });
  }

  Future<String?> _promptName(String title, {String initial = ''}) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_tr(context, 'Cancelar', 'Cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: Text(_tr(context, 'Aceptar', 'OK'))),
        ],
      ),
    );
  }

  Future<void> _rename(ImportCategory c) async {
    final name =
        await _promptName(_tr(context, 'Renombrar', 'Rename'), initial: c.name);
    if (name != null && name.isNotEmpty) setState(() => c.name = name);
  }

  Future<void> _addGroup() async {
    final name = await _promptName(
        _tr(context, 'Nueva categoría principal', 'New principal category'));
    if (name == null || name.isEmpty) return;
    setState(() {
      p.categories.add(ImportCategory(
        key: 'g:new:${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        type: TransactionType.expense,
        isGroup: true,
      ));
    });
  }

  Future<void> _addLeaf() async {
    final name = await _promptName(
        _tr(context, 'Nueva subcategoría', 'New subcategory'));
    if (name == null || name.isEmpty) return;
    String parentKey = p.groups.isNotEmpty ? p.groups.first.key : '__root__';
    TransactionType type =
        p.groups.isNotEmpty ? p.groups.first.type : TransactionType.expense;
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(_tr(context, 'Ubicar subcategoría', 'Place subcategory')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: parentKey,
                decoration: InputDecoration(
                    labelText: _tr(context, 'Categoría principal', 'Parent')),
                items: [
                  DropdownMenuItem<String>(
                      value: '__root__',
                      child: Text(_tr(context, 'Sin principal', 'No parent'))),
                  for (final g in p.groups)
                    DropdownMenuItem<String>(value: g.key, child: Text(g.name)),
                ],
                onChanged: (v) => setD(() {
                  parentKey = v ?? '__root__';
                  final g = p.groups.where((x) => x.key == parentKey);
                  type = g.isNotEmpty ? g.first.type : type;
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(_tr(context, 'Cancelar', 'Cancel'))),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(_tr(context, 'Agregar', 'Add'))),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final actualParent = parentKey == '__root__' ? null : parentKey;
    setState(() {
      p.categories.add(ImportCategory(
        key:
            'l:${actualParent ?? 'root'}:new:${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        parentKey: actualParent,
        type: type,
        isGroup: false,
        importKey: name,
      ));
    });
  }

  Future<void> _move(ImportCategory c) async {
    if (!mounted) return;
    final res = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_tr(context, 'Mover', 'Move')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(_tr(context, 'Sin principal', 'No parent')),
                onTap: () => Navigator.pop(ctx, '__root__'),
              ),
              for (final g in p.groups)
                if (g.key != c.parentKey)
                  ListTile(
                    leading: Icon(
                        g.type == TransactionType.income
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: g.type == TransactionType.income
                            ? context.app.colors.income
                            : context.app.colors.expense),
                    title: Text(g.name),
                    onTap: () => Navigator.pop(ctx, g.key),
                  ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_tr(context, 'Cancelar', 'Cancel'))),
        ],
      ),
    );
    if (res == null) return;
    setState(() {
      if (res == '__root__') {
        c.parentKey = null;
      } else {
        c.parentKey = res;
        final g = p.categories.where((x) => x.key == res);
        if (g.isNotEmpty) c.type = g.first.type;
      }
    });
  }

  Widget _leafTile(ImportCategory c, {required bool indented}) {
    final type = _typeLabel(context, c.type);
    final n = _countFor(c);
    return ListTile(
      contentPadding: EdgeInsets.only(left: indented ? 36 : 16, right: 8),
      leading: Checkbox(
        value: c.include,
        onChanged: (v) => setState(() => c.include = v ?? true),
      ),
      title: Text(c.name),
      subtitle: Text('$type · $n ${_tr(context, 'mov.', 'mov.')}'),
      trailing: PopupMenuButton<String>(
        onSelected: (a) {
          switch (a) {
            case 'rename':
              _rename(c);
            case 'move':
              _move(c);
            case 'type':
              _toggleType(c);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
              value: 'rename',
              child: Text(_tr(context, 'Renombrar', 'Rename'))),
          PopupMenuItem(
              value: 'move', child: Text(_tr(context, 'Mover', 'Move'))),
          PopupMenuItem(
              value: 'type',
              child: Text(_tr(context, 'Cambiar tipo', 'Change type'))),
        ],
      ),
    );
  }

  Widget _groupCard(ImportCategory g) {
    final children = p.childrenOf(g.key);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          ListTile(
            leading: Checkbox(
              value: g.include,
              onChanged: (v) => setState(() {
                g.include = v ?? true;
                for (final child in children) {
                  child.include = g.include;
                }
              }),
            ),
            title: Text(g.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(_typeLabel(context, g.type)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: _tr(context, 'Cambiar tipo', 'Change type'),
                  icon: Icon(
                      g.type == TransactionType.income
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: g.type == TransactionType.income
                          ? context.app.colors.income
                          : context.app.colors.expense),
                  onPressed: () => _toggleType(g),
                ),
                IconButton(
                  tooltip: _tr(context, 'Renombrar', 'Rename'),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _rename(g),
                ),
              ],
            ),
          ),
          for (final c in children) _leafTile(c, indented: true),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(36, 0, 16, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                    _tr(context, 'Sin subcategorías', 'No subcategories'),
                    style: TextStyle(
                        fontSize: 12, color: context.app.colors.textSecondary)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryCard(BuildContext context) {
    final newCats = p.categories
        .where((c) => c.key.startsWith('l:') || c.key.startsWith('g:'))
        .length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.sourceName,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                '${_tr(context, 'Movimientos detectados', 'Detected movements')}: '
                '${p.movements.length}'),
            Text(
                '${_tr(context, 'Categorías/subcategorías', 'Categories/subcategories')}: '
                '${p.categories.length} (${_tr(context, 'nuevas', 'new')}: $newCats)'),
            if (p.openingBalance != Decimal.zero)
              Text('${_tr(context, 'Saldo inicial', 'Opening balance')}: '
                  '${MoneyFormat.format(p.openingBalance)}'),
          ],
        ),
      ),
    );
  }

  Widget _validationBanner(BuildContext context) {
    final included = p.includedMovements;
    final excluded = p.excludedMovements;
    final ok = included > 0;
    final color = ok ? context.app.colors.income : context.app.colors.expense;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: context.app.radii.brMd,
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ok ? Icons.verified_outlined : Icons.error_outline,
                  color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ok
                      ? _tr(
                          context,
                          'Listo para importar: $included movimientos',
                          'Ready to import: $included movements')
                      : _tr(context, 'No hay movimientos para importar',
                          'No movements to import'),
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (excluded > 0) ...[
            const SizedBox(height: 6),
            Text(
              _tr(
                  context,
                  'Se omitirán $excluded movimientos (categorías excluidas).',
                  '$excluded movements will be skipped (excluded categories).'),
              style: TextStyle(fontSize: 12, color: context.app.colors.warning),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roots = p.roots;
    return Scaffold(
      appBar: AppBar(
        title:
            Text(_tr(context, 'Vista previa de importación', 'Import preview')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          _summaryCard(context),
          const SizedBox(height: 12),
          _validationBanner(context),
          const SizedBox(height: 12),
          for (final g in p.groups) _groupCard(g),
          for (final r in roots) Card(child: _leafTile(r, indented: false)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addGroup,
                  icon: const Icon(Icons.add),
                  label: Text(_tr(context, 'Categoría', 'Category')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addLeaf,
                  icon: const Icon(Icons.add),
                  label: Text(_tr(context, 'Subcategoría', 'Subcategory')),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            onPressed: p.includedMovements > 0
                ? () => Navigator.pop(context, p)
                : null,
            icon: const Icon(Icons.check),
            label: Text(_tr(
                context,
                'Importar ${p.includedMovements} movimientos',
                'Import ${p.includedMovements} movements')),
          ),
        ),
      ),
    );
  }
}
