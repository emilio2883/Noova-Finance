import 'package:isar_community/isar.dart';

import '../models/loan.dart';

/// CRUD + queries for [Loan].
class LoanRepository {
  final Isar _isar;
  LoanRepository(this._isar);

  Future<int> insert(Loan loan) => _isar.writeTxn(() => _isar.loans.put(loan));

  Future<void> update(Loan loan) => _isar.writeTxn(() => _isar.loans.put(loan));

  Future<void> delete(int id) => _isar.writeTxn(() => _isar.loans.delete(id));

  Future<Loan?> getById(int id) => _isar.loans.get(id);

  Future<List<Loan>> getAll() => _isar.loans.where().findAll();

  /// Active loans (estado == activo), for the consolidated debt card.
  Future<List<Loan>> getActivos() =>
      _isar.loans.filter().estadoEqualTo(EstadoPrestamo.activo).findAll();
}
