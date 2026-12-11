# Plan: UX Charts (015) — TDD

## Archivos
| Archivo | Cambio |
|---|---|
| `lib/features/charts/charts_screen.dart` | `_ChartsSkeleton`; `tabularFigures` en leyenda donut + ejes Y; quitar import `loading_state`. |
| `test/features/charts/charts_screen_test.dart` | **Nuevo**: EmptyState (sin gastos/movimientos) + tabulares en leyenda. |

## Decisiones
- Tabulares: `fontFeatures: [FontFeature.tabularFigures()]` en (1) leyenda del
  donut (`MoneyFormat.format`), (2) etiquetas de eje Y de línea y barras
  (`MoneyFormat.compact`). `FontFeature` lo exporta `material.dart`.
- Skeleton: `_ChartsSkeleton` con 4 bloques (selector + 3 tarjetas), sólo bloques
  (cero texto → l10n-safe), color `surfaceContainerHighest`.
- Meses ya localizados; no se toca.

## Tests (harness)
`ProviderScope` con fakes de `categoryRepoProvider`/`transactionRepoProvider`
(`implements` + `getAll`), `wrapL10n(..., theme: NoovaTheme.lightTheme)`, viewport
alto `1200x5000`.

## Gates
`flutter analyze` (0 issues) · `flutter test test/features/charts/charts_screen_test.dart`
· `flutter test test/l10n/no_hardcoded_strings_test.dart`.

## Salvaguardas
No tocar CI/firma; merge dispara release (flujo ágil: auto-merge P3 y cierre con
nota de release).
