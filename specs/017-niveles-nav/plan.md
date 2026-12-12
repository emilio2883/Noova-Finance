# Plan: Niveles de funciones (017)

## Archivos
| Archivo | Cambio |
|---|---|
| `lib/shared/widgets/main_nav_bar.dart` | 2 tabs laterales → hubs Nivel 101 / Nivel Pro con bottom-sheet; helpers `_openHub`, `_HubItem`, `_inHub`. |
| `lib/features/settings/settings_screen.dart` | Nuevo grupo "Funciones Básicas". |
| `lib/features/settings/screens/settings_basic_screen.dart` | **Nuevo**: Préstamo/Metas/Suscripciones. |
| `lib/features/settings/screens/settings_general_screen.dart` | Quita Suscripciones y sección Finanzas/Préstamos. |
| `lib/core/router.dart` | Ruta `settings/basicas`. |
| `lib/l10n/app_{es,en}.arb` + regen | `navNivel101`, `navNivelPro`. |
| `test/l10n/phase_a_render_test.dart` | Aserciones de la barra → Nivel 101 / Nivel Pro. |
| `test/features/navigation/niveles_test.dart` | **Nuevo**: hubs + Funciones Básicas. |

## Decisiones
- Layout C (5 tabs): flancos de Inicio = hubs; Presupuestos+Metas dentro de Nivel 101.
- Menús como `showModalBottomSheet` (lista con icono + label → `context.go`).
- Reuse de l10n existente para ítems cuando aplica; `tr()`/`_tr()` para el resto.

## Gates
`flutter analyze` · suite completa · guardián l10n · `dart format`. Merge P2 →
release (flujo ágil; nota de release).
