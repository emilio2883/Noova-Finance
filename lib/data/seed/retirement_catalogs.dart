import '../models/retirement_product.dart';
import 'retirement_products_seed.dart';

/// Country packs for the retirement catalogue (spec 049).
///
/// The calculator/profile/UI are country-agnostic; only the *catalogue of
/// recommended instruments* is local. Each product carries a [pais] tag and the
/// UI filters by the user's country (derived from their currency). Adding a
/// country = adding a builder here (data, not code). Figures are illustrative
/// and NOT an offer or personalised advice.
_Ret _mk(
  String pais, {
  required String nombre,
  required RetirementProductType tipo,
  required String proveedores,
  required int retornoMinBps,
  required int retornoMaxBps,
  required String retornoTexto,
  String comisionTexto = 'Según proveedor',
  required int riesgo,
  required RetirementLiquidity liquidez,
  bool beneficioFiscal = false,
  String beneficioFiscalTexto = 'No aplica',
  required String minimoTexto,
  required String supervisor,
  required String nota,
  String? fuenteUrl,
}) {
  final p = RetirementProduct(
    nombre: nombre,
    pais: pais,
    tipo: tipo,
    proveedores: proveedores,
    retornoMinBps: retornoMinBps,
    retornoMaxBps: retornoMaxBps,
    retornoTexto: retornoTexto,
    comisionTexto: comisionTexto,
    riesgo: riesgo,
    liquidez: liquidez,
    beneficioFiscal: beneficioFiscal,
    beneficioFiscalTexto: beneficioFiscalTexto,
    minimoTexto: minimoTexto,
    supervisor: supervisor,
    nota: nota,
    fuenteUrl: fuenteUrl,
  );
  p.actualizadoEl = DateTime.now();
  return p;
}

typedef _Ret = RetirementProduct;

/// Colombia — pensiones voluntarias, CDT, FIC, cuenta de ahorro, ETF.
List<RetirementProduct> colombiaCatalog() => [
  _mk(
    'CO',
    nombre: 'Pensión Voluntaria',
    tipo: RetirementProductType.pjp,
    proveedores: 'Porvenir · Protección · Colfondos',
    retornoMinBps: 400,
    retornoMaxBps: 700,
    retornoTexto: '4–7%',
    riesgo: 3,
    liquidez: RetirementLiquidity.baja,
    beneficioFiscal: true,
    beneficioFiscalTexto: 'Deducción hasta 3.800 UVT/año',
    minimoTexto: 'Según plan',
    supervisor: 'Superfinanciera',
    nota: 'Ahorro a largo plazo. Indicativo.',
  ),
  _mk(
    'CO',
    nombre: 'CDT (Depósito a Término)',
    tipo: RetirementProductType.depositoPlazo,
    proveedores: 'Bancos',
    retornoMinBps: 800,
    retornoMaxBps: 1200,
    retornoTexto: '8–12%',
    riesgo: 1,
    liquidez: RetirementLiquidity.media,
    beneficioFiscalTexto: 'Rendimientos gravados',
    minimoTexto: 'Desde montos bajos',
    supervisor: 'Superfinanciera',
    nota: 'Renta fija a plazo. Indicativo.',
  ),
  _mk(
    'CO',
    nombre: 'FIC Conservador',
    tipo: RetirementProductType.fondoConservador,
    proveedores: 'Fiduciarias',
    retornoMinBps: 500,
    retornoMaxBps: 800,
    retornoTexto: '5–8%',
    riesgo: 2,
    liquidez: RetirementLiquidity.media,
    minimoTexto: 'Según fondo',
    supervisor: 'Superfinanciera',
    nota: 'Fondo de renta fija. Indicativo.',
  ),
  _mk(
    'CO',
    nombre: 'FIC Balanceado',
    tipo: RetirementProductType.fondoBalanceado,
    proveedores: 'Fiduciarias',
    retornoMinBps: 700,
    retornoMaxBps: 1100,
    retornoTexto: '7–11%',
    riesgo: 3,
    liquidez: RetirementLiquidity.media,
    minimoTexto: 'Según fondo',
    supervisor: 'Superfinanciera',
    nota: 'Fondo mixto. Indicativo.',
  ),
  _mk(
    'CO',
    nombre: 'Cuenta de Ahorro',
    tipo: RetirementProductType.cuentaAhorro,
    proveedores: 'Bancos',
    retornoMinBps: 100,
    retornoMaxBps: 300,
    retornoTexto: '1–3%',
    riesgo: 1,
    liquidez: RetirementLiquidity.muyAlta,
    beneficioFiscalTexto: 'Rendimientos gravados',
    minimoTexto: 'Sin mínimo',
    supervisor: 'Superfinanciera',
    nota: 'Liquidez inmediata. Indicativo.',
  ),
  _mk(
    'CO',
    nombre: 'ETF / Inversión internacional',
    tipo: RetirementProductType.etfInternacional,
    proveedores: 'Brokers internacionales',
    retornoMinBps: 600,
    retornoMaxBps: 900,
    retornoTexto: '6–9%',
    riesgo: 3,
    liquidez: RetirementLiquidity.alta,
    beneficioFiscalTexto: 'Según jurisdicción',
    minimoTexto: 'Según broker',
    supervisor: 'Extranjero',
    nota: 'Diversificación global. Indicativo.',
  ),
];

