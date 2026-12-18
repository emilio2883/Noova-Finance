# Spec 027 — Simplificación Inicio/Consumo, inversión sin duplicar y estrategia de presupuesto dinámica

**Branch**: `027-dashboard-invest-budget` · **Risk**: P1 (inversión/presupuesto) + P2 (UI)

## FR-001 — Inicio sin tarjeta de comparativos
- Eliminar la sección “COMPARATIVOS”/`ComparativesCard` de Inicio. Los datos relevantes se muestran como insight.

## FR-002 — Consumo sin tarjeta “vs periodo anterior”
- Eliminar `_CompareCard` y los cálculos previos de Consumo. No se pierde información en la pantalla de Consumo.

## FR-003 — Comparativo como insight
- `buildInsights` agrega un insight de gasto vs periodo anterior: “Gastos X% sobre/bajo el periodo anterior” con subtítulo `actual vs anterior`. Se mantiene dentro de los 3 insights principales.

## FR-004 — Compra de inversión sin doble conteo
- Cada lote manual de mercado crea una **transferencia** (`isTransfer=true`, `holdingId`, `importHash=LOT|<lotId>`, categoría “Inversiones”) por el costo: cantidad × precio + comisión.
- Editar/borrar el lote actualiza/elimina la misma transferencia. No cuenta como gasto/utilidad (no duplica); el efectivo baja y el costo de la inversión sube, manteniendo el patrimonio coherente. Dividendos siguen siendo ingreso real una sola vez.

## FR-005 — Estrategia de presupuesto dinámica
- Selector **Quincena actual / Mes actual**; los presupuestos se guardan con el período elegido (`Budget.period`).
- Ingreso base automático desde Consumo: **Ingreso bruto + Otros ingresos − Impuestos y deducciones = Ingreso neto**. Se muestran los cuatro valores.
- Una sola lista de categorías (sin repetidos): nombre, **Consumo** real del período, bucket (Nec/Gust/Aho) y **Presupuesto** editable. Las sugerencias 50/30/20 y 60/25/15 usan el consumo del período y el ingreso neto del período.
- Barras de distribución muestran el % actual vs el % recomendado; la porción de ahorro sin categoría se ofrece como Meta de Ahorro (quincenal o mensual).

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` limpio. Release por tag.
