import 'package:isar_community/isar.dart';

import '../models/loan_collateral.dart';

class LoanCollateralRepository {
  final Isar _isar;
  LoanCollateralRepository(this._isar);

  Future<int> upsert(LoanCollateral c) =>
      _isar.writeTxn(() => _isar.loanCollaterals.put(c));

  Future<LoanCollateral?> byLoan(int loanId) =>
      _isar.loanCollaterals.filter().loanIdEqualTo(loanId).findFirst();

  Future<void> delete(int id) =>
      _isar.writeTxn(() => _isar.loanCollaterals.delete(id));

  Future<List<LoanCollateral>> getAll() =>
      _isar.loanCollaterals.where().findAll();
}
