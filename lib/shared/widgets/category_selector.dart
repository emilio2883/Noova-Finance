import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../core/utils/i18n_lite.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/repositories/category_repo.dart';

/// Accent/case-insensitive fold for searching and sorting category names.
String _fold(String s) {
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaeeeeiiiiooooouuuunc';
  final lower = s.toLowerCase();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    buf.write(i >= 0 ? to[i] : ch);
  }
  return buf.toString();
}

int _byName(Category a, Category b) {
  if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
  final c = _fold(a.name).compareTo(_fold(b.name));
  return c != 0 ? c : a.order.compareTo(b.order);
}

class _CatData {
  final List<Category> leaves; // favorites-first, then alphabetical
  final Map<int, String> parentName; // leaf id -> parent group name
  const _CatData(this.leaves, this.parentName);
}

/// Category field that opens a **searchable** picker sheet. Favorites are
/// pinned first, then alphabetical; each row shows its parent group
/// ("Grupo › Sub") and a "Recents" shortcut plus a star to toggle favorite.
/// `getActive(type)` already returns favorites-first-then-alphabetical.
///
/// The loaded data is **cached** (stateful) so frequent parent rebuilds — e.g.
/// typing in a sibling description/amount field — do NOT re-query the DB or
/// flash the loading bar on every keystroke (spec 042, fixes screen "shake").
class CategorySelector extends ConsumerStatefulWidget {
  final TransactionType type;
  final int? selectedId;

  /// When true (default) and nothing is selected, the first category is
  /// auto-selected as a convenience. Set false to keep the picker truly empty
  /// (used after "Guardar y otro" so a saved form does not re-register as a
  /// dirty draft — spec 004 FR-008).
  final bool autoSelectFirst;
  final ValueChanged<int> onChanged;

  const CategorySelector({
    super.key,
    required this.type,
    this.selectedId,
    this.autoSelectFirst = true,
    required this.onChanged,
  });

