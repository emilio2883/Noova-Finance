# Data Model — Lotes de compra (Cambio 3 · `007-lotes-inversiones`)

**Feature**: `007-lotes-inversiones`
**Fecha**: 2026-12-04 · **HEAD de referencia**: `324bd37`
**Estado**: Draft de diseño (no implementado)
**Documentos relacionados**: `spec.md`, `plan.md`, `adr/ADR-007-*.md`

> Esquema de datos para **lotes de compra** por ticker y del **agregado derivado** en `Holding`.
> Unidades monetarias: **diezmilésimas (bps = 1/10 000)** en enteros `int`. **Nunca `double`** (Art. V).
> Este documento describe el modelo; no es código de producción.

---

## 1. Resumen del modelo

```
Holding (existente, 1)
   │  id
   │  quantityBps   ← agregado DERIVADO (Σ lotes.quantityBps)
   │  avgCostBps    ← agregado DERIVADO (round4(Σ costo / Σ qty))
   │  investedBps   ← agregado DERIVADO (Σ costo exacto, bps)  [Mercado con lotes]
   │  valuationMode = 'market' | 'nav' | 'manual'
   ▼ 1..N
InvestmentLot (nueva colección)
      id
      holdingId   (FK lógica @Index → Holding.id)
      ticker      (denormalizado)
      purchaseDate
      quantityBps
      pricePerShareBps
      commissionBps
      currency
      origin = 'manual' | 'migrated'
      createdAt
      remainingQtyBps   (reservado FIFO futuro; v1 = quantityBps)
```

**Regla de oro:** el **lote es la fuente de verdad**; los campos agregados de `Holding`
(`quantityBps`, `avgCostBps`, `investedBps`) son una **caché materializada** que un servicio recalcula
tras cada alta/edición/borrado. Se conservan para **compatibilidad** con el `PortfolioCalculator` y la UI
existentes y para que la versión anterior de la app siga leyendo datos válidos tras un downgrade.

---

## 2. `InvestmentLot` (nueva colección Isar)

Archivo previsto: `lib/data/models/investment_lot.dart` (`@collection`, `part 'investment_lot.g.dart'`).

| Campo | Tipo Dart / Isar | Unidad | Obligatorio | Default | Descripción |
|-------|------------------|--------|-------------|---------|-------------|
| `id` | `Id` / `IsarType.long` | — | sí (auto) | `Isar.autoIncrement` | PK. |
| `holdingId` | `int` / `IsarType.long` **`@Index`** | — | sí | `0` | FK lógica a `Holding.id`. Índice para consultar lotes por activo. |
| `ticker` | `String` / `IsarType.string` | — | sí | `''` | Ticker denormalizado (UPPERCASE) para consultas/edición por ticker. |
| `purchaseDate` | `DateTime` / `IsarType.dateTime` | fecha | sí | `DateTime.now()` | Fecha de la compra (define el orden FIFO futuro). |
| `quantityBps` | `int` / `IsarType.long` | diezmilésimas de acción | sí | `0` | Acciones compradas (4 decimales; fracciones permitidas). `> 0`. |
| `pricePerShareBps` | `int` / `IsarType.long` | diezmilésimas de moneda | sí | `0` | Precio por acción. `>= 0`. |
| `commissionBps` | `int` / `IsarType.long` | diezmilésimas de moneda | sí | `0` | Comisión de la operación (opcional). `>= 0`. |
| `currency` | `String` / `IsarType.string` | — | sí | `'USD'` | Moneda del lote (hereda la del activo). |
| `origin` | `String` / `IsarType.string` | — | sí | `'manual'` | `'manual'` (alta de usuario) o `'migrated'` (creado por migración; identifica el lote inicial reversible). |
| `createdAt` | `DateTime` / `IsarType.dateTime` | fecha-hora | sí | `DateTime.now()` | Auditoría de creación del registro. |
| `remainingQtyBps` | `int` / `IsarType.long` | diezmilésimas de acción | sí | `0` | **Reservado para FIFO/P&L futuro.** En v1 el servicio lo mantiene `= quantityBps`. |

