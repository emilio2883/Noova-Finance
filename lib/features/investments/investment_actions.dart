import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/decimal_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/holding.dart';
import '../../data/models/holding_contribution.dart';
import '../../data/models/transaction.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';

Future<int> ensureCategory(
    WidgetRef ref, String name, TransactionType type) async {
  final repo = await ref.read(categoryRepoProvider.future);
  final all = await repo.getAll();
  final f = all.where((c) => c.type == type && c.name == name).firstOrNull;
  if (f != null) return f.id;
  final c = Category(name: name, type: type);
  c
    ..isGroup = false
    ..isVariable = false
    ..isActive = true;
  return repo.insert(c);
}

void _invalidateAll(WidgetRef ref) {
  ref.invalidate(holdingsProvider);
  ref.invalidate(portfolioProvider);
  ref.invalidate(dashboardProvider);
}

/// Update the fund unit value (nav mode).
Future<bool> updateNavValue(
    BuildContext context, WidgetRef ref, Holding h) async {
  final ctrl = TextEditingController(
      text: h.navBps > 0 ? (h.navBps / 10000).toStringAsFixed(4) : '');
  var date = DateTime.now();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: Text('Valor de la cuota · ${h.name}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Valor de la cuota', prefixText: r'$ ')),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text('Fecha: ${date.day}/${date.month}/${date.year}')),
            TextButton(
              onPressed: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (d != null) setSt(() => date = d);
              },
              child: const Text('Cambiar'),
            ),
          ]),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
        ],
      ),
    ),
  );
  if (ok != true) return false;
  final v = DecimalUtils.tryParse(ctrl.text);
  if (v == null || v < Decimal.zero) return false;
  final repo = await ref.read(holdingRepoProvider.future);
  h
    ..navBps = v.shift(4).toBigInt().toInt()
    ..navUpdatedAt = date;
  await repo.update(h);
  _invalidateAll(ref);
  return true;
}

/// Update the manual total value (manual mode).
Future<bool> updateManualValue(
    BuildContext context, WidgetRef ref, Holding h) async {
  final ctrl = TextEditingController(
      text: h.manualValueBps > 0
          ? (h.manualValueBps / 10000).toStringAsFixed(2)
          : '');
  var date = DateTime.now();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: Text('Valor actual · ${h.name}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Valor actual', prefixText: r'$ ')),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text('Fecha: ${date.day}/${date.month}/${date.year}')),
            TextButton(
              onPressed: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (d != null) setSt(() => date = d);
              },
              child: const Text('Cambiar'),
            ),
          ]),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
        ],
      ),
    ),
  );
  if (ok != true) return false;
  final v = DecimalUtils.tryParse(ctrl.text);
  if (v == null || v < Decimal.zero) return false;
  final repo = await ref.read(holdingRepoProvider.future);
  h
    ..manualValueBps = v.shift(4).toBigInt().toInt()
    ..manualUpdatedAt = date;
  await repo.update(h);
  _invalidateAll(ref);
  return true;
}

/// Register a monthly contribution into a nav holding.
Future<bool> registerContribution(
    BuildContext context, WidgetRef ref, Holding h) async {
  final amtCtrl = TextEditingController();
  final navCtrl = TextEditingController(
      text: h.navBps > 0 ? (h.navBps / 10000).toStringAsFixed(4) : '');
  var date = DateTime.now();
  var cash = true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: Text('Registrar aporte · ${h.name}'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                controller: amtCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Monto del aporte', prefixText: r'$ ')),
            TextField(
                controller: navCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Valor de la cuota del mes', prefixText: r'$ ')),
            Row(children: [
              Expanded(child: Text('Fecha: ${date.day}/${date.month}/${date.year}')),
              TextButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (d != null) setSt(() => date = d);
                },
                child: const Text('Cambiar'),
              ),
            ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Descontar del efectivo'),
              subtitle: const Text('Registra transferencia (no es gasto)'),
              value: cash,
              onChanged: (v) => setSt(() => cash = v),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Aportar')),
        ],
      ),
    ),
  );
  if (ok != true) return false;
  final amt = DecimalUtils.tryParse(amtCtrl.text);
  final nav = DecimalUtils.tryParse(navCtrl.text);
  if (amt == null || amt <= Decimal.zero || nav == null || nav <= Decimal.zero) {
    return false;
  }
  final amountBps = amt.shift(4).toBigInt().toInt();
  final navBps = nav.shift(4).toBigInt().toInt();
  final unitsBps = amountBps * 10000 ~/ navBps;

  final hRepo = await ref.read(holdingRepoProvider.future);
  h
    ..quantityBps = h.quantityBps + unitsBps
    ..navBps = navBps
    ..navUpdatedAt = date;
  await hRepo.update(h);

  final contRepo = await ref.read(holdingContributionRepoProvider.future);
  final contrib = HoldingContribution(
    holdingId: h.id,
    amountBps: amountBps,
    unitsBps: unitsBps,
    navBps: navBps,
  );
  contrib.date = date;
  await contRepo.insert(contrib);

  if (cash) {
    final catId = await ensureCategory(ref, 'Inversiones', TransactionType.expense);
    final txnRepo = await ref.read(transactionRepoProvider.future);
    await txnRepo.insert(Transaction(
      date: date,
      amountBps: amountBps,
      type: TransactionType.expense,
      categoryId: catId,
      description: 'Aporte ${h.name}',
      isTransfer: true,
      holdingId: h.id,
    ));
  }
  _invalidateAll(ref);
  return true;
}
