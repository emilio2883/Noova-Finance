import 'package:isar_community/isar.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../seed/default_categories.dart';

/// CRUD + hierarchical seed for categories.
class CategoryRepository {
  final Isar _isar;
  CategoryRepository(this._isar);

  /// Idempotent seed of the Y26 hierarchy. Reuses existing categories by
  /// importKey/name so transaction foreign keys survive an upgrade.
  Future<void> seedDefaults() async {
    await _isar.writeTxn(() async {
      // 1. Parents (groups) first, so children can reference their ids.
      final parentIds = <String, int>{};
      for (final d in DefaultCategories.defs.where((d) => d.isGroup)) {
        Category? existing = await _isar.categorys
            .filter()
            .nameEqualTo(d.name)
            .and()
            .isGroupEqualTo(true)
            .findFirst();
        existing ??= await _isar.categorys
            .filter()
            .nameEqualTo(d.name)
            .findFirst();
        final cat = existing ?? Category(name: d.name, type: d.type);
        cat
          ..name = d.name
          ..type = d.type
          ..isGroup = true
          ..isActive = true
          ..isVariable = false
          ..order = d.order
          ..importKey = null
          ..parentId = null;
        parentIds[d.name] = await _isar.categorys.put(cat);
      }

      // 2. Leaves
      final knownImportKeys = <String>{};
      for (final d in DefaultCategories.defs.where((d) => !d.isGroup)) {
        if (d.importKey != null) knownImportKeys.add(d.importKey!);
        Category? existing;
        if (d.importKey != null) {
          existing = await _isar.categorys
              .filter()
              .importKeyEqualTo(d.importKey!)
              .findFirst();
        }
        existing ??= await _isar.categorys
            .filter()
            .nameEqualTo(d.name)
            .findFirst();
        final cat = existing ?? Category(name: d.name, type: d.type);
        cat
          ..name = d.name
          ..type = d.type
          ..isGroup = false
          ..isVariable = d.isVariable
          ..isRecurring = d.isRecurring
          ..isActive = true
          ..order = d.order
          ..importKey = d.importKey
          ..parentId = d.parent != null ? parentIds[d.parent!] : null;
        await _isar.categorys.put(cat);
      }

      // 3. Deactivate legacy categories not part of the new tree
      final parentNames = DefaultCategories.defs
          .where((d) => d.isGroup)
          .map((d) => d.name)
          .toSet();
      final all = await _isar.categorys.where().findAll();
      for (final c in all) {
        if (c.isGroup) {
          if (!parentNames.contains(c.name) && c.isActive) {
            c.isActive = false;
            await _isar.categorys.put(c);
          }
          continue;
        }
        if (c.importKey == null || !knownImportKeys.contains(c.importKey)) {
          if (c.isActive) {
            c.isActive = false;
            await _isar.categorys.put(c);
          }
        }
      }
    });
  }