### 2.1 Índice

Se declara **índice compuesto** sobre `(holdingId, purchaseDate)` para listar los lotes de un activo
**ordenados por fecha** (requisito FIFO futuro):

```dart
@collection
class InvestmentLot {
  Id id = Isar.autoIncrement;

  @Index(composite: [CompositeIndex('purchaseDate')])
  int holdingId;

  String ticker;
  DateTime purchaseDate;
  int quantityBps;
  int pricePerShareBps;
  int commissionBps;
  String currency;
  String origin;          // 'manual' | 'migrated'
  DateTime createdAt;
  int remainingQtyBps;    // forward-compat FIFO; v1 = quantityBps
  // constructor con defaults...
}
```

> El `.g.dart` lo genera `build_runner`/`isar_generator` en la tarea de implementación. **No** se edita a
> mano. Registrar `InvestmentLotSchema` en `AppDatabase` (`lib/data/database.dart`) — ver §4.

### 2.2 Invariantes del lote

- `quantityBps > 0` (validado en UI y en servicio; no en el modelo para no impedir la migración de
  holdings preexistentes con cantidad 0 — la migración simplemente no crea lote en ese caso).
- `pricePerShareBps >= 0` y `commissionBps >= 0`.
- `holdingId` referencia un `Holding` existente de `valuationMode == 'market'`.
- `currency` ∈ {`USD`, `PAB`} (moneda del activo; sin FX).
- `remainingQtyBps == quantityBps` en v1 (no se consume hasta la spec FIFO).

---

## 3. `Holding` (existente) — campos agregados derivados

El modelo `lib/data/models/holding.dart` **no cambia de estructura** (no se añaden campos obligatorios al
holding). Cambia **su semántica** para los activos de Mercado:

| Campo | Antes | Después (activo Mercado con lotes) |
|-------|-------|------------------------------------|
| `quantityBps` | dato capturado manualmente | **Σ lotes.quantityBps** (recalculado) |
| `avgCostBps` | dato capturado manualmente | **round4(Σ costo lote ÷ Σ qty)** (precio promedio ponderado, incl. comisiones) |
| `investedBps` | capital aportado (nav/manual) | **Σ costo lote exacto (bps)** para Mercado con lotes (base de costo exacta para P&L) |
| `valuationMode` | `market`/`nav`/`manual` | sin cambio; los lotes aplican solo a `market` |

Motivo de conservar el agregado en `Holding`:
1. **Compatibilidad**: `PortfolioCalculator.compute` y la UI consumen `quantityBps`/`avgCostBps`/`investedBps`
   sin cambios de firma.
2. **Reversibilidad**: la versión anterior (sin `InvestmentLot`) sigue mostrando el activo correctamente.
3. **Exactitud**: `investedBps` guarda el **costo total exacto** (suma de costos de lote en bps), evitando
   que el P&L dependa del promedio redondeado.

> `nav`/`manual` **no** se ven afectados: no tienen lotes y conservan su lógica actual.

---

## 4. Registro en `AppDatabase` (`lib/data/database.dart`)

Añadir `InvestmentLotSchema` a la lista de `Isar.open([...])`:

```dart
_instance = await Isar.open(
  [
    TransactionSchema, CategorySchema, /* … */
    HoldingSchema, PriceSnapshotSchema, HoldingContributionSchema,
    InvestmentLotSchema,                 // <-- NUEVO
  ],
  directory: dir.path,
  name: 'noova_finance',
);
```

Añadir **colección aditiva**: Isar crea la nueva colección sin destruir las existentes. No hay renombrado
ni borrado de propiedades → **no** se requiere migración destructiva a nivel Isar. La migración **de datos**
(lotes iniciales) se ejecuta aparte (§5).

---

## 5. Versión de esquema y migración de datos

### 5.1 Versión persistida

Nuevo campo en `AppSettings` (aditivo, `int`):

