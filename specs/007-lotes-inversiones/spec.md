# Feature Specification: Lotes de compra en Inversiones › Mercado (Cambio 3)

**Feature Branch**: `007-lotes-inversiones`
**Created**: 2026-12-04
**Status**: Draft
**Input**: En **Inversiones › Mercado**, para cada **ticker** el usuario debe poder **AGREGAR / EDITAR / BORRAR LOTES** de compra (fecha, cantidad, precio por acción y comisión opcional). Varias compras del mismo ticker se **acumulan en el mismo activo** y el activo refleja el **costo promedio ponderado** (costo total, número de acciones y precio promedio), como en Yahoo Finance. El **modelo guarda los LOTES como entidad** (1..N por ticker), no un único costo; el agregado (cantidad/precio promedio) es derivado. El modelo debe quedar **preparado para FIFO / P&L realizado** en una spec futura, pero **no** se implementa FIFO en este cambio.

> Este documento es **solo especificación** (el *qué* y el *porqué*). Las decisiones técnicas
> (esquema Isar, algoritmo/redondeo exacto, estrategia de migración, wiring de UI, i18n) viven en
> `plan.md`, `data-model.md` y `adr/ADR-007-*.md`. Esta tarea (C3-T1) **no toca `lib/`**, **no crea
> rama** y **no** toca keystore/CI/Obtainium.

## Alcance

Este cambio introduce la **gestión de lotes de compra** por ticker dentro de **Inversiones › Mercado**
y el **cálculo del costo promedio ponderado** del activo a partir de sus lotes.

- **En alcance (v1)**:
  - **Alta / edición / borrado de lotes** por ticker (fecha, cantidad, precio por acción, comisión opcional).
  - **Acumulación** de varias compras del mismo ticker en un mismo activo.
  - **Costo promedio ponderado** visible: costo total, número de acciones y precio promedio por acción.
  - **Persistencia de los lotes como entidad** 1..N por ticker (no un único costo agregado).
  - **Recálculo** del agregado al agregar/editar/borrar lotes.
  - **Montos exactos** con `Decimal`/`amountBps` (nunca `double`/float en cálculo monetario).
  - **Migración Isar versionada y reversible**, compatible con los holdings existentes.
  - **i18n**: toda cadena **nueva** de este cambio se externaliza vía `AppLocalizations` (ARB es/en),
    **sin nuevos strings hardcodeados en español**.
- **Fuera de alcance (v1)**:
  - **Costo único** (reemplazar el modelo por un solo número): se descarta como modelo; los lotes son la
    fuente de verdad y el costo promedio es derivado.
  - **FIFO / P&L realizado** (ventas que consuman lotes y calculen ganancia/pérdida realizada):
    **preparado** en el modelo, **no implementado**.
  - **Cotizaciones en tiempo real** (ya existen por Finnhub/Cloudflare fuera de este cambio; no se tocan).
  - **Splits, dividendos, ajustes por acción**: fuera de v1.
  - **Multi-moneda real / conversión FX**: fuera de v1 (la app maneja USD/PAB 1:1).

### Glosario

- **Activo / Holding**: la posición de un ticker (colección Isar `Holding`). Hoy guarda un único
  `quantityBps`/`avgCostBps` agregado.
- **Lote (InvestmentLot)**: una **compra** concreta de un ticker: fecha, cantidad de acciones, precio por
  acción y comisión opcional. Un activo tiene **1..N** lotes.
- **Cantidad (quantityBps)**: número de acciones en diezmilésimas (4 decimales; admite fracciones,
  p. ej. 1.5 acciones = 15000).
- **Precio por acción (pricePerShareBps)**: precio unitario de la compra en diezmilésimas de la moneda.
- **Comisión (commissionBps)**: cargo de la operación en diezmilésimas; **opcional**, por defecto 0.
- **Costo del lote**: `cantidad × precioPorAcción + comisión` (en la moneda del activo).
- **Costo total**: suma de los costos de los lotes del activo.
- **Número de acciones**: suma de las cantidades de los lotes.
- **Costo promedio ponderado (precio promedio por acción)**: `costo total ÷ número de acciones`,
  redondeado a 4 decimales. Incluye las comisiones (consistente con "average cost" tipo Yahoo).
