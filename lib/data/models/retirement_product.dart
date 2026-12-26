import 'package:isar_community/isar.dart';

part 'retirement_product.g.dart';

enum RetirementProductType {
  pjp,
  rentaVitalicia,
  fondoConservador,
  fondoBalanceado,
  depositoPlazo,
  cuentaAhorro,
  etfInternacional,
}

enum RetirementLiquidity { muyBaja, baja, media, alta, muyAlta }

@collection
class RetirementProduct {
  Id id = Isar.autoIncrement;
  String nombre = '';

  /// Country this catalog entry belongs to (ISO-2; e.g. 'PA', 'CO', 'MX').
  /// Lets multiple country catalogs coexist; the UI filters by the user's
  /// country (derived from their currency).
  String pais = 'PA';

  @Enumerated(EnumType.name)
  RetirementProductType tipo = RetirementProductType.pjp;

  String proveedores = '';
  int retornoMinBps = 0;
  int retornoMaxBps = 0;
  String retornoTexto = '';
  String comisionTexto = '';
  int? comisionBps;
  int riesgo = 3;

  @Enumerated(EnumType.name)
  RetirementLiquidity liquidez = RetirementLiquidity.media;

  bool beneficioFiscal = false;
  String beneficioFiscalTexto = '';
  String minimoTexto = '';
  String supervisor = '';
  String nota = '';
  String? fuenteUrl;
  DateTime actualizadoEl = DateTime.now();
  bool activo = true;

  RetirementProduct({
    this.nombre = '',
    this.pais = 'PA',
    this.tipo = RetirementProductType.pjp,
    this.proveedores = '',
    this.retornoMinBps = 0,
    this.retornoMaxBps = 0,
    this.retornoTexto = '',
    this.comisionTexto = '',
    this.comisionBps,
    this.riesgo = 3,
    this.liquidez = RetirementLiquidity.media,
    this.beneficioFiscal = false,
    this.beneficioFiscalTexto = '',
    this.minimoTexto = '',
    this.supervisor = '',
    this.nota = '',
    this.fuenteUrl,
    this.activo = true,
  });
}
