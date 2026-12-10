/// Default merchant keyword -> category-name rules (Panama-friendly).
/// Seeded only when matching categories exist; user-editable.
const List<Map<String, dynamic>> kDefaultMerchantRules = [
  {'pattern': 'starbucks', 'category': 'Café', 'priority': 10},
  {'pattern': 'cafe', 'category': 'Café', 'priority': 5},
  {'pattern': 'mcdonald', 'category': 'Comida', 'priority': 8},
  {'pattern': 'restaurante', 'category': 'Comida', 'priority': 5},
  {'pattern': 'supermercado', 'category': 'Supermercado', 'priority': 8},
  {'pattern': 'rey', 'category': 'Supermercado', 'priority': 3},
  {'pattern': 'riba smith', 'category': 'Supermercado', 'priority': 6},
  {'pattern': 'el machetazo', 'category': 'Supermercado', 'priority': 6},
  {'pattern': 'panapass', 'category': 'Gasolina', 'priority': 8},
  {'pattern': 'terpel', 'category': 'Gasolina', 'priority': 6},
  {'pattern': 'puma', 'category': 'Gasolina', 'priority': 4},
  {'pattern': 'farmacia', 'category': 'Gastos Médicos', 'priority': 8},
  {'pattern': 'uber', 'category': 'Transporte', 'priority': 6},
  {'pattern': 'netflix', 'category': 'Suscripciones', 'priority': 8},
  {'pattern': 'amazon', 'category': 'Compras', 'priority': 5},
];
