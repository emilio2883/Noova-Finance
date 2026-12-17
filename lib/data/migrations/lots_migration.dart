import 'package:isar_community/isar.dart';

import '../models/holding.dart';
import '../models/investment_lot.dart';
import '../services/investment_cost_calculator.dart';

/// App-level data migration for the lots feature (schema version V0 -> V1).
///
/// The Isar *schema* change is additive (a new collection, plus an additive
/// `AppSettings.dbSchemaVersion` field) so Isar migrates it automatically
/// without data loss. This class performs the *data* backfill: for every
/// Market holding that already has quantity/cost, create one initial
/// `origin = 'migrated'` lot equivalent to the holding, preserving the
/// aggregate. It is idempotent and reversible.
class LotsMigration {
  const LotsMigration._();

  static const int targetVersion = 1;

  /// V0 -> V1. Creates initial lots from existing market holdings.
  ///
  /// Idempotent: skips any holding that already has lots. Runs in one txn.
  static Future<void> upgrade(Isar isar) async {
    await isar.writeTxn(() async {
      final holdings = await isar.holdings.where().findAll();
      for (final h in holdings) {
        if (h.valuationMode != 'market') continue;
        if (h.quantityBps <= 0 && h.avgCostBps <= 0) continue;

        final existing =
            await isar.investmentLots.filter().holdingIdEqualTo(h.id).count();
        if (existing > 0) continue; // already has lots → don't duplicate

        final lot = InvestmentLot(
          holdingId: h.id,
          ticker: h.ticker.toUpperCase(),
          quantityBps: h.quantityBps,
          pricePerShareBps: h.avgCostBps,
          commissionBps: 0,
          currency: h.currency,
          origin: 'migrated',
          remainingQtyBps: h.quantityBps,
        )..purchaseDate = h.createdAt;
        await isar.investmentLots.put(lot);

        // Aggregate is identical to the original by construction; keep the
        // exact cost basis so portfolio P&L stays exact.
        final cost = InvestmentCostCalculator.compute([lot]);
        h
          ..quantityBps = cost.totalQuantityBps
          ..avgCostBps = cost.avgPriceBps
          ..investedBps = cost.totalCostBps;
        await isar.holdings.put(h);
      }
    });
  }

  /// V1 -> V0. Reversible: holdings keep their (valid) aggregates so the
  /// previous app version can still read them. Cleans up the migrated lots
  /// (manual lots are left untouched — inert to the old version).
  static Future<void> downgrade(Isar isar) async {
    await isar.writeTxn(() async {
      final migrated = await isar.investmentLots
          .filter()
          .originEqualTo('migrated')
          .findAll();
      for (final lot in migrated) {
        await isar.investmentLots.delete(lot.id);
      }
      // No holding data is deleted or altered → no data loss.
    });
  }
}
