# Plan técnico — Lotes en Inversiones › Mercado (Cambio 3 · `007-lotes-inversiones`)

**Feature**: `007-lotes-inversiones`
**Spec fuente**: `specs/007-lotes-inversiones/spec.md`
**Fecha**: 2026-12-04 · **Rama de trabajo**: `main` (no se crea branch; solo artefactos en `specs/007-…/`)
**Estado**: Draft de diseño (no implementado)
**ADR asociado**: `specs/007-lotes-inversiones/adr/ADR-007-lotes-vs-costo-unico.md`
**Modelo de datos**: `specs/007-lotes-inversiones/data-model.md`
**HEAD de referencia**: `324bd37` (`feat(i18n): idioma ES/EN …`). `git status` limpio al iniciar C3-T1.

> Documento del **cómo**. **No contiene código de producción.** La implementación se ejecuta en la tarea
> posterior (C3-T2, `noova-ui`/`noova-core`) siguiendo este plan y el ciclo TDD (Art. III). Esta tarea
> (C3-T1) **no toca `lib/`**, **no crea rama** y **no** toca keystore/CI/Obtainium.

---

## 1. Objetivo

Entregar la **gestión de lotes de compra** por ticker en **Inversiones › Mercado** (alta/edición/borrado de
lotes con fecha, cantidad, precio por acción y comisión opcional) y el **costo promedio ponderado** derivado
(costo total, nº de acciones, precio promedio), con:
- **lotes como entidad** (1..N por ticker) — fuente de verdad;
- **cálculo exacto con `Decimal`/`amountBps`** (nunca `double`);
- **migración Isar versionada y reversible** compatible con holdings existentes;
- **i18n** de todas las cadenas nuevas vía `AppLocalizations`;
- modelo **preparado para FIFO/P&L** (sin implementarlo).

Alcance/edge-cases/out-of-scope se heredan literalmente de `spec.md`.

---

## 2. Hallazgos de inspección (estado actual verificado, HEAD `324bd37`)

> `graphify` **no está disponible** en el entorno (no está en `PATH`; solo se menciona en `AGENTS.md:25`
> como fuente de verdad deseada). El análisis de impacto se hizo por **inspección directa** de `lib/` y
> `test/` con `ripgrep`/lectura de archivos. La implementación puede re-verificar con
> `graphify query/affected` si el binario está disponible.