/// México — PPR, AFORE, CETES, fondos, cuenta de ahorro, ETF.
List<RetirementProduct> mexicoCatalog() => [
  _mk(
    'MX',
    nombre: 'PPR (Plan Personal de Retiro)',
    tipo: RetirementProductType.pjp,
    proveedores: 'Afores · Bancos · Aseguradoras',
    retornoMinBps: 500,
    retornoMaxBps: 800,
    retornoTexto: '5–8%',
    riesgo: 3,
    liquidez: RetirementLiquidity.baja,
    beneficioFiscal: true,
    beneficioFiscalTexto: 'Deducción hasta \$152,000 MXN/año',
    minimoTexto: 'Según plan',
    supervisor: 'SHF / CONSAR',
    nota: 'Ahorro voluntario con beneficio fiscal. Indicativo.',
  ),
  _mk(
    'MX',
    nombre: 'AFORE (ahorro para el retiro)',
    tipo: RetirementProductType.pjp,
    proveedores: 'Afores',
    retornoMinBps: 400,
    retornoMaxBps: 700,
    retornoTexto: '4–7%',
    riesgo: 2,
    liquidez: RetirementLiquidity.muyBaja,
    beneficioFiscalTexto: 'Ahorro obligatorio',
    minimoTexto: 'Obligatorio',
    supervisor: 'CONSAR',
    nota: 'Sistema obligatorio. Informativo.',
  ),
  _mk(
    'MX',
    nombre: 'CETES (deuda del Gobierno)',
    tipo: RetirementProductType.depositoPlazo,
    proveedores: 'Gobierno (CETES)',
    retornoMinBps: 900,
    retornoMaxBps: 1100,
    retornoTexto: '9–11%',
    riesgo: 1,
    liquidez: RetirementLiquidity.media,
    beneficioFiscalTexto: 'Intereses reales gravados',
    minimoTexto: 'Desde montos bajos',
    supervisor: 'Banxico',
    nota: 'Renta fija soberana de corto plazo. Indicativo.',
  ),
  _mk(
    'MX',
    nombre: 'Fondo de deuda (conservador)',
    tipo: RetirementProductType.fondoConservador,
    proveedores: 'Operadoras de fondos',
    retornoMinBps: 600,
    retornoMaxBps: 900,
    retornoTexto: '6–9%',
    riesgo: 2,
    liquidez: RetirementLiquidity.media,
    minimoTexto: 'Según fondo',
    supervisor: 'CNBV',
    nota: 'Fondo de renta fija. Indicativo.',
  ),
  _mk(
    'MX',
    nombre: 'Fondo balanceado',
    tipo: RetirementProductType.fondoBalanceado,
    proveedores: 'Operadoras de fondos',
    retornoMinBps: 800,
    retornoMaxBps: 1200,
    retornoTexto: '8–12%',
    riesgo: 3,
    liquidez: RetirementLiquidity.media,
    minimoTexto: 'Según fondo',
    supervisor: 'CNBV',
    nota: 'Fondo mixto. Indicativo.',
  ),
  _mk(
    'MX',
    nombre: 'Cuenta de ahorro',
    tipo: RetirementProductType.cuentaAhorro,
    proveedores: 'Bancos',
    retornoMinBps: 200,
    retornoMaxBps: 500,
    retornoTexto: '2–5%',
    riesgo: 1,
    liquidez: RetirementLiquidity.muyAlta,
    beneficioFiscalTexto: 'Intereses gravados',
    minimoTexto: 'Sin mínimo',
    supervisor: 'CNBV',
    nota: 'Liquidez inmediata. Indicativo.',
  ),
];

