# Plan de deuda técnica — Noova Finance (spec 057)

Estado de partida: `flutter analyze` 0 issues · ~510 tests · 246 archivos lib (~99k LOC).
Objetivo: reducir riesgo de regresiones, mejorar mantenibilidad y preparar Play Store.

## 1. Archivos "god" (dividir en widgets/servicios)
| Archivo | LOC | Acción |
|---|---|---|
| `features/quincenal/quincenal_screen.dart` | ~1,250 | Extraer tarjetas y `_groupExpenses` a `features/quincenal/widgets/*`. |
| `features/dashboard/dashboard_screen.dart` | ~830 | Extraer `UpcomingPaymentsCard`, `_LoansEntryCard`, `_InvestmentsCards`. |
| `features/investments/investments_screen.dart` | ~890 | Extraer secciones por tipo de holding. |
| `data/services/backup_service.dart` | ~916 | Separar serialización por colección (mappers) del IO. |
| `features/budgets/budget_strategy_screen.dart` | ~826 | Extraer pasos/estrategias a widgets. |
| `data/services/loan_calculator.dart` | ~723 | Extraer convenciones/base y tablas de amortización. |

Regla: mover código **sin cambiar comportamiento**, un archivo por PR, con test de humo (render).

## 2. Localización unificada
- Hoy conviven `l10n.*` (~947 usos) y `tr(context,'es','en')` (~180). Migrar los `tr()` a claves ARB;
  mantener `tr` solo como fallback temporal. Evita textos que se "escapan" del guardián.

## 3. Fechas deterministas
- ~161 usos de `DateTime.now()`. Introducir `Clock`/`nowProvider` inyectable (recurrentes, mapa de
  calor, presupuestos) para testear y evitar bugs de fin de mes/DST.

## 4. Manejo de errores
- ~26 `catch (_) {}` vacíos; los de `notification_capture_service` (6) deben al menos registrar
  (`debugPrint`) para no perder capturas silenciosamente.

## 5. Accesibilidad
- Solo 12 `Semantics` y 1 manejo de escala de texto. Auditar flujos clave y probar con `textScale`.

## 6. Lints y calidad
- Endurecer `analysis_options.yaml` de forma incremental (p.ej. `prefer_const_constructors`,
  `unawaited_futures`, `avoid_dynamic_calls`) y quitar `deprecated_member_use: ignore`.
- Añadir `--coverage` en CI (hecho) y fijar un umbral gradual (p.ej. 60% → 70%).

## 7. Dependencias
- ~91 paquetes desactualizados (majors: syncfusion 29→36, fl_chart, go_router, isar_community…).
  Plan: actualizar por lotes con CI verde; priorizar seguridad y compatibilidad de SDK.
- `excel` y `syncfusion_flutter_xlsio` son redundantes para XLSX; unificar.

## 8. Rendimiento / tamaño
- Publicar **AAB** (no APK universal) para Play: reduce descarga (~92→40–55 MB).
- Revisar `ref.invalidate(...)` dispersos (225) para evitar recálculos en cascada del dashboard.

## Orden sugerido
1) cobertura en CI (hecho) · 2) extraer 2–3 archivos god con tests · 3) unificar l10n de a poco ·
4) `Clock` inyectable · 5) lints incrementales · 6) upgrades de dependencias por lotes.

## Progreso
- [x] Cobertura en CI (spec 057).
- [x] `dashboard_screen`: extraído `UpcomingPaymentsCard` → `features/dashboard/widgets/upcoming_payments_card.dart` (833→617 LOC, spec 059).
- [x] `quincenal_screen`: extraído `MovementsSection` → `features/quincenal/widgets/movements_section.dart` (1251→905 LOC, spec 061).
- [ ] `quincenal_screen` (resto): extraer `_groupExpenses`/breakdowns (`_GroupedExpenses`, `_CompareCard`) cuando convenga.

