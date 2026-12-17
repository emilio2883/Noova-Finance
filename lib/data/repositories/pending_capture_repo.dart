import 'package:isar_community/isar.dart';

import '../models/pending_capture.dart';

class PendingCaptureRepository {
  final Isar _isar;
  PendingCaptureRepository(this._isar);

  Future<int> insert(PendingCapture c) => _isar.writeTxn(() => _isar.pendingCaptures.put(c));
  Future<void> update(PendingCapture c) => _isar.writeTxn(() => _isar.pendingCaptures.put(c));
  Future<void> delete(int id) => _isar.writeTxn(() => _isar.pendingCaptures.delete(id));
  Future<PendingCapture?> getById(int id) => _isar.pendingCaptures.get(id);

  Future<List<PendingCapture>> getPending() => _isar.pendingCaptures
      .filter()
      .statusEqualTo(CaptureStatus.pending)
      .sortByCapturedAtDesc()
      .findAll();

  Future<List<PendingCapture>> getAll() => _isar.pendingCaptures.where().findAll();
  Future<bool> existsByHash(String hash) =>
      _isar.pendingCaptures.filter().dedupeHashEqualTo(hash).isNotEmpty();
  Future<int> countPending() =>
      _isar.pendingCaptures.filter().statusEqualTo(CaptureStatus.pending).count();
}