- **Agregado del activo**: la terna (costo total, nº de acciones, precio promedio) que el holding
  expone y que se **recalcula** desde los lotes.
- **Migración**: transformación versionada del esquema/datos locales (Isar) para pasar de "un único
  costo por activo" a "lotes 1..N + agregado derivado", y su reversión.

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Agregar lotes y ver el costo promedio ponderado (Priority: P1)

Como inversionista, quiero **agregar varias compras (lotes)** del mismo ticker —con fecha, cantidad,
precio y comisión opcional— y que la app **acumule** esas compras en el mismo activo y me muestre el
**costo total, el número de acciones y el precio promedio ponderado**, para saber mi costo real como en
Yahoo Finance.

**Why this priority**: Es el corazón del cambio. Sin alta de lotes ni recálculo del promedio, no hay
funcionalidad nueva.

**Independent Test**: En Inversiones › Mercado, abrir un ticker, **agregar 2 o más lotes** con precios
distintos y verificar que el activo muestra el **costo total = suma de costos**, **nº de acciones = suma
de cantidades** y **precio promedio = costo total ÷ acciones** (redondeado a 4 decimales, incluyendo
comisiones).

**Acceptance Scenarios**:

1. **Given** un ticker sin lotes, **When** agrego un primer lote (fecha, cantidad > 0, precio ≥ 0,
   comisión opcional), **Then** el activo refleja costo total = costo del lote, acciones = cantidad del
   lote y precio promedio = precio del lote (+ comisión prorrateada).
2. **Given** un ticker con un lote, **When** agrego un segundo lote con otro precio, **Then** el activo
   pasa a **acumular** ambos y el precio promedio se recalcula como **promedio ponderado por cantidad**.
3. **Given** un ticker con 2+ lotes, **When** consulto el resumen del activo, **Then** veo **costo total,
   nº de acciones y precio promedio** consistentes con `Σcostos`, `Σcantidades` y `Σcostos ÷ Σcantidades`.

---

### User Story 2 — Editar y borrar lotes con recálculo (Priority: P1)

Como inversionista, quiero **editar** o **borrar** un lote existente y que el activo **recalcule**
automáticamente costo total, número de acciones y precio promedio, para corregir capturas erróneas sin
rehacer todo el activo.

**Why this priority**: Sin edición/borrado el modelo de lotes sería de solo-escritura y quedaría
inutilizable ante errores.

**Independent Test**: Con 2+ lotes, **editar** la cantidad/precio/comisión de uno y verificar que el
agregado cambia de forma consistente; **borrar** un lote y verificar que el agregado se recalcula con los
lotes restantes; borrar **el último** lote deja el activo con 0 acciones y costo 0 (sin corromper datos).

**Acceptance Scenarios**:

1. **Given** un activo con 2+ lotes, **When** edito un lote (fecha/cantidad/precio/comisión), **Then** el
   agregado (costo total, acciones, precio promedio) se recalcula.
2. **Given** un activo con 2+ lotes, **When** borro un lote (con confirmación), **Then** el agregado se
   recalcula solo con los lotes restantes.
3. **Given** un activo con un único lote, **When** borro ese lote, **Then** el activo queda con 0
   acciones y costo 0, sin error ni datos huérfanos.

---

### User Story 3 — Exactitud monetaria con Decimal (nunca float) (Priority: P1)

Como equipo/contabilidad, quiero que **todos** los montos de lotes y del promedio se calculen y guarden
de forma **exacta** con `Decimal`/enteros en puntos base (`amountBps`, diezmilésimas), con una **regla de
redondeo explícita y probada**, para no acumular errores de punto flotante en el patrimonio.

**Why this priority**: Lo exige la **Constitución, Art. V** (dinero exacto; prohibido `double` en
cálculos monetarios). Es un requisito no negociable.

**Independent Test**: Tests unitarios del cálculo con casos que provoquen redondeo (p. ej. 3 acciones a
1/3, comisiones que generan fracciones) verifican que el resultado coincide con el valor exacto redondeado
a 4 decimales según la regla fijada, y que **no** se usa `double` en la cadena de cálculo.

**Acceptance Scenarios**:

