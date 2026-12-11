# Feature Specification: UX de la vista Quincenal (Consumo)

**Feature Branch**: `014-ux-quincenal`
**Created**: 2026-12-11
**Status**: Draft
**Risk tier**: P3 (aditivo, presentación + tests; sin lógica de dinero/schema)

## Contexto

La pantalla **Quincenal** (pestaña "Consumo", `lib/features/quincenal/quincenal_screen.dart`,
944 líneas) es la superficie de uso diario para registrar y revisar movimientos.
Ya recibió parte del "estándar PR #1" (usa `LoadingState`, `ErrorState` y
`AnimatedProgressBar`), pero le faltan tres piezas del estándar de calidad:

1. No usa el `EmptyState` compartido: muestra tarjetas de texto plano para
   "sin datos/sin movimientos", sin ícono ni llamada a la acción.
2. Las cifras monetarias NO usan figuras tabulares, así que los decimales no
   quedan alineados en columnas (detalle fintech esperado).
3. El estado de carga es un spinner genérico (`LoadingState()`), no un esqueleto
   acorde al layout (como en Inicio).

Además, las abreviaturas de mes (`_monthNames` y `QuincenaUtils.quincenaLabel`)
están fijas en español y no respetan el idioma activo (es/en).

## Alcance

Solo **presentación y utilidades de formato** de la vista Quincenal. No cambia
cálculos (`SaldoCalculator`), modelos, schema Isar ni el pipeline de release. El
dinero sigue siendo `int amountBps` + `Decimal` (Art. V); los cambios son de
render.

## User Scenarios & Testing

### US1 — Estado vacío útil (P2)
Como usuario sin movimientos en el período, quiero ver un estado vacío claro con
un botón para agregar mi primer movimiento, en vez de una línea de texto seca.

**Acceptance**
1. Sin transacciones en el período, la sección de movimientos muestra un
   `EmptyState` con ícono, título localizado y una CTA "Agregar" que abre el
   modal de alta (`QuickAddModal`).
2. Con transacciones, el `EmptyState` no aparece y sí la lista agrupada por día.

### US2 — Cifras alineadas (P2)
Como usuario, quiero que los montos se lean en columnas alineadas (decimales
alineados) en tarjetas, desgloses y filas de movimiento.

**Acceptance**
1. Todo `Text` que muestra dinero (stats ingreso/gasto/utilidad, desglose por
   categoría y subcategoría, comparativa, tile de movimiento, neto del día)
   lleva `FontFeature.tabularFigures()` en su `TextStyle`.

### US3 — Esqueleto de carga (P3)
Como usuario, al abrir la vista quiero un esqueleto que refleje el layout
(cabecera, tarjeta de stats, lista) en lugar de un spinner centrado.

**Acceptance**
1. Mientras `_future` está en `waiting`, se muestra un esqueleto con bloques
   placeholder; al resolver, se reemplaza por el contenido.
2. El esqueleto no rompe el guardián l10n (sin literales en `Text('…')`).

### US4 — Mes localizado (P3)
Como usuario en inglés, quiero ver las abreviaturas de mes en inglés.

**Acceptance**
1. `QuincenaUtils.quincenaLabel` y la etiqueta del modo "Mes" respetan
   `languageCode` del locale activo (es → `Nov`, en → `Nov`/equivalente en).
   Comportamiento por defecto (sin parámetro) sigue siendo ES (compatibilidad
   con tests existentes).

## Requirements

- **FR-001**: La sección de movimientos MUST usar el widget compartido
  `EmptyState` cuando `filtered.isEmpty`, con CTA que invoca la apertura de alta.
- **FR-002**: Todo texto monetario de la vista MUST aplicar figuras tabulares.
- **FR-003**: El estado de carga MUST mostrar un esqueleto acorde al layout.
- **FR-004**: Las etiquetas de mes MUST localizarse por `languageCode` (es/en),
  conservando el default ES en `QuincenaUtils.quincenaLabel`.
- **FR-005**: Ningún cambio MUST introducir literales de UI sin `l10n`/`tr`
  (guardián `no_hardcoded_strings_test` debe quedar verde).
- **FR-006**: Los cálculos monetarios MUST permanecer en `Decimal`/`int bps`.

## Success Criteria

- **SC-001**: Test de widget: con 0 transacciones aparece el `EmptyState`
  (`quincenalNoMovements`) y la CTA "Agregar"; con ≥1 transacción no aparece.
- **SC-002**: Test de widget: existe al menos un `Text` monetario con
  `FontFeature(‘tnum’)` en la tarjeta de stats.
- **SC-003**: Test unitario: `quincenaLabel`/`monthAbbr` en ES y EN producen la
  abreviatura esperada.
- **SC-004**: `flutter analyze` = `No issues found!` y guardián l10n verde.

## Out of Scope

- Rediseño de la estructura de la pantalla o de la navegación de períodos.
- Cambios en `SaldoCalculator` o en cálculos.
- Nuevas pestañas, rutas o dependencias.
- Migraciones de schema.
