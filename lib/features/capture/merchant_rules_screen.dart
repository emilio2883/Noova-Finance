import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../data/models/category.dart';
import '../../data/models/merchant_rule.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../../data/seed/default_merchant_rules.dart';
import '../../shared/widgets/main_nav_bar.dart';
import 'capture_providers.dart';
import '../../core/utils/i18n_lite.dart';

class MerchantRulesScreen extends ConsumerStatefulWidget {
  const MerchantRulesScreen({super.key});

  @override
  ConsumerState<MerchantRulesScreen> createState() => _MerchantRulesScreenState();
}

class _MerchantRulesScreenState extends ConsumerState<MerchantRulesScreen> {
  bool _loading = true;
  List<MerchantRule> _rules = const [];
  List<Category> _cats = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = await ref.read(merchantRuleRepoProvider.future);
    final catRepo = await ref.read(categoryRepoProvider.future);
    final rules = await repo.getAll();
    final cats = (await catRepo.getAll())
        .where((c) => c.type == TransactionType.expense)
        .toList();
    if (!mounted) return;
    setState(() {
      _rules = rules;
      _cats = cats;
      _loading = false;
    });
  }

  String _catName(int id) {
    for (final c in _cats) {
      if (c.id == id) return c.name;
    }
    return 'Categoría #$id';
  }

  Future<void> _seedDefaults() async {
    final repo = await ref.read(merchantRuleRepoProvider.future);
    final byName = <String, int>{};
    for (final c in _cats) {
      byName.putIfAbsent(c.name.toLowerCase(), () => c.id);
    }
    for (final e in kDefaultMerchantRules) {
      final id = byName[(e['category'] as String).toLowerCase()];
      if (id == null) continue;
      await repo.insert(MerchantRule(
        pattern: e['pattern'] as String,
        categoryId: id,
        priority: e['priority'] as int,
      ));
    }
    await _load();
  }

  Future<void> _editRule(MerchantRule? rule) async {
    final pattern = TextEditingController(text: rule?.pattern ?? '');
    final priority =
        TextEditingController(text: (rule?.priority ?? 5).toString());
    int? catId = rule?.categoryId;
    if ((catId == null || !_cats.any((c) => c.id == catId)) &&
        _cats.isNotEmpty) {
      catId = _cats.first.id;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setD) => AlertDialog(
          title: Text(rule == null ? 'Nueva regla' : 'Editar regla'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const ValueKey('rulePatternField'),
                  controller: pattern,
                  decoration: const InputDecoration(
                      labelText: 'Comercio o palabra clave', isDense: true),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  key: const ValueKey('ruleCategoryField'),
                  value: catId,
                  isExpanded: true,
                  decoration:
                      InputDecoration(labelText: tr(context, 'Categoría', 'Category'), isDense: true),
                  items: [
                    for (final c in _cats)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => setD(() => catId = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('rulePriorityField'),
                  controller: priority,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Prioridad (mayor primero)', isDense: true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr(context, 'Cancelar', 'Cancel'))),
            FilledButton(
                key: const ValueKey('ruleSave'),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(tr(context, 'Guardar', 'Save'))),
          ],
        ),
      ),
    );
    if (ok != true) return;
    if (pattern.text.trim().isEmpty || catId == null) return;
    final repo = await ref.read(merchantRuleRepoProvider.future);
    final r = rule ??
        MerchantRule(
          pattern: pattern.text.trim(),
          categoryId: catId!,
          priority: int.tryParse(priority.text) ?? 5,
        );
    r
      ..pattern = pattern.text.trim()
      ..categoryId = catId!
      ..priority = int.tryParse(priority.text) ?? r.priority;
    if (rule == null) {
      await repo.insert(r);
    } else {
      await repo.update(r);
    }
    await _load();
  }

  Future<void> _deleteRule(MerchantRule r) async {
    final repo = await ref.read(merchantRuleRepoProvider.future);
    await repo.delete(r.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Reglas de comercio', 'Merchant rules'))),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('ruleAdd'),
        onPressed: () => _editRule(null),
        icon: const Icon(Icons.add),
        label: Text(tr(context, 'Nueva regla', 'New rule')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rules.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 80),
                    Icon(Icons.rule_outlined,
                        size: 56, color: c.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      tr(context, 'Sin reglas. Crea reglas para que las compras se categoricen solas (ej.: “starbucks” → Café).', 'No rules. Create rules so purchases are categorized automatically (e.g., "starbucks" → Coffee).'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: OutlinedButton.icon(
                        key: const ValueKey('ruleSeedDefaults'),
                        onPressed: _seedDefaults,
                        icon: const Icon(Icons.auto_fix_high, size: 18),
                        label: Text(tr(context, 'Cargar reglas sugeridas', 'Load suggested rules')),
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  children: [
                    for (final r in _rules)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          key: ValueKey('rule_${r.id}'),
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: c.primary.withValues(alpha: 0.15),
                            child: Text('${r.priority}',
                                style: TextStyle(
                                    fontSize: 11, color: c.primary)),
                          ),
                          title: Text(r.pattern,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(_catName(r.categoryId),
                              style: TextStyle(
                                  fontSize: 12, color: c.textSecondary)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () => _editRule(r),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline,
                                    size: 18, color: c.danger),
                                onPressed: () => _deleteRule(r),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