1. **Given** una cantidad y un precio con 4 decimales, **When** se calcula el costo de un lote, **Then**
   el resultado es exacto en bps y no depende de aritmética `double`.
2. **Given** un promedio que **no** es representable exactamente a 4 decimales, **When** se calcula el
   precio promedio, **Then** se aplica la **regla de redondeo fijada** (half-up, alejado de cero, a 4
   decimales) y el test lo verifica en el dígito de redondeo.
3. **Given** comisiones distintas por lote, **When** se calcula el costo total y el promedio, **Then** las
   comisiones **se incluyen** en el costo y el promedio, con el mismo criterio para todos los lotes.

---

### User Story 4 — Migración versionada y reversible (compatibilidad con holdings existentes) (Priority: P2)

Como usuario existente (o equipo de release), quiero que actualizar a esta versión **no pierda ni corrompa**
mis inversiones actuales y que el cambio de esquema sea **versionado y reversible**, para poder actualizar
(o revertir) con seguridad.

**Why this priority**: Los datos de inversiones son valiosos y el cambio de modelo toca persistencia; la
compatibilidad hacia atrás y la reversibilidad son condición dura.

**Independent Test**: Abrir una base previa (holdings con `quantityBps`/`avgCostBps` y sin colección de
lotes) → tras la migración, cada holding de Mercado con cantidad>0 queda con **un lote inicial equivalente**
(cantidad y precio = los del holding, comisión 0), el agregado se preserva, y ningún dato se pierde. Revertir
la migración (downgrade) deja los holdings legibles por la versión anterior.

**Acceptance Scenarios**:

1. **Given** una base previa con holdings, **When** la nueva versión la abre por primera vez, **Then** se
   ejecuta la migración **una sola vez** (idempotente) creando los lotes iniciales y **preservando** el
   agregado de cada holding.
2. **Given** la migración aplicada, **When** la vuelvo a ejecutar (p. ej. reinicio), **Then** **no** duplica
   lotes ni altera el agregado.
3. **Given** la migración aplicada, **When** se revierte (downgrade), **Then** los holdings siguen siendo
   legibles/consistentes para la versión sin lotes (sin corrupción) y puede re-aplicarse sin duplicar.

---

### User Story 5 — i18n de las cadenas nuevas (Priority: P2)

Como equipo, quiero que **toda cadena nueva** de esta funcionalidad provenga de `AppLocalizations`
(claves ARB es/en), **sin nuevos strings hardcodeados en español**, para mantener la app bilingüe y
coherente con la infraestructura i18n ya existente (Cambio 4).

**Why this priority**: Requisito explícito del operador; evita reintroducir hardcode que el Cambio 4 acaba
de eliminar en las pantallas cubiertas.

**Independent Test**: Ejecutar la UI de lotes en `es` y en `en` y verificar que todas las cadenas nuevas
(labels de campos, botones, títulos, mensajes, confirmaciones) cambian de idioma y provienen del catálogo;
un test guardián confirma que no hay literales nuevos en español en los archivos tocados por este cambio.

**Acceptance Scenarios**:

1. **Given** el catálogo es/en cargado, **When** la UI de lotes se muestra en `es` / `en`, **Then** todas
   sus cadenas nuevas se renderizan en el idioma correspondiente desde el catálogo.
2. **Given** los archivos de UI tocados por este cambio, **When** se inspecciona su código, **Then** no
   contienen **nuevos** literales de texto en español (todo lo nuevo usa claves `AppLocalizations`).

---

### Edge Cases

- **Lote con cantidad 0 o negativa** → se rechaza (validación): la cantidad debe ser `> 0`.
- **Precio negativo** → se rechaza; precio `0` se admite (p. ej. acciones liberadas) pero se advierte.
- **Comisión negativa** → se rechaza; comisión ausente → se trata como `0`.
- **Borrar el último lote de un activo** → el activo queda con 0 acciones y costo 0 (no se borra el activo
  automáticamente; el usuario puede borrar el activo aparte).
- **Muchos lotes con redondeo acumulativo** → el **costo total** se mantiene como suma exacta de costos de
  lote (bps); el **precio promedio** es el único valor redondeado (a 4 decimales) y **no** se usa para
  reconstruir el costo total (evita deriva por redondeo).
