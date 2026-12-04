# ADR-007 — Lotes como entidad (vs. costo único) y migración versionada/reversible

- **Estado**: Aceptado
- **Fecha**: 2026-12-04
- **Feature**: `007-lotes-inversiones` (Cambio 3)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI)
- **Relacionados**: `specs/007-lotes-inversiones/spec.md`, `plan.md`, `data-model.md`, Constitución (`Art. V`, `Art. III`, `Art. IV`, `Art. VI`), ADR-006 (i18n)

---

## 1. Contexto

En **Inversiones › Mercado**, el modelo actual (`lib/data/models/holding.dart`, HEAD `324bd37`) guarda por
ticker **un único** `int quantityBps` (acciones, diezmilésimas) y **un único** `int avgCostBps` (costo
promedio por acción). El `PortfolioCalculator` deriva el costo del portafolio de estos agregados
(`investedBps` o `quantityBps*avgCostBps/10^4`).

El operador pide poder **AGREGAR / EDITAR / BORRAR LOTES** de compra (fecha, cantidad, precio por acción,
comisión opcional), que las compras del mismo ticker se **acumulen** y que el activo muestre el **costo
promedio ponderado** (costo total, nº de acciones, precio promedio) tipo Yahoo Finance. Además exige:
**modelo firme = lotes como entidad (1..N)** dejando **preparado** FIFO/P&L futuro, montos **exactos**
(Decimal/`amountBps`, nunca float), y **migración Isar versionada y reversible** compatible con holdings
existentes.

Quedan por fijar tres decisiones de arquitectura que condicionan el modelo, la migración y la exactitud:

1. **Modelo**: ¿**lotes como entidad** (1..N) con agregado derivado, o **costo único** recalculado ("avg cost"
   puro) sin guardar compras individuales?
2. **Migración**: ¿cómo pasar de "un único agregado por holding" a "lotes 1..N" **sin pérdida**, de forma
   **versionada y reversible**, dado que Isar no tiene un sistema de migraciones nativo tipo SQL?
3. **Exactitud/redondeo**: cómo calcular el **costo promedio ponderado** con `Decimal`/bps de forma que no
   haya deriva de punto flotante ni de doble redondeo.

---

## 2. Decisión

### D1 — **Lotes como entidad** (1..N por ticker), con el agregado como **caché derivada**

Se modela `InvestmentLot` como `@collection` hija de `Holding` (FK `holdingId @Index`, índice compuesto
`(holdingId, purchaseDate)`). **El lote es la fuente de verdad.** Los campos `Holding.quantityBps`,
`avgCostBps` e `investedBps` se conservan pero pasan a ser **agregados derivados** (caché materializada)
recalculados por `HoldingLotsService` tras cada alta/edición/borrado.

- `quantityBps = Σ lote.quantityBps`
- `avgCostBps  = round4(Σ costo_lote ÷ Σ qty)` (precio promedio ponderado, incluye comisiones)
- `investedBps = Σ costo_lote` exacto (base de costo para P&L)

Se **descarta** el "costo único" como modelo (ver §3.1): no permite editar/borrar compras individuales,
imposibilita FIFO/P&L realizado futuro y degrada la trazabilidad.

### D2 — **Migración versionada de datos + esquema aditivo**, reversible

- La colección `InvestmentLot` y el campo `AppSettings.dbSchemaVersion` (int, default `0`) son cambios
  **aditivos** de Isar (no renombran/eliminan propiedades existentes) → Isar los aplica sin destruir datos.
- `MigrationRunner.run(isar)` (llamado en `main.dart` tras abrir Isar) lee `dbSchemaVersion` y aplica
  migraciones pendientes con **up/down** por versión. `LotsMigration` (V0→V1) crea, por cada `Holding` de
  Mercado con cantidad/costo y sin lotes, **un lote inicial** `origin='migrated'` equivalente
  (`purchaseDate=createdAt`, `qty=holding.quantityBps`, `price=holding.avgCostBps`, `commission=0`).
- **Idempotente** (chequeo "¿ya tiene lotes?" + versión) y **reversible**: el downgrade **no** borra holdings
  (la versión previa ignora `InvestmentLot` y lee los agregados preservados); el re-upgrade no duplica.

### D3 — **Exactitud con `Decimal`/bps y regla de redondeo única**

- Unidades: todo monto en **diezmilésimas (`int` bps)**. Cantidad = acciones ×10^4; precio = moneda ×10^4;
  comisión = moneda ×10^4.
- Costo del lote = `qtyD * priceD + commD` (Decimal exacto). Costo total = `Σ` exacto. `totalCostBps` =
  redondeo **half-up** a bps de esa suma. `avgPriceBps = round4(totalCost / totalQty)` (**half-up**, 4
  decimales). **Prohibido `double`** en la cadena.
- El **costo total** nunca se reconstruye desde el promedio redondeado (evita deriva). El P&L usa el costo
  total exacto (`investedBps`).

### D4 — **Preparado para FIFO/P&L** (sin implementarlo)

Granularidad por lote (fecha/cantidad/precio/comisión), orden por fecha vía índice, y campo reservado
`remainingQtyBps` (v1 = `quantityBps`). Una spec futura consumirá lotes al vender sin migración de esquema.

### D5 — **i18n de cadenas nuevas** (no es foco de este ADR, pero es decisión de alcance)

Todas las cadenas **nuevas** de lotes se externalizan vía `AppLocalizations` (ARB es/en); sin nuevos literales
en español (coherente con ADR-006). El resto de cadenas preexistentes de Inversiones queda en fase b de i18n.

---

## 3. Alternativas consideradas

### 3.1 Lotes como entidad (elegida) vs. costo único ("average cost" sin historial)

