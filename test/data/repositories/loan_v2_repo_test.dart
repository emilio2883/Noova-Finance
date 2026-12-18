import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

import 'package:noova_finance/data/models/loan.dart';
import 'package:noova_finance/data/models/loan_collateral.dart';
import 'package:noova_finance/data/repositories/loan_repo.dart';
import 'package:noova_finance/data/repositories/loan_collateral_repo.dart';

void main() {
  late Isar isar;
  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });
  setUp(() async {
    isar = await Isar.open([LoanSchema, LoanCollateralSchema],
        directory: Directory.systemTemp.path,
        name: 'test_loan_v2_${DateTime.now().microsecondsSinceEpoch}');
  });
  tearDown(() => isar.close(deleteFromDisk: true));

  test('persist loan type and collateral only when required', () async {
    final repo = LoanRepository(isar);
    final id = await repo.insert(Loan(
        nombre: 'Casa', tipo: LoanType.hipotecarioVivienda,
        modoInicio: LoanStartMode.saldoActual,
        saldoActualBps: 3404477900));
    final loaded = await repo.getById(id);
    expect(loaded!.tipo, LoanType.hipotecarioVivienda);
    expect(loaded.modoInicio, LoanStartMode.saldoActual);
    expect(loanTypeRequiresCollateral(loaded.tipo), isTrue);
    expect(loanTypeRequiresCollateral(LoanType.otro), isFalse);

    final colRepo = LoanCollateralRepository(isar);
    await colRepo.upsert(LoanCollateral(
        loanId: id, tipoGarantia: CollateralType.inmueble,
        descripcion: 'Casa', valorCompraBps: 3850000000));
    expect((await colRepo.byLoan(id))!.valorCompraBps, 3850000000);
  });
}