| Campo | Tipo | Default | Descripción |
|-------|------|---------|-------------|
| `dbSchemaVersion` | `int` | `0` | Versión de esquema de datos aplicada. `0` = pre-lotes. Tras aplicar la migración de lotes = `1`. |

> `AppSettings` ya existe (id=0). El campo es aditivo: los registros previos lo leen con default `0`. Requiere
> regenerar `app_settings.g.dart` con `build_runner`.

### 5.2 Migración V0 → V1 ("crear lotes desde holdings", `LotsMigration`)

Servicio puro/determinista que corre **una vez** al arrancar (ver `plan.md` §migración):

| Paso | Acción |
|------|--------|
| 1 | Leer `AppSettings.dbSchemaVersion`. Si `>= 1`, **no hacer nada** (idempotente). |
| 2 | Para cada `Holding` con `valuationMode == 'market'` **y** (`quantityBps > 0` **o** `avgCostBps > 0`): si **no** tiene ya algún `InvestmentLot`, crear **un** lote inicial `origin='migrated'` con `purchaseDate = holding.createdAt`, `quantityBps = holding.quantityBps`, `pricePerShareBps = holding.avgCostBps`, `commissionBps = 0`, `currency = holding.currency`, `remainingQtyBps = holding.quantityBps`. |
| 3 | Recalcular el agregado del holding desde sus lotes (será idéntico al original por construcción) y fijar `investedBps = Σ costo` (base exacta). |
| 4 | Persistir `dbSchemaVersion = 1` en `AppSettings`. Todo dentro de una `writeTxn`. |

**Idempotencia**: el chequeo "¿este holding ya tiene lotes?" evita duplicados si se re-ejecuta. La versión
`>= 1` es el cortafuegos principal.

### 5.3 Reversión V1 → V0 (`LotsMigration.downgrade`)

| Paso | Acción |
|------|--------|
| 1 | No se borra ningún dato del holding (los agregados se conservan y son válidos para la versión sin lotes). |
| 2 | Opcional/limpieza: eliminar los lotes con `origin='migrated'` para dejar la base "como antes" (los lotes `'manual'` se conservan o se dejan, son inertes para la versión anterior). |
| 3 | Persistir `dbSchemaVersion = 0`. |

**Por qué es reversible sin pérdida**: la versión previa **ignora** la colección `InvestmentLot` y lee
`Holding.quantityBps/avgCostBps` que se mantienen correctos. Un **downgrade** deja la app antigua operativa;
un **re-upgrade** vuelve a ser idempotente (no duplica). Ver `adr/ADR-007-*.md` §D2.

### 5.4 Matriz de compatibilidad

| Estado de la base | Versión nueva (V1) | Versión previa (V0) |
|-------------------|--------------------|---------------------|
| Previa (V0, holdings sin lotes) | Migra: crea lotes iniciales; agregado intacto | Funciona (ya era su estado) |
| Migrada (V1, holdings + lotes) | Funciona | Funciona (ignora lotes; lee agregados) |
| Migrada y luego **revertida** (V0 con lotes residuales) | Re-migra idempotente | Funciona (ignora lotes) |

---

## 6. Entidad derivada `CostoPromedioPonderado` (no persistida)

Valor calculado por un servicio puro (`InvestmentCostCalculator`), nunca almacenado como fila:

| Campo | Tipo | Unidad | Cálculo |
|-------|------|--------|---------|
| `totalQuantityBps` | `int` | diezmilésimas de acción | `Σ lot.quantityBps` |
| `totalCostBps` | `int` | diezmilésimas de moneda | `round(Σ costo_lote)` donde `costo_lote = qty_bps·price_bps/10^8 + commission_bps` calculado con `Decimal` |
| `avgPriceBps` | `int` | diezmilésimas de moneda | `round4(totalCost / totalQuantity)` (half-up) ; `0` si `totalQuantity == 0` |
| `avgPrice` | `Decimal` | moneda | valor exacto antes de redondear (para display/tests) |
| `lotCount` | `int` | — | `Σ` de lotes |

Fórmulas exactas (todas con `Decimal`, ver `plan.md` §cálculo):