| Criterio | Lotes 1..N (elegida) | Costo único recalculado |
|----------|----------------------|--------------------------|
| Editar/borrar una compra concreta | **Sí**, por lote | **No** (solo el promedio; se pierde la compra) |
| Costo promedio ponderado correcto | **Sí** (derivado exacto) | Sí, mientras no haya que corregir |
| Trazabilidad (fecha/precio/comisión por compra) | **Sí** | **No** |
| Preparado para FIFO/P&L realizado | **Sí** (requisito del operador) | **No** (FIFO requiere lotes) |
| Complejidad de modelo | Media (colección + servicio) | Baja |
| Coste de migración | Un lote inicial por holding | Ninguno |

**Decisión**: **lotes como entidad**. El requisito del operador ("modelo firme = lotes; dejar preparado
FIFO") y la necesidad de editar/borrar compras **descartan** el costo único. El "coste" de complejidad se
mitiga con un único servicio de agregado y reutilizando `PortfolioCalculator` (que sigue leyendo el agregado).

### 3.2 Migración: versión de datos propia + esquema aditivo (elegida) vs. alternativas

| Criterio | Versión propia + aditivo (elegida) | Borrar y recrear DB | Solo aditivo sin versión | Librería externa de migración |
|----------|-------------------------------------|---------------------|--------------------------|-------------------------------|
| Sin pérdida de datos | **Sí** | **No** (destruye) | Sí (aditivo) pero sin control de pasos | Depende |
| Reversible | **Sí** (up/down) | No | No formal | Sí |
| Determinista/auditable | **Sí** (`dbSchemaVersion`) | — | No (sin orden) | Sí, pero dependencia extra |
| Complejidad | Baja | Baja pero destructiva | Baja | Alta / dependencia |

**Decisión**: versión de datos propia (`AppSettings.dbSchemaVersion`) + runner idempotente con up/down +
esquema Isar aditivo. **Nunca** borrar la DB. Evita dependencias y da control explícito del paso de datos.

### 3.3 Exactitud: `Decimal` + bps (elegida) vs. `double` vs. `int` crudo sin regla

- **`double`**: prohibido por Art. V (errores de representación; inadmisible en dinero).
- **`int` crudo sin regla de redondeo**: genera deriva al dividir para el promedio.
- **Elegida**: `Decimal` para el cálculo exacto + almacenamiento en `int` bps + **una** regla de redondeo
  half-up a 4 decimales, localizada en un servicio y probada. `totalCostBps` exacto (no reconstruido del
  promedio).

### 3.4 Agregado: conservarlo en `Holding` (elegida) vs. calcular siempre en runtime

- Conservar el agregado en `Holding` como **caché** permite: (a) no cambiar `PortfolioCalculator` ni la UI;
  (b) revertir sin pérdida (la versión previa lee el agregado); (c) P&L exacto vía `investedBps`.
- Calcular "siempre en runtime" obligaría a cambiar la firma del calculador y complicaría la reversibilidad.
- **Elegida**: caché derivada, mantenida por `HoldingLotsService`.

---

## 4. Consecuencias

### Positivas
- **Modelo correcto y trazable**: alta/edición/borrado por compra; costo promedio ponderado derivado exacto.
- **FIFO-ready** sin migración futura de esquema (solo lógica).
- **Exactitud (Art. V)**: `Decimal`/bps; una sola regla de redondeo; `totalCostBps` y `investedBps` exactos.
- **Compatibilidad**: `PortfolioCalculator` y la UI siguen funcionando (leen el agregado); la versión previa
  de la app sigue leyendo holdings tras downgrade.
- **Migración segura**: aditiva, idempotente, reversible, sin borrar datos.

### Negativas / costos
- **Más piezas**: colección `InvestmentLot`, `InvestmentCostCalculator`, `HoldingLotsService`,
  `MigrationRunner`/`LotsMigration`, `dbSchemaVersion`. Acotado y justificado.
- **Doble verdad aparente** (lotes + agregado en holding): se gobierna con la invariante "el agregado se
  recalcula siempre desde los lotes" (el lote es la verdad).
- **Regeneración** de `investment_lot.g.dart` y `app_settings.g.dart` (build_runner) y de `AppLocalizations`.
- **Respaldo**: `BackupService` hoy no incluye inversiones; se recomienda extenderlo a `InvestmentLot`
  (+`Holding`) o documentar follow-up (§5).

### Neutrales
- Lotes aplican solo a `valuationMode=='market'`; `nav`/`manual` no cambian.
- El campo `remainingQtyBps` (FIFO) no se usa en v1.

---

## 5. Notas de alcance y follow-ups

- **Fuera de v1**: FIFO/P&L realizado, cotizaciones en tiempo real, splits/dividendos, multi-moneda/FX.
- **Follow-up recomendado**: extender `BackupService` para incluir `InvestmentLot` (y `Holding`,
  `HoldingContribution`, `PriceSnapshot`) en `collections`/`_snapshot()`/restore y en el "borrar todo"; hoy no
  están y un restore no preservaría los lotes. Si se difiere, dejar ticket explícito.
- **i18n**: cadenas nuevas de lotes → `AppLocalizations`; resto de Inversiones → fase b (ADR-006).

---

## 6. Trazabilidad

- Requisitos: `spec.md` FR-001…FR-014, SC-001…SC-007.
- Modelo: `data-model.md` §2–§6 (InvestmentLot, agregados, versión, costo ponderado, golden).
- Implementación: `plan.md` §3 (dominio), §4 (UI), §5 (migración), §7 (i18n), §8 (archivos), §9 (constitución).
- Tests: `plan.md` §6 (cálculo, agregado, migración, UI, l10n).
- Constitución: `plan.md` §9 (Art. V/III/IV/VI/I-II).