- **Holdings existentes de modo `nav`/`manual`** → **no** son "Mercado"; la migración **no** crea lotes para
  ellos (los lotes aplican a `valuationMode == 'market'`).
- **Holding de Mercado sin cantidad ni costo** (quantityBps == 0 y avgCostBps == 0) → no se crea lote inicial.
- **Moneda**: se respeta la moneda del holding; no hay conversión FX en v1 (USD/PAB 1:1).
- **Base previa sin la nueva colección/campo** → migración aditiva; sin pérdida de datos.
- **Datos residuales de lotes en downgrade** → ignorados por la versión anterior; re-upgrade idempotente.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: En Inversiones › Mercado, por cada ticker el usuario MUST poder **agregar** lotes con
  **fecha, cantidad, precio por acción y comisión opcional**.
- **FR-002**: El usuario MUST poder **editar** un lote existente (fecha, cantidad, precio, comisión).
- **FR-003**: El usuario MUST poder **borrar** un lote existente, con **confirmación**.
- **FR-004**: Varios lotes del mismo ticker MUST **acumularse** en el mismo activo; el activo MUST exponer
  **costo total**, **número de acciones** y **precio promedio ponderado**.
- **FR-005**: El **precio promedio** MUST ser el **promedio ponderado por cantidad** del **costo total
  (incluyendo comisiones)** dividido por el número total de acciones, redondeado a 4 decimales con la regla
  fijada en `plan.md`.
- **FR-006**: Agregar, editar o borrar un lote MUST **recalcular** el agregado del activo de forma
  consistente.
- **FR-007**: Los **lotes** MUST persistirse como **entidad** (`InvestmentLot`) con relación **1..N** por
  activo/ticker; el agregado del holding MUST ser **derivado** de los lotes (no la fuente de verdad).
- **FR-008**: Todos los montos MUST calcularse y almacenarse de forma **exacta** con `Decimal`/enteros en
  puntos base (diezmilésimas); **prohibido `double`/float** en la cadena de cálculo monetario (Art. V).
- **FR-009**: El cambio de esquema MUST ser una **migración Isar versionada** (con versión de esquema
  persistida) y **reversible**, que **preserve** los holdings existentes creando un lote inicial equivalente
  para los activos de Mercado con cantidad/costo, y que sea **idempotente**.
- **FR-010**: El cambio MUST incluir **tests unitarios** del cálculo (promedio ponderado, redondeos y
  comisiones) y de la **migración** (creación de lote inicial, idempotencia, reversión).
- **FR-011**: El modelo MUST quedar **preparado para FIFO / P&L realizado** (granularidad por lote con fecha,
  cantidad, precio y comisión; orden por fecha; sin lógica FIFO en v1).
- **FR-012**: **Todas** las cadenas **nuevas** de esta funcionalidad MUST externalizarse vía
  `AppLocalizations` con claves **ARB es/en**; **prohibido** introducir nuevos literales de texto en español
  en el código (Art. i18n). Las cadenas preexistentes de Inversiones que no formen parte de lo nuevo quedan
  fuera de este cambio (fase b de i18n), pero **no** se deben **añadir** nuevas hardcodeadas.
- **FR-013**: El cambio MUST funcionar **100% offline**; no introduce dependencias de red.
- **FR-014**: El cambio **no** MUST tocar keystore/firma, pipeline de release ni Obtainium.

### Key Entities

- **InvestmentLot** (`@collection` Isar, nueva): una compra de un ticker. Atributos: `id`, `holdingId`
  (referencia al Holding, indexado), `ticker` (denormalizado), `purchaseDate`, `quantityBps`,
  `pricePerShareBps`, `commissionBps`, `currency`, `origin` (`'manual' | 'migrated'`), `createdAt`, y
  `remainingQtyBps` (reservado para FIFO futuro; en v1 = `quantityBps`). Todo monto en diezmilésimas.
- **Holding** (existente, `@collection`): la posición del ticker. Se mantiene con `quantityBps`/`avgCostBps`
  como **agregado derivado** de los lotes (caché materializada) para compatibilidad; `investedBps` pasa a
  reflejar el **costo total exacto** del activo de Mercado cuando tiene lotes.
- **CostoPromedioPonderado** (valor derivado, no persistido como entidad): terna
  {`totalCostBps`, `totalQuantityBps`, `avgPriceBps`} calculada por un servicio puro a partir de los lotes.
