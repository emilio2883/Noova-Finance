import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/holding.dart';
import 'package:noova_finance/data/models/investment_lot.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/data/services/holding_lots_service.dart';

/// SC-001 / SC-002 / SC-003 — aggregate recalculation from lots (real Isar).
void main() {
  late Isar isar;
  late HoldingLotsService service;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    isar = await Isar.open(
      [HoldingSchema, InvestmentLotSchema, CategorySchema, TransactionSchema],
      directory: Directory.systemTemp.path,
      name: 'test_lots_service_${DateTime.now().millisecondsSinceEpoch}',
    );
  });

  setUp(() async {
    await isar.writeTxn(() async {
      await isar.holdings.clear();
      await isar.investmentLots.clear();
      await isar.categorys.clear();
      await isar.transactions.clear();
    });
    service = HoldingLotsService(isar);
  });

  tearDownAll(() async => isar.close());

  Future<Holding> seedMarketHolding({int qty = 0, int avg = 0}) async {
    final h = Holding(
      ticker: 'AAPL',
      valuationMode: 'market',
      quantityBps: qty,
      avgCostBps: avg,
      investedBps: qty * avg ~/ 10000,
    );
    h.id = await isar.writeTxn(() => isar.holdings.put(h));
    return h;
  }

  InvestmentLot newLot(
    int holdingId,
    int qtyBps,
    int priceBps, {
    int comm = 0,
  }) => InvestmentLot(
    holdingId: holdingId,
    ticker: 'AAPL',
    quantityBps: qtyBps,
    pricePerShareBps: priceBps,
    commissionBps: comm,
  );

  test('addLot twice recalculates quantity / avg / invested', () async {
    final h = await seedMarketHolding();
    await service.addLot(newLot(h.id, 100000, 1500000)); // 10 × 150 = 1500
    await service.addLot(newLot(h.id, 50000, 1800000)); // 5 × 180 = 900

    final updated = (await isar.holdings.get(h.id))!;
    expect(updated.quantityBps, 150000); // 15 shares
    expect(updated.avgCostBps, 1600000); // (2400/15)=160.00
    expect(updated.investedBps, 24000000); // $2,400.00 exact
  });

  test(
    'addLot keeps remainingQtyBps == quantityBps and origin manual',
    () async {
      final h = await seedMarketHolding();
      final lot = await service.addLot(newLot(h.id, 40000, 1000000));
      expect(lot.remainingQtyBps, 40000);
      expect(lot.origin, 'manual');
      final reloaded = (await isar.investmentLots.get(lot.id))!;
      expect(reloaded.remainingQtyBps, reloaded.quantityBps);
    },
  );

  test('updateLot recalculates the aggregate', () async {
    final h = await seedMarketHolding();
    final l1 = await service.addLot(newLot(h.id, 100000, 1500000));
    await service.addLot(newLot(h.id, 50000, 1800000));

    l1.quantityBps = 200000; // 20 × 150
    l1.pricePerShareBps = 1500000;
    await service.updateLot(l1);

    final updated = (await isar.holdings.get(h.id))!;
    // 20×150 + 5×180 = 3000 + 900 = 3900 ; qty 25 ; avg 156.00
    expect(updated.quantityBps, 250000);
    expect(updated.avgCostBps, 1560000);
    expect(updated.investedBps, 39000000);
  });

  test('deleteLot recalculates with remaining lots', () async {
    final h = await seedMarketHolding();
    await service.addLot(newLot(h.id, 100000, 1500000));
    final l2 = await service.addLot(newLot(h.id, 50000, 1800000));

    await service.deleteLot(l2.id);

    final updated = (await isar.holdings.get(h.id))!;
    expect(updated.quantityBps, 100000);
    expect(updated.avgCostBps, 1500000);
    expect(updated.investedBps, 15000000);
  });

  test(
    'deleting the last lot leaves the holding at 0 shares / 0 cost',
    () async {
      final h = await seedMarketHolding();
      final l = await service.addLot(newLot(h.id, 100000, 1500000));
      await service.deleteLot(l.id);

      final updated = (await isar.holdings.get(h.id))!;
      expect(updated.quantityBps, 0);
      expect(updated.avgCostBps, 0);
      expect(updated.investedBps, 0);
    },
  );

  test('investedBps is the EXACT total cost (not qty*avg)', () async {
    final h = await seedMarketHolding();
    // 3 × 100 + 1.00 commission = 301.00 ; avg 100.3333…
    await service.addLot(newLot(h.id, 30000, 1000000, comm: 10000));

    final updated = (await isar.holdings.get(h.id))!;
    expect(updated.investedBps, 3010000); // exact $301.00
    // qty*avg would be 3,009,999 → prove we do NOT use it (no rounding drift).
    expect(updated.quantityBps * updated.avgCostBps ~/ 10000, 3009999);
    expect(
      updated.investedBps != updated.quantityBps * updated.avgCostBps ~/ 10000,
      isTrue,
    );
  });

  test('compra de lote crea una transferencia vinculada y se mantiene al editar/borrar', () async {
    final h = await seedMarketHolding();
    final lot = await service.addLot(newLot(h.id, 100000, 1500000));

    var txns = await isar.transactions.where().findAll();
    expect(txns.length, 1);
    expect(txns.single.isTransfer, isTrue);
    expect(txns.single.type, TransactionType.expense);
    expect(txns.single.amountBps, 15000000); // 10 × $150
    expect(txns.single.holdingId, h.id);
    expect(txns.single.importHash, 'LOT|${lot.id}');

    lot.quantityBps = 200000;
    await service.updateLot(lot);
    txns = await isar.transactions.where().findAll();
    expect(txns.length, 1);
    expect(txns.single.amountBps, 30000000); // 20 × $150

    await service.deleteLot(lot.id);
    expect(await isar.transactions.where().findAll(), isEmpty);
  });
}