| # | Archivo / zona | Hallazgo relevante (verificado) |
|---|----------------|---------------------------------|
| 1 | `lib/data/models/holding.dart` | `@collection Holding` guarda **un único** `int quantityBps` (diezmilésimas) y `int avgCostBps`. No existe noción de lotes. Campos `valuationMode` = `'market'|'nav'|'manual'`, `investedBps`, `navBps`, `manualValueBps`. Es el activo por ticker. |
| 2 | `lib/data/models/holding.g.dart` | Generado por `isar_generator` v`3.1.0+1`; `HoldingSchema` con 14 propiedades. **Añadir colección/campo exige `build_runner`**. |
| 3 | `lib/data/services/portfolio_calculator.dart` | `PortfolioCalculator.compute(holdings, prices)` (puro): `costBasis = investedBps>0 ? investedBps : quantityBps*avgCostBps ~/ 10000`; `marketValue = quantityBps*priceBps ~/ 10000`. Usa **int bps** (Decimal-safe). Consumirá el agregado del holding sin cambios de firma. |
| 4 | `lib/data/models/holding_contribution.dart` | Ya existe una entidad 1..N por holding (`HoldingContribution`) con `@Index() holdingId`, `amountBps`, `unitsBps`, `navBps`. **Es el precedente exacto** de patrón para `InvestmentLot` (colección hija con FK indexada). Pero es para `nav` (aportes), no para compras de Mercado. |
| 5 | `lib/data/repositories/holding_repo.dart` / `holding_contribution_repo.dart` | Repos simples sobre `Isar` (`getAll/getById/insert/update/delete` y `byHolding(holdingId)`). Molde para `InvestmentLotRepository` (`byHolding` ordenado por fecha). |
| 6 | `lib/data/providers.dart` | `holdingsProvider` (FutureProvider<List<Holding>>), `latestPricesProvider`, `portfolioProvider` (compute). `holdingRepoProvider`, `holdingContributionRepoProvider`. Punto donde añadir `investmentLotRepoProvider`, `holdingLotsProvider(holdingId)` y el servicio de costo. |
| 7 | `lib/features/investments/investments_screen.dart` (762 l.) | Pantalla **Inversiones/Mercado**: FAB `Agregar activo`, lista de `POSICIONES`, `PopupMenu` por activo (`Editar`/`Eliminar`/nav/manual), muestra `uds · precio · peso` y P&L. **Todos los strings están hardcodeados en español** (fase b de i18n). Aquí se añade la UI de **lotes** y el **resumen costo total/acciones/precio promedio**. |
| 8 | `lib/features/investments/investment_editor_sheet.dart` (415 l.) | Editor de `Holding` (market/nav/manual). En modo `market` captura `Cantidad` + `Costo prom./ud` y **persiste directamente** `quantityBps`/`avgCostBps`. Debe pasar a: en modo `market`, **gestionar lotes** (o invitar a gestionarlos) y **derivar** el agregado. Contiene validación con `DecimalUtils.tryParse` y `_bps()` = `tryParse(...).shift(4)`. |
| 9 | `lib/features/investments/investment_actions.dart` (235 l.) | Acciones `updateNavValue`, `updateManualValue`, `registerContribution`. Patrón de diálogos con `DecimalUtils`. **No** hay nada de lotes de Mercado. |
| 10 | `lib/core/utils/decimal_utils.dart` | `tryParse` (tolera comas), `round2`, `round4` (`Decimal.round(scale:4)`), `toBps` (`shift(4).toBigInt().toInt()`), `fromBps`. **Base exacta** para el cálculo; reutilizar, no reinventar. |
| 11 | `lib/core/utils/money_format.dart` | `MoneyFormat.format(Decimal)` → `$1,234.56` (2 decimales, `en_US`). Usar para display de montos (NO para cálculo). |
| 12 | `lib/data/database.dart` | `Isar.open([...])` con 11 schemas (incluye `HoldingSchema`, `HoldingContributionSchema`). **Añadir `InvestmentLotSchema`** aquí. Sin versión de esquema app (Isar abre aditivo). |
| 13 | `lib/data/models/app_settings.dart` | `@collection AppSettings` (id=0). Tiene `themeMode`, `localeMode` (Cambio 4). **No** hay `dbSchemaVersion`. Se añade (aditivo) para la migración versionada. |
| 14 | `lib/main.dart` | Arranque: `AppDatabase.instance` → `RecurringGenerator`, `SavingsGoalRepository`, `SettingsRepository.get()`, `AppFlags`… Punto para **ejecutar la migración** de lotes una vez, tras abrir Isar y antes de montar la UI. |
| 15 | `lib/data/services/backup_service.dart` | `collections` y `_snapshot()`/restore **no incluyen** `holdings`/`holdingContributions`/`priceSnapshots`; el "borrar todo" no los limpia. **Riesgo**: los lotes no se respaldarían. Ver §9 (riesgo) — se recomienda extender backup a `InvestmentLot` (+`Holding`). |
| 16 | `lib/l10n/app_es.arb` / `app_en.arb` + `l10n.yaml` | i18n **ya existe** (ARB es/en, `AppLocalizations`, `generate: true`, `synthetic-package: false`). Hoy hay claves `dashInvestments`/`dashInvestment*` pero **ninguna** de la pantalla Inversiones ni de lotes. Las nuevas claves van aquí (§7). |
| 17 | `test/data/portfolio_calculator_test.dart` | Ya testea `PortfolioCalculator` con `Holding` + `PriceSnapshot` en bps. **No** hay tests de lotes ni de migración. Molde para `investment_cost_calculator_test.dart`. |
| 18 | Conteo de tests | `test/` actual: ~181 tests en la suite (≈172 llamadas `test(`/`testWidgets(` detectadas por grep; el runner reporta ~181). La suite debe seguir verde (SC-006). |

### 2.1 Consecuencia de impacto

- Cambio **centrado en dominio de inversiones + persistencia + UI de Mercado**. Toca cálculo monetario →
  **Art. V** aplica de lleno (todo bps/Decimal, cero `double`).
- **Riesgo principal**: (a) compatibilidad/ pérdida de datos al migrar holdings; (b) exactitud/redondeo del
  promedio; (c) deriva entre "costo total exacto" y "promedio redondeado"; (d) romper `PortfolioCalculator`
  o la UI existente al cambiar la semántica de `quantityBps/avgCostBps`. Mitigaciones §3–§9.
- **No** se tocan `nav`/`manual`, ni cotizaciones, ni keystore/CI/Obtainium.

---

## 3. Arquitectura de dominio (modelo + servicio puro + repos + providers)

### 3.1 Modelo `InvestmentLot` (nueva colección)

