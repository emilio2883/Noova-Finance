import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';
import 'package:noova_finance/theme/app_theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Category management with a 2-level tree (principal -> subcategory).
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  Future<List<Category>> _principals() async {
    final repo = await ref.read(categoryRepoProvider.future);
    final exp = await repo.getTopLevel(TransactionType.expense);
    final inc = await repo.getTopLevel(TransactionType.income);
    return [...inc, ...exp];
  }

  Future<List<Category>> _children(int id) async {
    final repo = await ref.read(categoryRepoProvider.future);
    return repo.getChildren(id);
  }

  Future<void> _addCategory() async {
    final l10n = AppLocalizations.of(context);
    final repo = await ref.read(categoryRepoProvider.future);
    final principals = await _principals();

    final nameCtrl = TextEditingController();
    TransactionType type = TransactionType.expense;
    var isGroup = false;
    var isVariable = true;
    int? parentId;

    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final possibleParents =
              principals.where((p) => p.isGroup && p.type == type).toList();
          return AlertDialog(
            title: Text(l10n.categoriesNewTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    decoration: InputDecoration(labelText: l10n.commonName),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<TransactionType>(
                    segments: [
                      ButtonSegment(
                          value: TransactionType.expense,
                          label: Text(l10n.commonExpense)),
                      ButtonSegment(
                          value: TransactionType.income,
                          label: Text(l10n.commonIncome)),
                    ],
                    selected: {type},
                    onSelectionChanged: (s) => setDialogState(() {
                      type = s.first;
                      parentId = null;
                    }),
                  ),
                  CheckboxListTile(
                    title: Text(l10n.categoriesIsGroup),
                    subtitle: Text(l10n.categoriesIsGroupSub),
                    value: isGroup,
                    onChanged: (v) => setDialogState(() {
                      isGroup = v ?? false;
                      parentId = null;
                    }),
                  ),
                  if (!isGroup)
                    DropdownButtonFormField<int?>(
                      value: parentId,
                      decoration: InputDecoration(
                          labelText: l10n.categoriesParentLabel),
                      items: [
                        DropdownMenuItem<int?>(
                            value: null, child: Text(l10n.categoriesNoParent)),
                        for (final p in possibleParents)
                          DropdownMenuItem<int?>(
                              value: p.id, child: Text(p.name)),
                      ],
                      onChanged: (v) => setDialogState(() => parentId = v),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.commonCreate),
              ),
            ],
          );
        },
      ),
    );

    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      final all = await repo.getAll();
      await repo.insert(Category(
        name: nameCtrl.text.trim(),
        type: type,
        isGroup: isGroup,
        isVariable: isVariable,
        parentId: parentId,
        order: all.length + 1,
      ));
      setState(() {});
    }
  }

  Future<void> _rename(Category c) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: c.name);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.categoriesRename),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (res != null && res.trim().isNotEmpty) {
      final repo = await ref.read(categoryRepoProvider.future);
      c.name = res.trim();
      await repo.update(c);
      setState(() {});
    }
  }

  Future<void> _move(Category c) async {
    final l10n = AppLocalizations.of(context);
    final repo = await ref.read(categoryRepoProvider.future);
    final principals =
        (await _principals()).where((p) => p.isGroup && p.id != c.id).toList();
    if (!mounted) return;
    final res = await showDialog<int?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.categoriesMoveTitle(c.name)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(l10n.categoriesNoParentTop),
                onTap: () => Navigator.pop(ctx, -1),
              ),
              for (final p in principals)
                ListTile(
                  leading: Icon(
                      p.type == TransactionType.income
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: p.type == TransactionType.income
                          ? context.app.colors.income
                          : context.app.colors.expense),
                  title: Text(p.name),
                  subtitle: Text(_tr(
                      context,
                      p.type == TransactionType.income ? 'Ingreso' : 'Gasto',
                      p.type == TransactionType.income ? 'Income' : 'Expense')),
                  onTap: () => Navigator.pop(ctx, p.id),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel)),
        ],
      ),
    );
    if (res != null) {
      if (res == -1) {
        await repo.setParent(c, null);
      } else {
        final parent = principals.firstWhere((p) => p.id == res);
        if (parent.type != c.type) {
          await repo.changeType(c, parent.type, parentId: parent.id);
        } else {
          await repo.setParent(c, parent.id);
        }
      }
      ref.invalidate(dashboardProvider);
      setState(() {});
    }
  }

  Future<void> _changeType(Category c) async {
    final l10n = AppLocalizations.of(context);
    var type = c.type == TransactionType.income
        ? TransactionType.expense
        : TransactionType.income;
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(_tr(context, 'Cambiar tipo', 'Change type')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment(
                      value: TransactionType.expense,
                      label: Text(l10n.commonExpense)),
                  ButtonSegment(
                      value: TransactionType.income,
                      label: Text(l10n.commonIncome)),
                ],
                selected: {type},
                onSelectionChanged: (s) => setDialogState(() => type = s.first),
              ),
              const SizedBox(height: 12),
              Text(
                  _tr(
                      context,
                      'Se actualizarán también sus movimientos en todas las quincenas, meses y años.',
                      'Its movements across all fortnights, months and years will also be updated.'),
                  style: const TextStyle(fontSize: 12)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.commonCancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.commonSave)),
          ],
        ),
      ),
    );
    if (res == true) {
      final repo = await ref.read(categoryRepoProvider.future);
      await repo.changeType(c, type, parentId: null);
      ref.invalidate(dashboardProvider);
      setState(() {});
    }
  }

  Future<void> _delete(Category c) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.categoriesDeleteTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.categoriesDeleteConfirm(c.name)),
            const SizedBox(height: 8),
            Text(
                _tr(
                    context,
                    'También se eliminarán sus movimientos en todas las quincenas, meses y años.',
                    'Its movements across all fortnights, months and years will also be deleted.'),
                style:
                    TextStyle(fontSize: 12, color: context.app.colors.expense)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: context.app.colors.expense),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok == true) {
      final repo = await ref.read(categoryRepoProvider.future);
      await repo.deleteCascade(c.id);
      ref.invalidate(dashboardProvider);
      setState(() {});
    }
  }

  Widget _menu(Category c, {required bool isChild}) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      onSelected: (a) async {
        switch (a) {
          case 'rename':
            await _rename(c);
          case 'move':
            await _move(c);
          case 'type':
            await _changeType(c);
          case 'hide':
            final repo = await ref.read(categoryRepoProvider.future);
            if (c.isActive) {
              await repo.hide(c);
            } else {
              c.isActive = true;
              await repo.update(c);
            }
            setState(() {});
          case 'fav':
            final repo = await ref.read(categoryRepoProvider.future);
            c.isFavorite = !c.isFavorite;
            await repo.update(c);
            setState(() {});
          case 'delete':
            await _delete(c);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text(l10n.categoriesRename)),
        if (!c.isGroup)
          PopupMenuItem(value: 'move', child: Text(l10n.categoriesMoveTo)),
        if (!c.isGroup)
          PopupMenuItem(
              value: 'type',
              child: Text(_tr(context, 'Cambiar tipo', 'Change type'))),
        PopupMenuItem(
            value: 'hide',
            child:
                Text(c.isActive ? l10n.categoriesHide : l10n.categoriesShow)),
        PopupMenuItem(
            value: 'fav',
            child: Text(c.isFavorite
                ? l10n.categoriesUnfavorite
                : l10n.categoriesFavorite)),
        PopupMenuItem(value: 'delete', child: Text(l10n.commonDelete)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCategory,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Category>>(
        future: _principals(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final principals = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              for (final p in principals)
                if (p.isGroup)
                  FutureBuilder<List<Category>>(
                    future: _children(p.id),
                    builder: (context, cs) {
                      final children = cs.data ?? [];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        child: ExpansionTile(
                          leading: Icon(
                            p.type == TransactionType.income
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: p.type == TransactionType.income
                                ? context.app.colors.income
                                : context.app.colors.expense,
                          ),
                          title: Row(children: [
                            if (p.isFavorite)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.star,
                                    color: Colors.amber, size: 16),
                              ),
                            Flexible(
                              child: Text(p.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: p.isActive
                                          ? null
                                          : context.app.colors.textSecondary)),
                            ),
                          ]),
                          subtitle: Text(
                              l10n.categoriesSubcount(children.length),
                              style: const TextStyle(fontSize: 11)),
                          trailing: _menu(p, isChild: false),
                          children: [
                            for (final c in children)
                              ListTile(
                                contentPadding:
                                    const EdgeInsets.only(left: 40, right: 8),
                                title: Row(children: [
                                  if (c.isFavorite)
                                    const Padding(
                                      padding: EdgeInsets.only(right: 4),
                                      child: Icon(Icons.star,
                                          color: Colors.amber, size: 15),
                                    ),
                                  Flexible(
                                    child: Text(c.name,
                                        style: TextStyle(
                                            color: c.isActive
                                                ? null
                                                : context
                                                    .app.colors.textSecondary)),
                                  ),
                                ]),
                                subtitle: Text(
                                    c.isVariable
                                        ? l10n.categoriesVariable
                                        : l10n.categoriesFixed,
                                    style: const TextStyle(fontSize: 11)),
                                trailing: _menu(c, isChild: true),
                              ),
                            if (children.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(l10n.categoriesEmptySub,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            context.app.colors.textSecondary)),
                              ),
                          ],
                        ),
                      );
                    },
                  )
                else
                  Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ListTile(
                      leading: Icon(
                        p.type == TransactionType.income
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: p.type == TransactionType.income
                            ? context.app.colors.income
                            : context.app.colors.expense,
                      ),
                      title: Row(children: [
                        if (p.isFavorite)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child:
                                Icon(Icons.star, color: Colors.amber, size: 16),
                          ),
                        Flexible(child: Text(p.name)),
                      ]),
                      subtitle: Text(
                          p.isVariable
                              ? l10n.categoriesVariable
                              : l10n.categoriesFixed,
                          style: const TextStyle(fontSize: 11)),
                      trailing: _menu(p, isChild: false),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
