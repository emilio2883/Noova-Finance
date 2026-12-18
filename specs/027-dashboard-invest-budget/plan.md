# Plan 027

1. Quitar `ComparativesCard` de dashboard y bloque de comparativas.
2. Quitar `_CompareCard` de Consumo y cálculos previos.
3. Añadir insight comparativo en `insights.dart` + claves l10n.
4. `HoldingLotsService`: transferencia vinculada por lote (`LOT|id`), sync en add/update/delete; test con transacciones.
5. Rediseñar `BudgetStrategyScreen`: período quincena/mes, ingreso neto automático, lista única de categorías con consumo real, barras % actual vs recomendado; `BudgetSuggestionEngine` acepta rango de período.
6. Gates + PR + merge + tag `v1.1.92`.