Esquema completo en `data-model.md` §2. Resumen: `id`, `holdingId @Index(composite:[holdingId,purchaseDate])`,
`ticker`, `purchaseDate`, `quantityBps`, `pricePerShareBps`, `commissionBps`, `currency`, `origin`
(`'manual'|'migrated'`), `createdAt`, `remainingQtyBps` (forward-compat FIFO). Todo monto `int` bps.

### 3.2 Servicio puro `InvestmentCostCalculator` (sin Flutter, testeable)

Nuevo `lib/data/services/investment_cost_calculator.dart`. API:

```dart
class LotCost {
  final int totalQuantityBps;  // Σ qty
  final int totalCostBps;      // Σ costo_lote (exacto, bps)
  final int avgPriceBps;       // round4(totalCost / totalQty), 0 si qty==0
  final Decimal avgPrice;      // exacto pre-redondeo (display/tests)
  final int lotCount;
}

class InvestmentCostCalculator {
  /// Cálculo exacto con Decimal. NUNCA usa double.
  static LotCost compute(Iterable<InvestmentLot> lots) { ... }
}
```

**Algoritmo (exacto, Decimal):**

```
totalCostD = Decimal.zero
totalQtyD  = Decimal.zero
n = 0
for lot in lots:
  qtyD   = Decimal.fromInt(lot.quantityBps).shift(-4)         # acciones
  priceD = Decimal.fromInt(lot.pricePerShareBps).shift(-4)    # precio/acción
  commD  = Decimal.fromInt(lot.commissionBps).shift(-4)       # comisión
  costD  = qtyD * priceD + commD                              # costo del lote (incluye comisión)
  totalCostD += costD
  totalQtyD  += qtyD
  n += 1
avgPriceD  = totalQtyD == 0 ? Decimal.zero : totalCostD / totalQtyD
totalCostBps = DecimalUtils.roundBps(totalCostD)              # (totalCostD * 10^4).round() half-up
avgPriceBps  = DecimalUtils.round4(avgPriceD).shift(4).toBigInt().toInt()
```

### 3.3 Regla de redondeo (fijada y probada)

- **Precisión de almacenaje**: 4 decimales (bps = diezmilésimas).
- **Redondeo**: **half-up (alejado de cero)** a 4 decimales, vía `Decimal.round(scale: 4)` de
  `package:decimal`. Se **verifica en tests** con valores `.xxxx5` para anclar el comportamiento.
- **`totalCostBps`** = suma exacta de costos de lote redondeada al bps (la suma se hace en `Decimal`; el
  redondeo final es a entero bps). **No** se reconstruye desde el promedio.
- **`avgPriceBps`** = `round4(totalCost / totalQty)` → se convierte a bps.
- **Comisiones**: se suman **dentro** del costo de cada lote; por tanto entran al `totalCostBps` y al
  `avgPrice`
  (criterio uniforme, tipo "average cost" de Yahoo).
- **Cantidad 0**: si `totalQty == 0` → `avgPriceBps = 0`, `totalCostBps = Σ comisiones` (o 0 si no hay).

> Añadir a `decimal_utils.dart` un helper `roundBps(Decimal) => (value.shift(4)).round(scale:0)...` si se
> desea centralizar; o implementarlo en el servicio. Mantener la regla en **un solo lugar**.

### 3.4 Servicio de agregado `HoldingLotsService` (mutaciones + recálculo)

Nuevo `lib/data/services/holding_lots_service.dart` (o métodos del repo). Responsable de mantener coherente
lote ↔ holding en cada mutación, **en una sola `writeTxn`**:

- `addLot(holdingId, lot)` → inserta lote (`origin='manual'`, `remainingQtyBps=qty`), recalcula agregado.
- `updateLot(lot)` → actualiza, recalcula agregado del holding.
- `deleteLot(lotId)` → borra, recalcula agregado (0 acciones/0 costo si no quedan lotes).
- `recomputeHolding(holdingId)` → lee lotes, `InvestmentCostCalculator.compute`, y escribe en el holding:
  - `quantityBps = totalQuantityBps`
  - `avgCostBps  = avgPriceBps`
  - `investedBps = totalCostBps` (base de costo exacta para P&L) — solo si `lotCount > 0`.
- Invariante: `Holding.quantityBps/avgCostBps` **siempre** igual a lo derivado; el lote es la verdad.

> `PortfolioCalculator` **no cambia**: al usar `investedBps` (costo exacto) y `quantityBps` (Σ) del holding,
> el P&L del portafolio queda exacto sin tocar su firma. Documentar esta dependencia en el PR de T2.

### 3.5 Repos y providers

- `lib/data/repositories/investment_lot_repo.dart`: `insert`, `update`, `delete`, `getById`,
  `byHolding(holdingId)` (**ordenado por `purchaseDate`** asc), `getAll`.