```
qty_d      = Decimal.fromInt(quantityBps)   * 10^-4
price_d    = Decimal.fromInt(pricePerShareBps) * 10^-4
comm_d     = Decimal.fromInt(commissionBps)    * 10^-4
cost_lote  = qty_d * price_d + comm_d          # Decimal exacto
totalCost  = Σ cost_lote
totalQty   = Σ qty_d
avgPrice   = totalQty == 0 ? 0 : totalCost / totalQty
```

Almacenaje en bps: `totalCostBps = (totalCost * 10^4).round()`; `avgPriceBps = (avgPrice * 10^4).round()`
(4 decimales). El **costo total** no se reconstruye desde `avgPriceBps` (evita deriva).

---

## 7. Ejemplo de datos (golden para tests)

Tres lotes del ticker `AAPL` (moneda USD):

| Lote | Fecha | quantityBps | price bps | price (dec) | commissionBps | cost_lote (dec) | cost_lote bps |
|------|-------|-------------|-----------|-------------|---------------|-----------------|---------------|
| 1 | 2026-01-10 | 100000 (10) | 1500000 (150.00) | 10×150 = 1500.00 | 0 | 1500.00 | 15000000 |
| 2 | 2026-02-15 | 50000 (5) | 1800000 (180.00) | 5×180 = 900.00 | 0 | 900.00 | 9000000 |
| 3 | 2026-03-01 | 25000 (2.5) | 2000000 (200.00) | 2.5×200 = 500.00 | 10000 (1.00) | 501.00 | 5010000 |

- `totalQuantityBps = 175000` (17.5 acciones)
- `totalCostBps = 29010000` ($2,901.00)
- `avgPrice = 2901.00 / 17.5 = 165.771428…` → `avgPriceBps = 1657714` (round4 half-up: `165.7714`)
- `avgPrice (dec) = 165.7714285714…` (exacto pre-redondeo)

Resultado que UI muestra: **Costo total $2,901.00 · 17.5 acciones · Precio promedio $165.7714**.

> Nota de redondeo: el precio promedio se muestra a 4 decimales; `totalCostBps` se mantiene exacto. El P&L
> del portafolio usa `investedBps = 29010000` (exacto).

---

## 8. Impacto en respaldo / borrado (hallazgo importante)

Verificado en `lib/data/services/backup_service.dart` (HEAD `324bd37`): la lista `collections` y el
`_snapshot()`/restore **no incluyen** `holdings`, `holdingContributions` ni `priceSnapshots`; el "borrar
todos los datos" tampoco los limpia. Por coherencia y para no perder lotes en backup/restore, el `plan.md`
incluye como **tarea de implementación recomendada/obligatoria** extender `BackupService` para incluir
`InvestmentLot` (y, de paso, `Holding`) o, como mínimo, documentar explícitamente que el respaldo de
inversiones queda fuera de este cambio con un follow-up. Ver `plan.md` §9 (riesgo) y ADR-007.

---

## 9. Preparación para FIFO / P&L realizado (sin implementarlo aquí)

El modelo deja "listo" FIFO sin lógica en v1:
- **Granularidad por lote** con `purchaseDate`, `quantityBps`, `pricePerShareBps`, `commissionBps`.
- **Orden determinista** por fecha vía índice `(holdingId, purchaseDate)`.
- **Campo `remainingQtyBps`** reservado para que una spec futura consuma lotes al vender, sin migración
  adicional de esquema (solo lógica).
- El **costo total exacto** (`investedBps`) permite calcular P&L realizado cuando existan ventas.

> **No** se implementa consumo FIFO, venta por lote, ni P&L realizado en este cambio (fuera de alcance).

---

## 10. Trazabilidad

- Requisitos: `spec.md` FR-001…FR-014, SC-001…SC-007.
- Algoritmo/redondeo/migración/wiring: `plan.md` §3–§9.
- Decisiones: `adr/ADR-007-*.md` (D1 lotes vs costo único, D2 migración, D3 exactitud/redondeo, D4 FIFO-ready).
