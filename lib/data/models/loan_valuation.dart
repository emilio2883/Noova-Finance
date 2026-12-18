import 'package:isar_community/isar.dart';

import 'loan.dart';

part 'loan_valuation.g.dart';

@collection
class LoanValuation {
  Id id = Isar.autoIncrement;

  @Index()
  int loanId = 0;

  DateTime fecha = DateTime.now();
  int valorBps = 0;

  @Enumerated(EnumType.name)
  ValuationSource fuente = ValuationSource.propio;

  String? notas;

  LoanValuation({
    this.loanId = 0,
    this.valorBps = 0,
    this.fuente = ValuationSource.propio,
    this.notas,
  });
}