  /// Generic starter tree for a brand-new "start from scratch" account.
  /// Deliberately NOT the Y26 personal hierarchy (which includes private
  /// names/payees); that one is only seeded when the user chooses to import.
  Future<void> seedGeneric({bool english = false}) async {
    final spec = english
        ? <({String name, TransactionType type, List<String> children})>[
            (
              name: 'Income',
              type: TransactionType.income,
              children: ['Salary', 'Other income'],
            ),
            (
              name: 'Food',
              type: TransactionType.expense,
              children: ['Groceries', 'Dining'],
            ),
            (
              name: 'Transport',
              type: TransactionType.expense,
              children: ['Fuel', 'Public transport'],
            ),
            (
              name: 'Home',
              type: TransactionType.expense,
              children: ['Rent', 'Utilities'],
            ),
            (
              name: 'Health',
              type: TransactionType.expense,
              children: ['Pharmacy', 'Doctor'],
            ),
            (
              name: 'Leisure',
              type: TransactionType.expense,
              children: ['Entertainment', 'Travel'],
            ),
            (
              name: 'Other',
              type: TransactionType.expense,
              children: ['General expenses'],
            ),
          ]
        : <({String name, TransactionType type, List<String> children})>[
            (
              name: 'Ingresos',
              type: TransactionType.income,
              children: ['Salario', 'Otros ingresos'],
            ),
            (
              name: 'Alimentos',
              type: TransactionType.expense,
              children: ['Supermercado', 'Restaurante'],
            ),
            (
              name: 'Transporte',
              type: TransactionType.expense,
              children: ['Gasolina', 'Transporte público'],
            ),
            (
              name: 'Hogar',
              type: TransactionType.expense,
              children: ['Alquiler', 'Servicios'],
            ),
            (
              name: 'Salud',
              type: TransactionType.expense,
              children: ['Farmacia', 'Médico'],
            ),
            (
              name: 'Ocio',
              type: TransactionType.expense,
              children: ['Entretenimiento', 'Viajes'],
            ),
            (
              name: 'Otros',
              type: TransactionType.expense,
              children: ['Gastos generales'],
            ),
          ];
    await _isar.writeTxn(() async {
      var order = 1;
      for (final g in spec) {
        Category? parent = await _isar.categorys
            .filter()
            .nameEqualTo(g.name)
            .and()
            .isGroupEqualTo(true)
            .findFirst();
        parent ??= Category(name: g.name, type: g.type);
        parent
          ..name = g.name
          ..type = g.type
          ..isGroup = true
          ..isActive = true
          ..isVariable = false
          ..order = order
          ..parentId = null;
        final parentId = await _isar.categorys.put(parent);
        var childOrder = order * 100;
        for (final childName in g.children) {
          Category? child = await _isar.categorys
              .filter()
              .nameEqualTo(childName)
              .and()
              .parentIdEqualTo(parentId)
              .findFirst();
          child ??= Category(name: childName, type: g.type);
          child
            ..name = childName
            ..type = g.type
            ..isGroup = false
            ..isVariable = true
            ..isActive = true
            ..order = childOrder++
            ..parentId = parentId;
          await _isar.categorys.put(child);
        }
        order++;
      }
    });
  }

  /// All categories, ordered.
  Future<List<Category>> getAll() =>
      _isar.categorys.where().sortByOrder().findAll();

