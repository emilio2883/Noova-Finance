import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../core/utils/i18n_lite.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dropdown to pick a category, filtered by transaction type.
class CategorySelector extends ConsumerWidget {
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

  /// P0 fix: a brand-new account could have zero categories, leaving the form
  /// unusable (Save disabled with no explanation). Offer inline creation.
  Future<void> _createCategory(BuildContext context, WidgetRef ref) async {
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
    final id = await repo.insert(Category(name: name, type: type));
    ref.invalidate(categoryRepoProvider);
    onChanged(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(categoryRepoProvider);

    return categoriesAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text(l10n.categoryError('$e')),
      data: (repo) => FutureBuilder<List<Category>>(
        future: repo.getActive(type),
        builder: (context, snapshot) {
          final categories = snapshot.data ?? [];
          if (categories.isEmpty) {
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
                  onPressed: () => _createCategory(context, ref),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(tr(context, 'Crear categoría', 'Create category')),
                ),
              ],
            );
          }
          // Auto-select first if none selected
          if (autoSelectFirst && selectedId == null && categories.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              onChanged(categories.first.id);
            });
          }
          return DropdownButtonFormField<int>(
            isExpanded: true,
            value:
                categories.any((c) => c.id == selectedId) ? selectedId : null,
            hint: Text(l10n.categoryHint),
            dropdownColor: Theme.of(context).colorScheme.surface,
            items: categories
                .map((c) => DropdownMenuItem(
                      value: c.id,
                      child: Row(children: [
                        if (c.isFavorite)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child:
                                Icon(Icons.star, color: Colors.amber, size: 16),
                          ),
                        Flexible(child: Text(c.name)),
                      ]),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          );
        },
      ),
    );
  }
}