- `lib/data/providers.dart`:
  - `investmentLotRepoProvider = FutureProvider<InvestmentLotRepository>`.
  - `holdingLotsProvider = FutureProvider.family<List<InvestmentLot>, int>((ref, holdingId) …)`.
  - `holdingCostProvider` o exponer el agregado desde `holdingsProvider` (ya recalculado al invalidar).

---

## 4. Wiring de UI (Inversiones › Mercado)

### 4.1 Resumen de superficies

1. **Lista de posiciones** (`investments_screen.dart`): en cada activo de Mercado, la subtitle pasa a
   mostrar **acciones · precio promedio · costo total** (derivados) y un acceso a **Lotes**.
2. **Hoja/Sección "Lotes"** del ticker: lista los lotes (fecha, cantidad, precio, comisión, costo del lote),
   con **AGREGAR / EDITAR / BORRAR** y el **resumen** (Costo total · Acciones · Precio promedio).
3. **Editor de lote** (nuevo `investment_lot_editor_sheet.dart`): campos fecha, cantidad, precio por acción,
   comisión; validación con `DecimalUtils.tryParse`; guardado vía `HoldingLotsService`.

### 4.2 Cambios en `investment_editor_sheet.dart` (modo market)

Hoy captura `Cantidad` + `Costo prom./ud` y escribe `quantityBps/avgCostBps` directo. Nuevo comportamiento:
- En modo `market`, esos dos campos se **sustituyen** por la gestión de lotes (o un botón "Gestionar lotes"
  que abre la hoja de lotes). El holding de Mercado **no** se edita a mano en cantidad/costo; se **deriva**.
- Al crear un activo de Mercado nuevo, se puede pedir el **primer lote** (fecha/cantidad/precio/comisión) para
  no dejar un activo de Mercado sin lotes.
- Los modos `nav`/`manual` **no cambian**.

### 4.3 Detalle de la UI de lotes (estados)

- **Vacío**: "Aún no hay lotes. Agrega la primera compra." + botón **Agregar lote**.
- **Lista**: cada lote muestra fecha, `qty` acciones, precio, comisión (si > 0) y costo del lote; acciones
  Editar/Borrar.
- **Resumen** (siempre visible con ≥1 lote): **Costo total**, **Acciones**, **Precio promedio**.
- **Borrar**: diálogo de confirmación ("¿Borrar este lote? El costo promedio se recalculará.").
- Tras cada mutación: `ref.invalidate(holdingsProvider)`, `portfolioProvider`, `dashboardProvider` y el
  `holdingLotsProvider(holdingId)`.

### 4.4 Presentación de montos

- Montos: `MoneyFormat.format(DecimalUtils.fromBps(bps))` (2 decimales).
- Acciones: mostrar con hasta 4 decimales desde `DecimalUtils.fromBps(quantityBps)` (usar `Decimal`, **no**
  `quantityBps/10000` con `double`). Si se requiere `toStringAsFixed`, hacerlo sobre `Decimal` (p. ej.
  `DecimalUtils.fromBps(q).toStringAsFixed(4)` o `round4`) para no introducir `double` en la cadena.
- **Prohibido**: usar `(quantityBps / 10000)` (división `double`) para **calcular** montos nuevos. Para
  **display** de acciones se permite formatear el `Decimal` derivado.

---

## 5. Migración Isar versionada y reversible

### 5.1 Versión persistida

Añadir `int dbSchemaVersion` (default `0`) a `AppSettings` (aditivo; regen `app_settings.g.dart`). Ver
`data-model.md` §5.1.

### 5.2 Runner de migración

Nuevo `lib/data/migrations/migration_runner.dart` + `lots_migration.dart`:

```dart
class MigrationRunner {
  static Future<void> run(Isar isar) async {
    final settings = (await isar.appSettings.get(0)) ?? AppSettings();
    var v = settings.dbSchemaVersion;
    if (v < 1) { await LotsMigration.upgrade(isar); v = 1; }
    // futuros: if (v < 2) { MigrationV2.upgrade(...); v = 2; }
    if (settings.dbSchemaVersion != v) {
      settings.dbSchemaVersion = v;
      await isar.writeTxn(() => isar.appSettings.put(settings));
    }
  }
}
```

Se llama en `lib/main.dart` **justo después** de `final isar = await AppDatabase.instance;` y **antes** de
generar recurrentes/leer settings de UI. Es idempotente y barato cuando `dbSchemaVersion >= 1`.

### 5.3 `LotsMigration.upgrade` (V0→V1)