  /// Favorites first, then alphabetical (accent/case-insensitive) so pickers
  /// are easy to scan; `order` only breaks ties with identical names.
  static String _foldName(String s) {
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

  void _sortFavFirst(List<Category> list) {
    list.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      final c = _foldName(a.name).compareTo(_foldName(b.name));
      if (c != 0) return c;
      return a.order.compareTo(b.order);
    });
  }

  /// Top-level categories (principal groups + standalone), by type.
  Future<List<Category>> getTopLevel(TransactionType type) async {
    final list = await _isar.categorys
        .filter()
        .typeEqualTo(type)
        .and()
        .parentIdIsNull()
        .and()
        .isActiveEqualTo(true)
        .findAll();
    _sortFavFirst(list);
    return list;
  }

  /// Children of a principal category.
  Future<List<Category>> getChildren(int parentId) => _isar.categorys
      .filter()
      .parentIdEqualTo(parentId)
      .sortByOrder()
      .findAll();

  /// Ensures a principal "Prestamo(s)" expense group exists and returns the
  /// subcategory named after [loanName] under it (creating either if missing).
  ///
  /// Loans are modeled as subcategories of the loan group so reports
  /// ("Gastos por Categorías" / "Consumo") can group every loan payment.
  Future<Category> ensureLoanSubcategory(String loanName) async {
    final all = await getAll();
    final groups = all
        .where(
          (c) =>
              c.isGroup &&
              c.parentId == null &&
              c.isActive &&
              c.type == TransactionType.expense,
        )
        .toList();

    Category? group;
    const preferred = ['Prestamo', 'Préstamo', 'Prestamos', 'Préstamos'];
    for (final name in preferred) {
      for (final c in groups) {
        if (_foldName(c.name) == _foldName(name)) {
          group = c;
          break;
        }
      }
      if (group != null) break;
    }
    if (group == null) {
      for (final c in groups) {
        if (_foldName(c.name).contains('prestamo')) {
          group = c;
          break;
        }
      }
    }
    if (group == null) {
      final maxOrder = all
          .where((c) => c.parentId == null)
          .fold<int>(0, (m, c) => c.order > m ? c.order : m);
      group =
          Category(
              name: 'Prestamo',
              type: TransactionType.expense,
              order: maxOrder + 1,
            )
            ..isGroup = true
            ..isVariable = false
            ..isRecurring = false
            ..isActive = true;
      group.id = await insert(group);
    }

    final target = loanName.trim().isEmpty
        ? 'Pago de préstamo'
        : loanName.trim();
    final children = await getChildren(group.id);
    for (final ch in children) {
      if (_foldName(ch.name) == _foldName(target)) return ch;
    }
    final sub =
        Category(
            name: target,
            type: TransactionType.expense,
            parentId: group.id,
            order: children.length,
          )
          ..isGroup = false
          ..isVariable = false
          ..isRecurring = true
          ..isActive = true;
    sub.id = await insert(sub);
    return sub;
  }

  /// Active LEAF categories of a type (for the transaction selector).
  /// Excludes principal groups so transactions attach to subcategories.
  Future<List<Category>> getLeaves(TransactionType type) async {
    final all = await _isar.categorys
        .filter()
        .typeEqualTo(type)
        .and()
        .isActiveEqualTo(true)
        .findAll();
    final leaves = all.where((c) => !c.isGroup).toList();
    _sortFavFirst(leaves);
    return leaves;
  }

  /// Kept for backward compatibility: active non-group categories of a type.
  Future<List<Category>> getActive(TransactionType type) => getLeaves(type);

  Future<Category?> getById(int id) => _isar.categorys.get(id);

  Future<Category?> getByImportKey(String key) =>
      _isar.categorys.filter().importKeyEqualTo(key).findFirst();

  /// Ids of [categoryId] plus all its direct children (2-level tree).
  Future<List<int>> getSelfAndDescendantIds(int categoryId) async {
    final children = await getChildren(categoryId);
    return [categoryId, ...children.map((c) => c.id)];
  }

  Future<int> insert(Category c) =>
      _isar.writeTxn(() => _isar.categorys.put(c));

  Future<void> update(Category c) =>
      _isar.writeTxn(() => _isar.categorys.put(c));

  /// Move a subcategory under a different principal (or to top-level).
  Future<void> setParent(Category c, int? parentId) async {
    c.parentId = parentId;
    await _isar.writeTxn(() => _isar.categorys.put(c));
  }

  /// Move a category (and its children, if any) to [newType], optionally
  /// re-parenting it. Also migrates ALL transactions of the affected
  /// categories to the new type — so the change applies to every period
  /// (quincenas, meses y años).
  Future<void> changeType(
    Category c,
    TransactionType newType, {
    int? parentId,
  }) async {
    final ids = await getSelfAndDescendantIds(c.id);
    await _isar.writeTxn(() async {
      final cats = <Category>[];
      for (final id in ids) {
        final cat = await _isar.categorys.get(id);
        if (cat == null) continue;
        cat.type = newType;
        if (cat.id == c.id) cat.parentId = parentId;
        cats.add(cat);
      }
      await _isar.categorys.putAll(cats);

      final allTxns = await _isar.transactions.where().findAll();
      final affected = allTxns
          .where((t) => ids.contains(t.categoryId))
          .toList();
      for (final t in affected) {
        t.type = newType;
      }
      if (affected.isNotEmpty) await _isar.transactions.putAll(affected);
    });
  }

  /// Delete a category plus its children and ALL their transactions across
  /// every period. Returns the number of deleted transactions.
  Future<int> deleteCascade(int id) async {
    final ids = await getSelfAndDescendantIds(id);
    var deletedTxns = 0;
    await _isar.writeTxn(() async {
      final allTxns = await _isar.transactions.where().findAll();
      final toDelete = allTxns
          .where((t) => ids.contains(t.categoryId))
          .map((t) => t.id)
          .toList();
      deletedTxns = toDelete.length;
      if (toDelete.isNotEmpty) await _isar.transactions.deleteAll(toDelete);
      await _isar.categorys.deleteAll(ids);
    });
    return deletedTxns;
  }

  Future<void> hide(Category c) async {
    c.isActive = false;
    await _isar.writeTxn(() => _isar.categorys.put(c));
  }

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.categorys.delete(id));

  /// Wipe all categories (used by full data reset).
  Future<void> clearAll() => _isar.writeTxn(() => _isar.categorys.clear());
}
