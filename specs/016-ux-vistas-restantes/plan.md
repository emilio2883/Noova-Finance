# Plan: UX vistas restantes (016)

## Archivos
| Archivo | Cambio |
|---|---|
| `lib/shared/ui/skeleton.dart` | Nuevo `ListSkeleton` reutilizable. |
| `lib/features/search/search_screen.dart` | `ListSkeleton` + `ErrorState` + `tabularFigures` (tile). |
| `lib/features/recurring/recurring_screen.dart` | `ListSkeleton` + `ErrorState` (fix `data!`) + `tabularFigures` (3). |
| `lib/features/goals/goals_screen.dart` | `ListSkeleton` + `EmptyState` + `tabularFigures` (5). |
| `lib/features/capture/capture_inbox_screen.dart` | `ListSkeleton` en carga. |
| `lib/l10n/app_{es,en}.arb` + regenerados | claves `searchLoadError`, `recurringLoadError`. |

## Decisiones
- `ListSkeleton`: filas (círculo + 2 líneas + valor), sólo bloques → l10n-safe.
- Recurring: `ErrorState` antes de `snap.data!` (evita crash en error).
- Import/Ajustes: sin cambios (no renderizan dinero; i18n ya aplicado).

## Gates
`flutter analyze` · `flutter test` (suite completa) · guardián l10n · `dart format`.
Merge P3 → release APK (flujo ágil, cierre con nota de release).