- Para cada `Holding` con `valuationMode == 'market'` y (`quantityBps > 0` **o** `avgCostBps > 0`): si **no**
  tiene `InvestmentLot`, crear uno `origin='migrated'`, `purchaseDate = holding.createdAt`,
  `quantityBps = holding.quantityBps`, `pricePerShareBps = holding.avgCostBps`, `commissionBps = 0`,
  `currency = holding.currency`, `remainingQtyBps = holding.quantityBps`.
- Recalcular agregado del holding (será idéntico) y fijar `investedBps = Σ costo` exacto.
- `dbSchemaVersion = 1`. Todo en `writeTxn`.

### 5.4 `LotsMigration.downgrade` (V1→V0)

- **No** borra holdings. Limpieza opcional: borrar lotes `origin='migrated'` (los `'manual'` quedan inertes
  para la versión anterior). `dbSchemaVersion = 0`.
- Reversible porque la versión previa **ignora** `InvestmentLot` y lee los agregados preservados en `Holding`.

### 5.5 Estrategia de esquema Isar

- **Colección nueva** (`InvestmentLot`) + **campo nuevo** (`AppSettings.dbSchemaVersion`) = cambios
  **aditivos**; Isar los aplica sin destruir datos.
- **No** se renombran/eliminan propiedades de `Holding` → no rompe lecturas previas.
- La "versión" (`dbSchemaVersion`) es **de datos**, no de Isar; gobierna la migración **de lotes** y permite
  up/down. Ver ADR-007 §D2.

### 5.6 Respaldo (guardrail)

Extender `BackupService` para incluir `InvestmentLot` (y idealmente `Holding`) en `collections`,
`_snapshot()` y restore; o documentar follow-up explícito si se difiere. **Recomendado incluirlo** para no
perder lotes en backup/restore (`data-model.md` §8).

---

## 6. Plan de tests (TDD: rojo → verde) — Art. III

### 6.1 Unit — cálculo exacto (`test/data/investment_cost_calculator_test.dart`)

| Test | Verifica |
|------|----------|
| 1 lote: `qty=10, price=150` → `totalCostBps=15000000`, `avgPriceBps=1500000` | caso base (**SC-001**) |
| 2+ lotes distinto precio → `totalCost=Σ`, `qty=Σ`, `avg=ponderado` (golden `data-model.md` §7) | acumulación (**US1/SC-001**) |
| comisión por lote incluida en costo y promedio (lote 3 del golden) | comisiones (**US3/SC-003**) |
| redondeo half-up en `.xxxx5` (p.ej. `totalCost/totalQty` termina en 5 en el 5.º decimal) | regla de redondeo (**SC-003**) |
| fracciones de acción (`1.5`, `2.5`) | cantidad fraccionaria |
| `qty=0` → `avgPriceBps=0`, sin división por cero | edge |
| **golden completo** `data-model.md` §7: `totalCostBps=29010000`, `avgPriceBps=1657714` | ancla numérica (**SC-001**) |
| (guardián) el servicio no importa `dart:math`/no usa `double` en cálculo (revisión de código) | Art. V (**SC-003**) |

### 6.2 Unit — agregado `HoldingLotsService` (`test/data/holding_lots_service_test.dart`)

Con Isar temporal (`Isar.getInstance` en memoria / `Isar.open(temp)`):

| Test | Verifica |
|------|----------|
| `addLot` 2 veces → holding `quantityBps/avgCostBps/investedBps` recalculados | **US1/SC-001** |
| `updateLot` → agregado recalculado | **US2/SC-002** |
| `deleteLot` (quedan lotes) → agregado recalculado; (último lote) → 0/0 | **US2/SC-002** |
| `investedBps == totalCostBps` exacto (no `qty*avg`) | exactitud P&L (**SC-003**) |

### 6.3 Unit — migración (`test/data/lots_migration_test.dart`)

| Test | Verifica |
|------|----------|
| base con holding market qty/avg → `upgrade` crea 1 lote `origin='migrated'` equivalente; agregado intacto | **US4/SC-004** |
| `upgrade` 2 veces → **no** duplica (idempotente) | **SC-004** |
| holding market qty=0/avg=0 → **no** crea lote | edge |
| holding nav/manual → **no** crea lote | edge |
| `downgrade` → holdings legibles, `dbSchemaVersion=0`; re-`upgrade` idempotente | reversibilidad (**SC-004**) |

### 6.4 Widget — UI de lotes (`test/features/investments/lots_ui_test.dart`)

