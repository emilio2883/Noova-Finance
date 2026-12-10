import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';

class SaleInput {
  final int precioVentaBps;
  final int valorCatastralBps;
  final int costoFiscalBps;
  final int comisionPctBps; // 500 = 5%
  final int itbmsPctBps; // 700 = 7%
  final int gastosVentaBps;
  final int saldoHipotecarioBps;
  final bool primeraVentaViviendaNueva;

  const SaleInput({
    required this.precioVentaBps,
    required this.valorCatastralBps,
    required this.costoFiscalBps,
    this.comisionPctBps = 500,
    this.itbmsPctBps = 700,
    this.gastosVentaBps = 0,
    this.saldoHipotecarioBps = 0,
    this.primeraVentaViviendaNueva = false,
  });
}

class SaleResult {
  final Decimal baseItbi;
  final Decimal itbi;
  final Decimal anticipoIsr;
  final Decimal comision;
  final Decimal comisionTotal;
  final Decimal gastosDeducibles;
  final Decimal ganancia;
  final Decimal isr10;
  final Decimal isr3Definitivo;
  final Decimal isrFinal;
  final Decimal excedente;
  final Decimal netoVendedor;
  final Decimal efectivoCierre;
  final bool avisoPrimeraVenta;

  const SaleResult({
    required this.baseItbi,
    required this.itbi,
    required this.anticipoIsr,
    required this.comision,
    required this.comisionTotal,
    required this.gastosDeducibles,
    required this.ganancia,
    required this.isr10,
    required this.isr3Definitivo,
    required this.isrFinal,
    required this.excedente,
    required this.netoVendedor,
    required this.efectivoCierre,
    required this.avisoPrimeraVenta,
  });
}

class SaleAnalyzer {
  const SaleAnalyzer._();

  static Decimal _m(int bps) => DecimalUtils.fromBps(bps);
  static Decimal _r(Decimal v) => DecimalUtils.round2(v);
  static Decimal _pct(Decimal base, int pctBps) {
    final v = ((base * Decimal.fromInt(pctBps)) / Decimal.fromInt(10000))
        .toDecimal(scaleOnInfinitePrecision: 12);
    return _r(v);
  }

  static SaleResult analyze(SaleInput i) {
    final precio = _m(i.precioVentaBps);
    final catastral = _m(i.valorCatastralBps);
    final baseItbi = precio > catastral ? precio : catastral;
    final itbi = _pct(baseItbi, 200); // 2%
    final anticipoIsr = _pct(baseItbi, 300); // 3%
    final comision = _pct(precio, i.comisionPctBps);
    final comisionTotal = _r(comision +
        _pct(comision, i.itbmsPctBps));
    final gastosVenta = _m(i.gastosVentaBps);
    final gastosDeducibles = _r(comisionTotal + gastosVenta);
    final costoFiscal = _m(i.costoFiscalBps);
    final ganancia = _r((precio - costoFiscal - gastosDeducibles) > Decimal.zero
        ? precio - costoFiscal - gastosDeducibles
        : Decimal.zero);
    final isr10 = _pct(ganancia, 1000); // 10%
    final isrFinal = isr10 < anticipoIsr ? isr10 : anticipoIsr;
    final excedente =
        (anticipoIsr - isrFinal) > Decimal.zero ? _r(anticipoIsr - isrFinal) : Decimal.zero;
    final saldo = _m(i.saldoHipotecarioBps);
    final neto = _r(precio - itbi - isrFinal - comisionTotal - gastosVenta - saldo);
    final efectivo =
        _r(precio - itbi - anticipoIsr - comisionTotal - gastosVenta - saldo);

    return SaleResult(
      baseItbi: _r(baseItbi),
      itbi: itbi,
      anticipoIsr: anticipoIsr,
      comision: comision,
      comisionTotal: comisionTotal,
      gastosDeducibles: gastosDeducibles,
      ganancia: ganancia,
      isr10: isr10,
      isr3Definitivo: anticipoIsr,
      isrFinal: isrFinal,
      excedente: excedente,
      netoVendedor: neto,
      efectivoCierre: efectivo,
      avisoPrimeraVenta: i.primeraVentaViviendaNueva,
    );
  }
}
