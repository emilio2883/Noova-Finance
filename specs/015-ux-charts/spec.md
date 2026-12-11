# Feature Specification: UX de la vista Charts (Análisis)

**Feature Branch**: `015-ux-charts` · **Risk**: P3 (presentación + tests) · **Created**: 2026-12-11

## Contexto
`lib/features/charts/charts_screen.dart` (560 líneas) ya usa `LoadingState`,
`EmptyState`, `ErrorState` y meses localizados (`chartMonthJan…`). Faltan dos
piezas del estándar de calidad PR #1: **cifras tabulares** en montos y
**skeleton** de carga (aún spinner genérico).

## Alcance (aditivo, sin rediseño)
- **FR-001**: todo `Text` monetario de la vista (leyenda del donut y etiquetas de
  eje Y de las gráficas de línea y barras) MUST usar `FontFeature.tabularFigures()`.
- **FR-002**: el estado de carga MUST mostrar un skeleton acorde al layout
  (selector de período + 3 tarjetas) en vez de `LoadingState`.
- **FR-003**: no introducir literales de UI sin l10n (guardián verde).
- **FR-004**: sin cambios en cálculos `Decimal`/`int bps`, schema ni CI/firma.

## Success Criteria
- **SC-001**: test de widget: sin datos aparecen los EmptyState ("Sin gastos" /
  "Sin movimientos").
- **SC-002**: test de widget: con un gasto, la leyenda muestra el monto y algún
  `Text` monetario lleva `FontFeature('tnum')`.
- **SC-003**: `flutter analyze` limpio + guardián l10n verde.

## Out of Scope
- Rediseño de tarjetas/gráficas, cambios en `SaldoCalculator`, `comparatives*`
  (pertenece a dashboard), nuevas dependencias.
