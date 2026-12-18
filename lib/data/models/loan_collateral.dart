import 'package:isar_community/isar.dart';

import 'loan.dart';

part 'loan_collateral.g.dart';

@collection
class LoanCollateral {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  int loanId = 0;

  @Enumerated(EnumType.name)
  CollateralType tipoGarantia = CollateralType.otro;

  String descripcion = '';
  String? direccion;

  int valorCompraBps = 0;
  int? avaluoBancoBps;
  int valorMercadoActualBps = 0;
  DateTime? fechaValoracion;

  @Enumerated(EnumType.name)
  ValuationSource? fuenteValoracion;

  int? abonoInicialBps;
  int? descuentoPromotorBps;
  int? voucherBps;
  int? gastosCierreBps;
  int? comisionBancariaBps;
  int? otrosGastosBps;

  // Vehicle fields (null for real estate).
  String? marca;
  String? modelo;
  int? anio;
  String? vin;

  LoanCollateral({
    this.loanId = 0,
    this.tipoGarantia = CollateralType.otro,
    this.descripcion = '',
    this.direccion,
    this.valorCompraBps = 0,
    this.avaluoBancoBps,
    this.valorMercadoActualBps = 0,
    this.fechaValoracion,
    this.fuenteValoracion,
    this.abonoInicialBps,
    this.descuentoPromotorBps,
    this.voucherBps,
    this.gastosCierreBps,
    this.comisionBancariaBps,
    this.otrosGastosBps,
    this.marca,
    this.modelo,
    this.anio,
    this.vin,
  });
}
