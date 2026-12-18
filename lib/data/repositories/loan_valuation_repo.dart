import 'package:isar_community/isar.dart';

import '../models/loan_valuation.dart';

class LoanValuationRepository {
  final Isar _isar;
  LoanValuationRepository(this._isar);

  Future<int> insert(LoanValuation v) =>
      _isar.writeTxn(() => _isar.loanValuations.put(v));

  Future<List<LoanValuation>> byLoan(int loanId) => _isar.loanValuations
      .filter()
      .loanIdEqualTo(loanId)
      .sortByFecha()
      .findAll();

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.loanValuations.delete(id));
}