| Test | Verifica |
|------|----------|
| abrir activo Mercado → ver resumen Costo total/Acciones/Precio promedio | **SC-007** |
| agregar 2+ lotes por UI → resumen actualizado | **US1/SC-007** |
| editar lote → resumen actualizado | **US2** |
| borrar lote (confirmación) → resumen actualizado | **US2** |
| estado vacío con CTA "Agregar lote" | UX |
| validaciones (qty≤0, precio<0, comisión<0) muestran error i18n | **US3** |

### 6.5 i18n — carga es/en + guardián (`test/l10n/investments_lots_l10n_test.dart`)

| Test | Verifica |
|------|----------|
| UI de lotes en `es` → textos ES del catálogo | **US5/SC-005** |
| UI de lotes en `en` → textos EN | **US5/SC-005** |
| guardián: archivos nuevos/tocados de UI de lotes sin literales nuevos en español (whitelist: formatos `$ `, `0.00`) | **SC-005** |

> Los tests de widget deben envolver con `AppLocalizations.localizationsDelegates`/`supportedLocales`
> (helper `test/support/l10n.dart` si aplica — ya existe infra de Cambio 4).

### 6.6 Matriz de trazabilidad

| Requisito | Test(s) |
|-----------|---------|
| FR-001/002/003 (ADD/EDIT/DELETE) | §6.4 |
| FR-004/005 (agregado/promedio ponderado) | §6.1, §6.2 |
| FR-006 (recálculo) | §6.2, §6.4 |
| FR-007 (lotes entidad 1..N) | §6.2, `data-model.md` |
| FR-008 (Decimal, no float) | §6.1, revisión código |
| FR-009 (migración versionada/reversible) | §6.3 |
| FR-010 (tests) | §6.1–6.5 |
| FR-011 (FIFO-ready) | `data-model.md` §9 (revisión) |
| FR-012 (i18n) | §6.5 |
| FR-013 (offline) | revisión (sin red) |
| FR-014 (no keystore/CI) | revisión de diff |
| SC-006 (sin regresiones) | `flutter test` completo |

### 6.7 Arnés de verificación (obligatorio, de C3-T2)

`dart format` **solo archivos tocados** · `flutter analyze` (0 issues) · `flutter test` (suite completa en
verde, sin romper los ~172 tests actuales) · `dart run build_runner build --delete-conflicting-outputs`
para `InvestmentLot.g.dart` y `app_settings.g.dart`. **No** formatear el repo completo.

---

## 7. i18n — inventario de claves nuevas (obligatorio)

> La infra i18n (ARB + `flutter_localizations`/`gen-l10n`) **ya existe** (Cambio 4). **Toda cadena NUEVA**
> de lotes se externaliza; **sin nuevos literales en español**. Convención flat con prefijo `invLot` / `inv`.
> Los valores ES/EN exactos los fija T2 en `app_es.arb` (plantilla) y `app_en.arb`; aquí se fija la **clave**
> y el **sentido**. Placeholders ICU donde aplique (p.ej. `{count}`).

### 7.1 Lotes — pantalla/sección

| Clave | ES | EN |
|-------|----|----|
| `invLotSectionTitle` | Lotes | Lots |
| `invLotAdd` | Agregar lote | Add lot |
| `invLotEdit` | Editar lote | Edit lot |
| `invLotDelete` | Borrar lote | Delete lot |
| `invLotEmpty` | Aún no hay lotes. Agrega la primera compra. | No lots yet. Add your first purchase. |
| `invLotDeleteConfirmTitle` | Borrar lote | Delete lot |
| `invLotDeleteConfirmBody` | ¿Borrar este lote? El costo promedio se recalculará. | Delete this lot? The weighted average cost will be recalculated. |
| `invLotAdded` | Lote agregado | Lot added |
| `invLotUpdated` | Lote actualizado | Lot updated |
| `invLotDeleted` | Lote borrado | Lot deleted |
| `invLotSaveError` | No se pudo guardar el lote. | Couldn't save the lot. |

### 7.2 Lotes — campos del editor

| Clave | ES | EN |
|-------|----|----|
| `invLotDate` | Fecha | Date |
| `invLotQuantity` | Cantidad | Quantity |
| `invLotPricePerShare` | Precio por acción | Price per share |
| `invLotCommissionOptional` | Comisión (opcional) | Commission (optional) |
| `invLotSave` | Guardar | Save |
| `invLotCancel` | Cancelar | Cancel |
| `invLotErrorQuantity` | La cantidad debe ser mayor que 0. | Quantity must be greater than 0. |
| `invLotErrorPrice` | El precio no puede ser negativo. | Price cannot be negative. |
| `invLotErrorCommission` | La comisión no puede ser negativa. | Commission cannot be negative. |