- **VersiónDeEsquema** (nueva, en `AppSettings`): entero que registra la versión aplicada, para ejecutar la
  migración versionada una sola vez y permitir la reversión.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Agregar **2+ lotes** del mismo ticker produce un agregado correcto: **costo total = Σ costos**,
  **nº de acciones = Σ cantidades** y **precio promedio = costo total ÷ acciones** (redondeado a 4
  decimales), verificado por test unitario.
- **SC-002**: **Editar** y **borrar** lotes **recalcula** el agregado de forma consistente, verificado por
  test; borrar el último lote deja el activo en 0 acciones/0 costo sin error.
- **SC-003**: **Cero** uso de `double`/float en el cálculo monetario de lotes y promedio exacto; los tests de
  redondeo (incluidas comisiones) pasan con el valor exacto esperado.
- **SC-004**: **Migración** de una base previa con holdings crea lotes iniciales equivalentes **sin pérdida
  de datos**, es **idempotente** y **reversible**, verificado por test.
- **SC-005**: **100%** de las cadenas **nuevas** provienen de `AppLocalizations` (ARB es/en); un **test
  guardián** confirma **cero** literales nuevos en español en los archivos tocados por este cambio.
- **SC-006**: **Cero regresiones**: la suite de pruebas existente sigue en verde y `flutter analyze` reporta
  0 issues.
- **SC-007**: La UI de lotes permite **AGREGAR / EDITAR / BORRAR** y muestra **Costo total, Acciones y
  Precio promedio** por ticker, verificado por test de widget.

## Assumptions

- Se interpreta "costo promedio ponderado como Yahoo Finance" como **promedio ponderado por cantidad** del
  costo (incluyendo comisiones) dividido por acciones; el **precio promedio mostrado** es la referencia, y el
  **costo total** se conserva como suma exacta de costos de lote (no se reconstruye desde el promedio).
- Los lotes aplican a activos de **Mercado** (`valuationMode == 'market'`); `nav`/`manual` no cambian su
  modelo en este cambio.
- La cantidad admite **fracciones** (hasta 4 decimales vía diezmilésimas).
- La comisión es **por lote**, opcional y se **incluye** en el costo del lote y en el promedio.
- La moneda del lote es la del activo; no hay conversión FX en v1.
- El **agregado del holding** sigue siendo la superficie que consumen los cálculos de portafolio existentes;
  se mantiene como caché derivada para compatibilidad y **exactitud** (costo total exacto vía `investedBps`).
- Las decisiones de **esquema exacto, algoritmo, redondeo, migración y wiring** se fijan en `plan.md`,
  `data-model.md` y `adr/ADR-007-*.md`.
- La app es **offline-first**; el cambio no requiere red.

## Out of Scope

- **FIFO / P&L realizado** (consumo de lotes en ventas, ganancia/pérdida realizada). Solo se **prepara** el
  modelo; la lógica va en spec futura.
- **Costo único** como modelo de datos (descartado en favor de lotes + agregado derivado).
- **Cotizaciones en tiempo real** (Finnhub/Cloudflare ya existen; no se modifican aquí).
- **Splits, dividendos y ajustes por acción** de los lotes.
- **Multi-moneda / conversión FX**.
- Externalización i18n del **resto** de cadenas preexistentes de Inversiones no relacionadas con lotes
  (fase b de i18n), salvo las que se toquen por necesidad; **no** se añaden hardcodes nuevos.
- Tocar `lib/` en esta tarea de planificación (C3-T1). No crear rama. No tocar keystore/CI/Obtainium.

## Clarifications

No hay ambigüedades bloqueantes: el modelo (lotes 1..N + agregado derivado), el alcance de campos
(fecha, cantidad, precio, comisión opcional), la exactitud Decimal/`amountBps`, la migración
versionada/reversible, la preparación para FIFO y la obligación i18n quedan fijados arriba. Las decisiones
técnicas (esquema, algoritmo/redondeo, estrategia de migración, wiring) se resuelven y justifican en
`plan.md`, `data-model.md` y `adr/ADR-007-*.md`. No se marcan `[NEEDS CLARIFICATION]`.