  @override
  ConsumerState<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends ConsumerState<CategorySelector> {
  Future<_CatData>? _future;
  CategoryRepository? _repo;
  bool _autoSelected = false;

  Future<_CatData> _load(CategoryRepository repo) async {
    final leaves = await repo.getActive(widget.type);
    final parentName = <int, String>{};
    try {
      final all = await repo.getAll();
      final nameById = {for (final c in all) c.id: c.name};
      for (final c in leaves) {
        final p = c.parentId;
        if (p != null && nameById[p] != null) parentName[c.id] = nameById[p]!;
      }
    } catch (_) {}
    return _CatData(leaves, parentName);
  }

  Future<void> _createCategory(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Nueva categoría', 'New category')),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: tr(context, 'Nombre', 'Name')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr(context, 'Cancelar', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(tr(context, 'Crear', 'Create')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !context.mounted) return;
    final repo = await ref.read(categoryRepoProvider.future);
    final id = await repo.insert(Category(name: name, type: widget.type));
    ref.invalidate(categoryRepoProvider);
    widget.onChanged(id);
  }

  String _label(Category? c, Map<int, String> parents) {
    if (c == null) return '';
    final p = parents[c.id];
    return (p == null || p.isEmpty) ? c.name : '$p › ${c.name}';
  }

  /// Loading placeholder with the SAME height as the real field, so switching
  /// type (Gasto/Ingreso) does not collapse the selector to a 2px bar and make
  /// the whole sheet jump ("temblor").
  Widget _loadingField(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: tr(context, 'Categoría', 'Category'),
        suffixIcon: const Icon(Icons.arrow_drop_down),
      ),
      child: Text(
        l10n.categoryHint,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant CategorySelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type && _repo != null) {
      _autoSelected = false;
      _future = _load(_repo!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repoAsync = ref.watch(categoryRepoProvider);
    return repoAsync.when(
      loading: () => _loadingField(context),
      error: (_, __) => const SizedBox.shrink(),
      data: (repo) {
        if (!identical(repo, _repo)) {
          _repo = repo;
          _future = _load(repo);
        }
        return FutureBuilder<_CatData>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return _loadingField(context);
            }
            final data = snap.data;
            final leaves = data?.leaves ?? const <Category>[];
            if (leaves.isEmpty) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.categoryEmpty,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('categoryCreate'),
                    onPressed: () => _createCategory(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(
                      tr(context, 'Crear categoría', 'Create category'),
                    ),
                  ),
                ],
              );
            }
            if (widget.autoSelectFirst &&
                widget.selectedId == null &&
                !_autoSelected) {
              _autoSelected = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) widget.onChanged(leaves.first.id);
              });
            }
            Category? selected;
            for (final c in leaves) {
              if (c.id == widget.selectedId) {
                selected = c;
                break;
              }
            }
            final showHint = selected == null;
            return InkWell(
              key: const ValueKey('categorySelectorField'),
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                final picked = await showModalBottomSheet<int>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  builder: (_) => _CategoryPickerSheet(
                    data: data!,
                    selectedId: widget.selectedId,
                  ),
                );
                if (picked != null) widget.onChanged(picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: tr(context, 'Categoría', 'Category'),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                child: Text(
                  showHint
                      ? l10n.categoryHint
                      : _label(selected, data!.parentName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: showHint
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : null,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _CategoryPickerSheet extends ConsumerStatefulWidget {
  final _CatData data;
  final int? selectedId;
  const _CategoryPickerSheet({required this.data, required this.selectedId});

  @override
  ConsumerState<_CategoryPickerSheet> createState() =>
      _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<_CategoryPickerSheet> {
  late final List<Category> _leaves = List<Category>.from(widget.data.leaves);
  final TextEditingController _search = TextEditingController();
  String _q = '';
  List<Category> _recents = const [];

  @override
  void initState() {
    super.initState();
    _loadRecents();
  }

  Future<void> _loadRecents() async {
    try {
      final txRepo = await ref.read(transactionRepoProvider.future);
      final recent = await txRepo.getRecent(limit: 40);
      final leafById = {for (final c in widget.data.leaves) c.id: c};
      final seen = <int>{};
      final out = <Category>[];
      for (final t in recent) {
        final cat = leafById[t.categoryId];
        if (cat != null && seen.add(cat.id)) {
          out.add(cat);
          if (out.length >= 5) break;
        }
      }
      if (mounted) setState(() => _recents = out);
    } catch (_) {}
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(Category cat) async {
    setState(() {
      cat.isFavorite = !cat.isFavorite;
      _leaves.sort(_byName);
    });
    try {
      final repo = await ref.read(categoryRepoProvider.future);
      await repo.update(cat);
      ref.invalidate(categoryRepoProvider);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final q = _fold(_q.trim());
    final filtered = _leaves.where((cat) {
      if (q.isEmpty) return true;
      final parent = widget.data.parentName[cat.id] ?? '';
      return _fold(cat.name).contains(q) || _fold(parent).contains(q);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr(context, 'Elegir categoría', 'Choose category'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  key: const ValueKey('catPickerSearch'),
                  controller: _search,
                  autofocus: true,
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: tr(
                      context,
                      'Buscar categoría…',
                      'Search category…',
                    ),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _q.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              setState(() => _q = '');
                            },
                          ),
                  ),
                ),
              ),
              if (q.isEmpty && _recents.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tr(context, 'Recientes', 'Recent'),
                      style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final r in _recents)
                        ActionChip(
                          key: ValueKey('catRecent_${r.id}'),
                          label: Text(r.name),
                          onPressed: () => Navigator.pop(context, r.id),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 6),
              const Divider(height: 1),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            tr(context, 'Sin resultados', 'No results'),
                            style: TextStyle(color: c.onSurfaceVariant),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final cat = filtered[i];
                          final parent = widget.data.parentName[cat.id];
                          final isSel = cat.id == widget.selectedId;
                          return ListTile(
                            key: ValueKey('catRow_${cat.id}'),
                            leading: IconButton(
                              key: ValueKey('catStar_${cat.id}'),
                              tooltip: cat.isFavorite
                                  ? tr(
                                      context,
                                      'Quitar de favoritas',
                                      'Remove from favorites',
                                    )
                                  : tr(
                                      context,
                                      'Marcar favorita',
                                      'Mark favorite',
                                    ),
                              icon: Icon(
                                cat.isFavorite ? Icons.star : Icons.star_border,
                                color: cat.isFavorite
                                    ? Colors.amber
                                    : c.onSurfaceVariant,
                              ),
                              onPressed: () => _toggleFavorite(cat),
                            ),
                            title: Text(cat.name),
                            subtitle: (parent == null || parent.isEmpty)
                                ? null
                                : Text(parent),
                            trailing: isSel
                                ? Icon(Icons.check, color: c.primary)
                                : null,
                            onTap: () => Navigator.pop(context, cat.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