### 7.3 Resumen del activo (costo promedio ponderado)

| Clave | ES | EN |
|-------|----|----|
| `invLotSummaryTitle` | Costo promedio ponderado | Weighted average cost |
| `invLotSummaryTotalCost` | Costo total | Total cost |
| `invLotSummaryShares` | Acciones | Shares |
| `invLotSummaryAvgPrice` | Precio promedio | Average price |
| `invLotManage` | Gestionar lotes | Manage lots |
| `invLotCount` | {count} lotes | {count} lots |

### 7.4 Cadena con placeholder (ejemplo ARB)

```json
"invLotCount": "{count} lotes",
"@invLotCount": { "placeholders": { "count": { "type": "int" } } },
```

> **Frontera i18n**: las cadenas **preexistentes** de `investments_screen.dart` /
> `investment_editor_sheet.dart` que **no** formen parte de lo nuevo (títulos como "Inversiones",
> "POSICIONES", menús de nav/manual, "Registrar dividendo/venta") pertenecen a la **fase b** de i18n. En este
> cambio **no** se añaden hardcodes nuevos: todo string **nuevo de lotes** va al catálogo. Si al tocar un
> widget se re-renderiza una cadena vieja, se recomienda (no obligatorio) externalizarla también, sin ampliar
> el alcance más allá de lo razonable.

---

## 8. Archivos a crear / modificar (para C3-T2) — **ningún archivo de `lib/` se toca en C3-T1**

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Nuevo** | `lib/data/models/investment_lot.dart` | `@collection InvestmentLot` (data-model §2). |
| **Regen** | `lib/data/models/investment_lot.g.dart` | `build_runner`. |
| **Nuevo** | `lib/data/repositories/investment_lot_repo.dart` | CRUD + `byHolding` ordenado por fecha. |
| **Nuevo** | `lib/data/services/investment_cost_calculator.dart` | Cálculo exacto (Decimal) + `LotCost`. |
| **Nuevo** | `lib/data/services/holding_lots_service.dart` | Mutaciones + recálculo del agregado. |
| **Nuevo** | `lib/data/migrations/migration_runner.dart`, `lots_migration.dart` | Migración versionada/reversible. |
| **Modificar** | `lib/data/models/app_settings.dart` | `int dbSchemaVersion = 0`. |
| **Regen** | `lib/data/models/app_settings.g.dart` | `build_runner`. |
| **Modificar** | `lib/data/database.dart` | Registrar `InvestmentLotSchema`. |
| **Modificar** | `lib/main.dart` | Ejecutar `MigrationRunner.run(isar)` al arranque. |
| **Modificar** | `lib/data/providers.dart` | `investmentLotRepoProvider`, `holdingLotsProvider`. |
| **Nuevo** | `lib/features/investments/investment_lot_editor_sheet.dart` | Editor de lote (validación Decimal). |
| **Nuevo** | `lib/features/investments/investment_lots_section.dart` (o en la pantalla) | Lista + resumen + acciones. |
| **Modificar** | `lib/features/investments/investments_screen.dart` | Subtitle con agregado + acceso a Lotes. |
| **Modificar** | `lib/features/investments/investment_editor_sheet.dart` | Modo market: gestionar lotes (no captura directa de qty/avg). |
| **Modificar** | `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb` | Claves `invLot*` (§7). |
| **Regen** | `lib/l10n/app_localizations*.dart` | `flutter gen-l10n`. |
| **Modificar (guardrail)** | `lib/data/services/backup_service.dart` | Incluir `InvestmentLot` (+`Holding`) en snapshot/restore/collections (§5.6). |
| **Nuevo** | `test/data/investment_cost_calculator_test.dart` | §6.1. |
| **Nuevo** | `test/data/holding_lots_service_test.dart` | §6.2. |
| **Nuevo** | `test/data/lots_migration_test.dart` | §6.3. |
| **Nuevo** | `test/features/investments/lots_ui_test.dart` | §6.4. |
| **Nuevo** | `test/l10n/investments_lots_l10n_test.dart` | §6.5. |

---

## 9. Constitution Check

