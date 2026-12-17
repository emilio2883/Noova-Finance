import 'package:isar_community/isar.dart';

import '../models/condition_segment.dart';

/// CRUD + queries for [ConditionSegment], ordered by validity date.
class ConditionSegmentRepository {
  final Isar _isar;
  ConditionSegmentRepository(this._isar);

  Future<int> insert(ConditionSegment segment) =>
      _isar.writeTxn(() => _isar.conditionSegments.put(segment));

  Future<void> update(ConditionSegment segment) =>
      _isar.writeTxn(() => _isar.conditionSegments.put(segment));

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.conditionSegments.delete(id));

  Future<ConditionSegment?> getById(int id) => _isar.conditionSegments.get(id);

  /// Segments of one loan, ordered by `fechaInicio` ascending.
  Future<List<ConditionSegment>> byLoan(int loanId) => _isar.conditionSegments
      .filter()
      .loanIdEqualTo(loanId)
      .sortByFechaInicio()
      .findAll();

  Future<List<ConditionSegment>> getAll() =>
      _isar.conditionSegments.where().findAll();
}
