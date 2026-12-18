import 'package:isar_community/isar.dart';

import '../models/holding_contribution.dart';

class HoldingContributionRepository {
  final Isar _isar;
  HoldingContributionRepository(this._isar);

  Future<int> insert(HoldingContribution c) =>
      _isar.writeTxn(() => _isar.holdingContributions.put(c));

  Future<List<HoldingContribution>> byHolding(int holdingId) =>
      _isar.holdingContributions
          .filter()
          .holdingIdEqualTo(holdingId)
          .sortByDate()
          .findAll();

  Future<List<HoldingContribution>> getAll() =>
      _isar.holdingContributions.where().findAll();
}
