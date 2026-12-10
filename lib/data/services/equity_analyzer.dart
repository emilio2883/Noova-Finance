import 'package:decimal/decimal.dart';

import '../../core/utils/decimal_utils.dart';

class EquityInputs {
  final int valorCompraBps;
  final int? avaluoBancoBps;
  final int valorMercadoActualBps;
  final int? montoOriginalBps;
  final int? abonoInicialBps;
  final int? descuentoPromotorBps;
  final int? voucherBps;
  final int? gastosCierreBps;
  final int? comisionBancariaBps;
  final int? otrosGastosBps;
  final int saldoActualBps;

  const EquityInputs({
    required this.valorCompraBps,
    this.avaluoBancoBps,
    required this.valorMercadoActualBps,
    this.montoOriginalBps,
    this.abonoInicialBps,
    this.descuentoPromotorBps,
    this.voucherBps,
    this.gastosCierreBps,
    this.comisionBancariaBps,
    this.otrosGastosBps,
    required this.saldoActualBps,
  });
}

class EquityResult {
  final Decimal precioNeto;
  final Decimal aportePropio;
  final Decimal efectivoRequerido;
  final Decimal? ltvInicialPct;
  final Decimal ltvActualPct;
  final Decimal equity;
  final Decimal plusvalia;
  final Decimal? rentabilidadAportePct;
  final List<String> alertas;

  const EquityResult({
    required this.precioNeto,
    required this.aportePropio,
    required this.efectivoRequerido,
    required this.ltvInicialPct,
    required this.ltvActualPct,
    required this.equity,
    required this.plusvalia,
    required this.rentabilidadAportePct,
    required this.alertas,
  });
}

class EquityAnalyzer {
  const EquityAnalyzer._();

  static Decimal _m(int bps) => DecimalUtils.fromBps(bps);
  static Decimal _r(Decimal v) => DecimalUtils.round2(v);
  static Decimal _divPct(Decimal a, Decimal b) =>
      DecimalUtils.round2((a / b).toDecimal(scaleOnInfinitePrecision: 12) * Decimal.fromInt(100));

  static EquityResult analyze(EquityInputs i) {
    final compra = _m(i.valorCompraBps);
    final descuento = _m(i.descuentoPromotorBps ?? 0);
    final voucher = _m(i.voucherBps ?? 0);
    final precioNeto = _r(compra - descuento - voucher);
    final monto = i.montoOriginalBps == null ? null : _m(i.montoOriginalBps!);
    final abono = _m(i.abonoInicialBps ?? 0);
    final aportePropio = monto == null
        ? _r(abono)
        : _r((precioNeto - monto) > Decimal.zero
            ? precioNeto - monto
            : Decimal.zero);
    final gastos = _m(i.gastosCierreBps ?? 0) +
        _m(i.comisionBancariaBps ?? 0) +
        _m(i.otrosGastosBps ?? 0);
    final efectivoRequerido = _r(aportePropio + gastos);
    final mercado = _m(i.valorMercadoActualBps);
    final saldo = _m(i.saldoActualBps);

    Decimal? ltvInicial;
    if (monto != null) {
      final base = i.avaluoBancoBps != null && i.avaluoBancoBps! > 0
          ? _m(i.avaluoBancoBps!)
          : compra;
      if (base > Decimal.zero) ltvInicial = _divPct(monto, base);
    }
    final ltvActual = mercado > Decimal.zero ? _divPct(saldo, mercado) : Decimal.zero;
    final equity = _r(mercado - saldo);
    final plusvalia = _r(mercado - compra);
    Decimal? rentabilidad;
    if (aportePropio > Decimal.zero) {
      rentabilidad = _divPct(equity - aportePropio, aportePropio);
    }

    final alertas = <String>[];
    if (i.avaluoBancoBps != null && i.avaluoBancoBps! > 0 &&
        _m(i.avaluoBancoBps!) < compra) {
      alertas.add('El avalúo es menor al precio de compra: el banco podría financiar menos.');
    }
    if (ltvActual > Decimal.fromInt(100)) {
      alertas.add('Valor por debajo del saldo (bajo el agua): el inmueble vale menos que la deuda.');
    } else if (ltvActual > Decimal.fromInt(90)) {
      alertas.add('LTV actual mayor a 90%: riesgo alto.');
    }

    return EquityResult(
      precioNeto: precioNeto,
      aportePropio: aportePropio,
      efectivoRequerido: efectivoRequerido,
      ltvInicialPct: ltvInicial,
      ltvActualPct: ltvActual,
      equity: equity,
      plusvalia: plusvalia,
      rentabilidadAportePct: rentabilidad,
      alertas: alertas,
    );
  }
}