/// Generic LATAM fallback for countries without a dedicated pack yet. Neutral
/// instruments so non-PA users don't see Panamá-specific products.
List<RetirementProduct> genericLatamCatalog() => [
  _mk(
    'XX',
    nombre: 'Plan de retiro / pensión voluntaria',
    tipo: RetirementProductType.pjp,
    proveedores: 'Aseguradoras y bancos locales',
    retornoMinBps: 400,
    retornoMaxBps: 800,
    retornoTexto: '4–8%',
    riesgo: 3,
    liquidez: RetirementLiquidity.baja,
    beneficioFiscalTexto: 'Según país',
    minimoTexto: 'Según plan',
    supervisor: 'Regulador local',
    nota: 'Catálogo genérico LATAM; ajústalo a tu país.',
  ),
  _mk(
    'XX',
    nombre: 'Depósito a plazo',
    tipo: RetirementProductType.depositoPlazo,
    proveedores: 'Bancos locales',
    retornoMinBps: 400,
    retornoMaxBps: 900,
    retornoTexto: '4–9%',
    riesgo: 1,
    liquidez: RetirementLiquidity.media,
    beneficioFiscalTexto: 'Rendimientos gravados',
    minimoTexto: 'Desde montos bajos',
    supervisor: 'Regulador local',
    nota: 'Renta fija a plazo. Indicativo.',
  ),
  _mk(
    'XX',
    nombre: 'Fondo conservador',
    tipo: RetirementProductType.fondoConservador,
    proveedores: 'Fondos locales',
    retornoMinBps: 400,
    retornoMaxBps: 700,
    retornoTexto: '4–7%',
    riesgo: 2,
    liquidez: RetirementLiquidity.media,
    minimoTexto: 'Según fondo',
    supervisor: 'Regulador local',
    nota: 'Fondo de renta fija. Indicativo.',
  ),
  _mk(
    'XX',
    nombre: 'Fondo balanceado',
    tipo: RetirementProductType.fondoBalanceado,
    proveedores: 'Fondos locales',
    retornoMinBps: 600,
    retornoMaxBps: 1000,
    retornoTexto: '6–10%',
    riesgo: 3,
    liquidez: RetirementLiquidity.media,
    minimoTexto: 'Según fondo',
    supervisor: 'Regulador local',
    nota: 'Fondo mixto. Indicativo.',
  ),
  _mk(
    'XX',
    nombre: 'Cuenta de ahorro',
    tipo: RetirementProductType.cuentaAhorro,
    proveedores: 'Bancos locales',
    retornoMinBps: 100,
    retornoMaxBps: 400,
    retornoTexto: '1–4%',
    riesgo: 1,
    liquidez: RetirementLiquidity.muyAlta,
    beneficioFiscalTexto: 'Según país',
    minimoTexto: 'Sin mínimo',
    supervisor: 'Regulador local',
    nota: 'Liquidez inmediata. Indicativo.',
  ),
];

/// Full seed = every country pack (PA from the legacy seed + CO + MX + generic).
List<RetirementProduct> buildAllRetirementSeed() => [
  ...buildRetirementSeed(),
  ...colombiaCatalog(),
  ...mexicoCatalog(),
  ...genericLatamCatalog(),
];

/// Map the user's display currency to a catalogue country. USD/PAB → Panamá
/// (home market, dollarized); CO/MX have dedicated packs; everything else falls
/// back to the generic LATAM pack ('XX').
String retirementCountryForCurrency(String currency) {
  switch (currency.trim().toUpperCase()) {
    case 'PAB':
    case 'USD':
      return 'PA';
    case 'MXN':
      return 'MX';
    case 'COP':
      return 'CO';
    default:
      return 'XX';
  }
}