| Artículo | Principio | Cómo lo cumple este plan |
|----------|-----------|--------------------------|
| **V — Dinero exacto (NO NEGOCIABLE)** | `int amountBps` (diezmilésimas); **nunca `double`/float** en cálculos monetarios | Todo el cálculo de lotes y promedio es en `int` bps con `Decimal` (`InvestmentCostCalculator`). Redondeo único y probado. `investedBps` guarda costo total exacto. Sin `double` en la cadena (§3.2–3.3, §6.1). |
| **III — Test-First (NO NEGOCIABLE)** | Test rojo antes de código; TDD | §6 define primero unit de cálculo/migración, widget de UI y l10n; la implementación se hace contra esos tests. |
| **IV — Simplicity & YAGNI** | Mínimo viable; trazar a user story | Un modelo (`InvestmentLot`), un servicio de costo puro, un servicio de agregado, un runner de migración. `PortfolioCalculator` **no se toca** (reutiliza agregado). FIFO solo se **prepara** (campo reservado), no se implementa. |
| **VI — UX Consistency** | Patrones consistentes | Reutiliza patrones existentes: `@Index holdingId` como `HoldingContribution`, `DecimalUtils`, `MoneyFormat`, bottom-sheets de `investment_editor_sheet`. Resumen "costo total · acciones · precio promedio" claro. |
| **I/II — Offline/Privacidad** | Todo local; sin red | Lotes y migración son 100% locales; sin red; sin analytics. |

**Complexity Tracking:** sin violaciones. La única consideración es el **campo forward-compat**
`remainingQtyBps` (FIFO), justificado por requisito explícito del operador ("preparado para FIFO"), no por
especulación.

---

## 10. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| Migración duplica lotes o pierde datos | Alto | Idempotencia por holding + `dbSchemaVersion`; tests §6.3; `writeTxn` atómica; reversión documentada. |
| Deriva entre costo total y promedio redondeado | Medio (contable) | `totalCostBps` exacto (suma Decimal); `avgPriceBps` solo display; P&L usa `investedBps` exacto (§3.4). |
| `double` se cuela en el display/parseo | Alto (Art. V) | Nuevo código solo `DecimalUtils`/`Decimal`; test/guardián §6.1; revisión de diff. |
| Romper `PortfolioCalculator`/UI existente al cambiar semántica de `quantityBps` | Medio | Mantener el agregado en `Holding`; no cambiar firmas; recalcular equivalencia en migración; tests §6.2/§6.4. |
| Lotes **no** respaldados (BackupService no incluye inversiones) | Medio (pérdida en restore) | §5.6: extender backup a `InvestmentLot` (+`Holding`) o follow-up explícito documentado. |
| Cadenas nuevas hardcodeadas (romper i18n) | Medio | §7 tabla de claves como contrato; guardián §6.5. |
| `build_runner`/versión Isar | Bajo (build) | Ejecutar `build_runner` y `flutter analyze` en C3-T2; regen `.g.dart`. |
| Confusión con nav/manual | Bajo | Lotes solo `valuationMode=='market'`; migración ignora nav/manual; UI separada. |

---

## 11. Definition of Done (para C3-T2)

- [ ] `InvestmentLot` (`@collection`, índice compuesto `(holdingId, purchaseDate)`) + `.g.dart`; registrado en `AppDatabase`.
- [ ] `InvestmentCostCalculator` (Decimal exacto) implementado y con tests verdes (§6.1, golden §7 data-model).
- [ ] `HoldingLotsService` (add/update/delete/recompute) mantiene `Holding.quantityBps/avgCostBps/investedBps` derivados; tests §6.2.
- [ ] Migración versionada (`dbSchemaVersion` + `MigrationRunner` + `LotsMigration.upgrade/downgrade`) ejecutada al arranque; idempotente y reversible; tests §6.3.
- [ ] UI de Mercado: **AGREGAR/EDITAR/BORRAR** lotes + **resumen Costo total/Acciones/Precio promedio**; tests §6.4.
- [ ] **i18n**: todas las cadenas nuevas vía `AppLocalizations` (`invLot*` en ARB es/en); guardián sin hardcodes nuevos (§6.5).
- [ ] **Cero `double`** en cálculo monetario nuevo; `investedBps` = costo total exacto.
- [ ] (Recomendado) `BackupService` incluye `InvestmentLot` (+`Holding`) o follow-up documentado.
- [ ] `flutter analyze` 0 issues; `dart format` sin diffs en archivos tocados; **suite completa ~181 verde** (SC-006).
- [ ] Sin cambios de negocio fuera de inversiones; sin red; **sin tocar keystore/CI/Obtainium**; **sin commit** (lo hace C3-T3).
- [ ] `git status` al terminar C3-T2: artefactos `specs/007-…/` + cambios de `lib/` esperados (los commitea C3-T3).

---

## 12. Fuera de alcance (recordatorio)

Cotizaciones en tiempo real · **FIFO / P&L realizado** (solo preparado) · splits/dividendos · multi-moneda/FX ·
**costo único** como modelo (descartado en ADR-007) · externalización i18n del resto de Inversiones (fase b).
