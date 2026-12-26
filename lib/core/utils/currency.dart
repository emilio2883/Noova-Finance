/// Currency catalog for LATAM launch (Option A: one currency per user).
///
/// Each currency carries its display symbol and the number of decimals used in
/// everyday display (some LATAM currencies have 0 decimals, e.g. CLP/COP/PYG).
/// Amounts are still stored exactly as int `amountBps` (ten-thousandths) — this
/// catalog only affects DISPLAY, never the exact ledger value.
class CurrencyInfo {
  final String code; // ISO-4217
  final String symbol;
  final int decimals;
  final String name; // English label (UI shows "code · name")
  const CurrencyInfo(this.code, this.symbol, this.decimals, this.name);
}

const List<CurrencyInfo> kCurrencies = [
  CurrencyInfo('USD', r'$', 2, 'US Dollar'),
  CurrencyInfo('PAB', 'B/.', 2, 'Panamanian Balboa'),
  CurrencyInfo('MXN', r'$', 2, 'Mexican Peso'),
  CurrencyInfo('COP', r'$', 0, 'Colombian Peso'),
  CurrencyInfo('ARS', r'$', 2, 'Argentine Peso'),
  CurrencyInfo('CLP', r'$', 0, 'Chilean Peso'),
  CurrencyInfo('PEN', 'S/', 2, 'Peruvian Sol'),
  CurrencyInfo('BRL', r'R$', 2, 'Brazilian Real'),
  CurrencyInfo('DOP', r'RD$', 2, 'Dominican Peso'),
  CurrencyInfo('GTQ', 'Q', 2, 'Guatemalan Quetzal'),
  CurrencyInfo('CRC', '₡', 2, 'Costa Rican Colon'),
  CurrencyInfo('PYG', '₲', 0, 'Paraguayan Guarani'),
  CurrencyInfo('UYU', r'$U', 2, 'Uruguayan Peso'),
  CurrencyInfo('BOB', 'Bs', 2, 'Bolivian Boliviano'),
  CurrencyInfo('HNL', 'L', 2, 'Honduran Lempira'),
  CurrencyInfo('NIO', r'C$', 2, 'Nicaraguan Cordoba'),
  CurrencyInfo('EUR', '€', 2, 'Euro'),
];

/// Look up a currency by ISO code; falls back to USD when unknown.
CurrencyInfo currencyFor(String code) {
  final c = code.trim().toUpperCase();
  for (final e in kCurrencies) {
    if (e.code == c) return e;
  }
  return kCurrencies.first; // USD
}
