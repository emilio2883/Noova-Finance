# Plan técnico — Backup/Restore de inversiones y cobertura total (schemaVersion 2 · `008-backup-inversiones`)

**Feature**: `008-backup-inversiones`
**Spec fuente**: `specs/008-backup-inversiones/spec.md`
**Fecha**: 2026-12-04 · **Rama de trabajo**: `main` (no se crea branch; solo artefactos en `specs/008-…/`)
**Estado**: Draft de diseño (no implementado)
**ADR asociado**: `specs/008-backup-inversiones/adr/ADR-008-cobertura-total-colecciones-v2.md`
**HEAD de referencia**: `ace57cf` (`feat(investments): lotes por ticker + costo promedio ponderado (Decimal)`).
`git status` limpio al iniciar BK-T1.

> Documento del **cómo**. **No contiene código de producción.** La implementación se ejecuta en la tarea
> posterior (**BK-T2 · `noova-dev`**) siguiendo este plan y el ciclo TDD (Constitución Art. III). Esta tarea
> (BK-T1) **no toca `lib/`**, **no crea rama** y **no** toca keystore/CI/Obtainium/release.

---

## 1. Objetivo

Extender el backup/restore local para que sea un **guardrail de datos completo**:

1. **Cobertura total de colecciones**: además de las 7 actuales, respaldar/restaurar
   `Holding`, `HoldingContribution`, `PriceSnapshot`, `InvestmentLot` e `ImportRecord`.
2. **Settings completos**: persistir/restaurar **todos** los campos de `AppSettings`, en particular
   **`localeMode`** y `dbSchemaVersion`.
3. **`schemaVersion = 2`** con **compatibilidad hacia atrás** (v1 sin inversiones se restaura sin error).
4. **Round-trip fiel**: montos `amountBps` intactos (enteros), FKs `holdingId`/lote consistentes, fechas y
   nulos preservados, restore **atómico** y ordenado padre→hijo.

Alcance/edge-cases/out-of-scope se heredan literalmente de `spec.md`.

---

## 2. Hallazgos de inspección (estado actual verificado, HEAD `ace57cf`)

> `graphify` **no está disponible** en el entorno (no está en `PATH`; solo se menciona en `AGENTS.md` como
> fuente de verdad deseada). El análisis de impacto se hizo por **inspección directa** de `lib/` y `test/`
> con `grep`/lectura de archivos. La implementación (BK-T2) puede re-verificar con
> `graphify query/affected/explain` si el binario está disponible.

| # | Archivo / zona | Hallazgo relevante (verificado) |
|---|----------------|---------------------------------|
| 1 | `lib/data/services/backup_service.dart:21` | `static const int schemaVersion = 1`. |
| 2 | `lib/data/services/backup_service.dart:22-30` | `collections` = `[transactions, categories, budgets, recurringRules, savingsGoals, savingsContributions, settings]` (7). **No** incluye inversiones ni importRecords. |
| 3 | `backup_service.dart:36-152` (`_snapshot`) | Serializa txns, cats, budgets, rules, goals, contribs y `settings`. **No** serializa holdings/contribs-inv/snapshots/lots/importRecords. |
| 4 | `backup_service.dart:135-150` (settings) | Serializa solo 12 campos de `AppSettings`; **omite** `localeMode`, `onboardingDone`, `investmentsEnabled`, `navReminderEnabled`, `voiceEntryEnabled`, `lastBackupDate`, `avatarPath`, `fabFracX`, `fabFracY`, `dbSchemaVersion`. |
| 5 | `backup_service.dart:187-309` (`restoreJson`) | Valida `schemaVersion` (`int>=1`, rechaza `>schemaVersion`). Restaura solo las 7 colecciones; **clear** de 6 + `appSettings`. Reconstruye `AppSettings` solo con los campos de #4 ⇒ el resto vuelve a **defaults** (pérdida de config). |
| 6 | `lib/data/models/holding.dart` | `Holding`: 15 campos (id, ticker, name, assetClass, quantityBps, avgCostBps, currency, broker, createdAt, valuationMode, navBps, navUpdatedAt, manualValueBps, manualUpdatedAt, investedBps). |
| 7 | `lib/data/models/holding_contribution.dart` | `HoldingContribution`: id, holdingId(`@Index`), date, amountBps, unitsBps, navBps. |
| 8 | `lib/data/models/price_snapshot.dart` | `PriceSnapshot`: id, ticker(`@Index`), priceBps, changePctBps, currency, asOf. |
| 9 | `lib/data/models/investment_lot.dart` | `InvestmentLot`: id, holdingId(`@Index` composite con purchaseDate), ticker, purchaseDate, quantityBps, pricePerShareBps, commissionBps, currency, origin, createdAt, remainingQtyBps. |
| 10 | `lib/data/models/import_record.dart` | `ImportRecord`: id, fileName, importedAt, imported, skipped. |
| 11 | `lib/data/models/app_settings.dart` | `AppSettings` singleton `id=0`: incluye `localeMode` (`'es'` default) y `dbSchemaVersion` (default 0). |
| 12 | `lib/data/database.dart:24-38` | `Isar.open([...])` registra **12** esquemas (incluye `ImportRecordSchema`, `HoldingSchema`, `PriceSnapshotSchema`, `HoldingContributionSchema`, `InvestmentLotSchema`). ⇒ son 12 colecciones totales. |
| 13 | `lib/data/migrations/migration_runner.dart` | `dbSchemaVersion` gobierna migraciones de **datos** (0→1 = lotes). Idempotente. Se ejecuta al arranque (`main.dart`), **no** en el backup. |
| 14 | `lib/data/migrations/lots_migration.dart` | `LotsMigration.upgrade` es **idempotente** (salta holdings con lotes existentes). ⇒ re-ejecutarla no duplica lotes. |
| 15 | `lib/features/settings/screens/settings_data_screen.dart:301-311` | Tras `restoreJson` invalida solo `categoryRepoProvider`, `transactionRepoProvider`, `dashboardProvider`. **No** invalida providers de inversiones ⇒ la UI no reflejaría inversiones restauradas sin reiniciar. |
| 16 | `test/data/services/backup_service_test.dart` | Test existente: abre Isar con 7 esquemas; round-trip de txns/goals/contribs/settings; `restore rejects invalid snapshot`. Debe **seguir verde** y **ampliarse**. |
| 17 | `lib/data/providers.dart:120-176` | Providers de inversiones: `holdingRepoProvider`, `priceSnapshotRepoProvider`, `holdingContributionRepoProvider`, `holdingsProvider`, `investmentLotRepoProvider`, `holdingLotsProvider` (family), `latestPricesProvider`. |

### 2.1 Consecuencia de impacto

- Un backup/restore **hoy pierde el 100% de las inversiones** y gran parte de la configuración (incluido el
  idioma). Es el gap más grave del guardrail.
- La corrección es **aditiva** (nuevas claves JSON + nuevos campos de settings); **no** cambia el esquema
  Isar ni requiere migración de datos. Es de bajo riesgo y alto valor (Art. IV Simplicity).
- El **orden de restore** importa para la **coherencia lógica** de FKs (`holdingId`); Isar no impone FK, por lo
  que el orden se documenta y se aplica defensivamente.

---

## 3. Colecciones a añadir + mapeo de campos exacto

Los **JSON keys** siguen el nombre plural de la colección Isar; los **nombres de campo** coinciden con las
propiedades del modelo. `_d()` serializa `DateTime?` → ISO8601 (o `''` si null); `_pd()` parsea de vuelta a
`DateTime?` (o `null`). Se preserva `id` en todas (autoIncrement) para mantener FKs.

### 3.1 `holdings` — colección `Holding` (`lib/data/models/holding.dart`)

| Campo JSON | Tipo modelo | Default/Null | Nota |
|---|---|---|---|
| `id` | `Id` (int) | autoIncrement | PK preservada |
| `ticker` | `String` | `''` | — |
| `name` | `String` | `''` | — |
| `assetClass` | `String` | `'Acciones'` | — |
| `quantityBps` | `int` | `0` | **entero exacto** (diezmilésimas) |
| `avgCostBps` | `int` | `0` | **entero exacto** |
| `currency` | `String` | `'USD'` | — |
| `broker` | `String?` | `null` | nullable |
| `createdAt` | `DateTime` | `_d`/`_pd` | ISO8601 |
| `valuationMode` | `String` | `'market'` | `'market'|'nav'|'manual'` |
| `navBps` | `int` | `0` | **entero exacto** |
| `navUpdatedAt` | `DateTime?` | `null` | nullable |
| `manualValueBps` | `int` | `0` | **entero exacto** |
| `manualUpdatedAt` | `DateTime?` | `null` | nullable |
| `investedBps` | `int` | `0` | **entero exacto** |

### 3.2 `holdingContributions` — colección `HoldingContribution` (`holding_contribution.dart`)

| Campo JSON | Tipo modelo | Default | Nota |
|---|---|---|---|
| `id` | `Id` (int) | autoIncrement | PK |
| `holdingId` | `int` | `0` | **FK → Holding.id** |
| `date` | `DateTime` | `_pd ?? now` | ISO8601 |
| `amountBps` | `int` | `0` | **entero exacto** |
| `unitsBps` | `int` | `0` | **entero exacto** |
| `navBps` | `int` | `0` | **entero exacto** |

### 3.3 `priceSnapshots` — colección `PriceSnapshot` (`price_snapshot.dart`)

| Campo JSON | Tipo modelo | Default | Nota |
|---|---|---|---|
| `id` | `Id` (int) | autoIncrement | PK |
| `ticker` | `String` | `''` | clave lógica (`@Index`) |
| `priceBps` | `int` | `0` | **entero exacto** |
| `changePctBps` | `int` | `0` | **entero exacto** (p. ej. 1.25% → 125) |
| `currency` | `String` | `'USD'` | — |
| `asOf` | `DateTime` | `_pd ?? now` | ISO8601 |

### 3.4 `investmentLots` — colección `InvestmentLot` (`investment_lot.dart`)

| Campo JSON | Tipo modelo | Default | Nota |
|---|---|---|---|
| `id` | `Id` (int) | autoIncrement | PK |
| `holdingId` | `int` | `0` | **FK → Holding.id** (`@Index`) |
| `ticker` | `String` | `''` | UPPERCASE denormalizado |
| `purchaseDate` | `DateTime` | `_pd ?? now` | ISO8601 (FIFO futuro) |
| `quantityBps` | `int` | `0` | **entero exacto** |
| `pricePerShareBps` | `int` | `0` | **entero exacto** |
| `commissionBps` | `int` | `0` | **entero exacto** (opcional) |
| `currency` | `String` | `'USD'` | — |
| `origin` | `String` | `'manual'` | `'manual'|'migrated'` |
| `createdAt` | `DateTime` | `_pd ?? now` | ISO8601 |
| `remainingQtyBps` | `int` | `0` | **entero exacto** (reservado FIFO; v1 == quantityBps) |

### 3.5 `importRecords` — colección `ImportRecord` (`import_record.dart`) — per ADR-008

| Campo JSON | Tipo modelo | Default | Nota |
|---|---|---|---|
| `id` | `Id` (int) | autoIncrement | PK |
| `fileName` | `String` | requerido | — |
| `importedAt` | `DateTime` | `_pd ?? now` | ISO8601 |
| `imported` | `int` | `0` | conteo |
| `skipped` | `int` | `0` | conteo |

### 3.6 `settings` — `AppSettings` **completo** (`app_settings.dart`)

Se extiende el objeto `settings` de `_snapshot()` y la construcción en `restoreJson()` para cubrir **todos**
los campos (mantiene los ya existentes y **añade** los marcados ★):

| Campo JSON | Tipo | Default restauración | Nota |
|---|---|---|---|
| `id` | int | `0` (fijo) | singleton |
| `pinHash` | `String?` | `null` | — |
| `biometricEnabled` | `bool` | `false` | — |
| `reminderEnabled` | `bool` | `false` | — |
| `reminderHour` | `int` | `20` | 0–23 |
| `reminderMinute` | `int` | `0` | 0–59 |
| `defaultCurrency` | `String` | `'USD'` | — |
| `themeMode` | `String` | `'light'` | — |
| ★ `localeMode` | `String` | `'es'` | **Cambio 4** — `'es'|'en'|'system'` |
| `themeChoiceMade` | `bool` | `false` | — |
| `userName` | `String?` | `null` | — |
| `isImported` | `bool` | `false` | — |
| ★ `onboardingDone` | `bool` | `false` | evita re-onboarding |
| ★ `investmentsEnabled` | `bool` | `false` | feature flag Inversiones |
| ★ `navReminderEnabled` | `bool` | `true` | — |
| ★ `voiceEntryEnabled` | `bool` | `false` | — |
| `lastExportDate` | `DateTime?` | `null` | — |
| ★ `lastBackupDate` | `DateTime?` | `null` | — |
| ★ `avatarPath` | `String?` | `null` | ruta local; ausente en otro device = inocuo |
| ★ `fabFracX` | `double` | `0.85` | posición UI (no dinero) |
| ★ `fabFracY` | `double` | `0.78` | posición UI (no dinero) |
| ★ `dbSchemaVersion` | `int` | `0` | versión de migraciones de datos |

> Los `double` `fabFracX/Y` son **posiciones de pantalla (0..1)**, no montos; su serialización como número no
> viola Art. V, que aplica a **dinero**. Todo monto monetario permanece `int *Bps`.

---

## 4. Versionado y compatibilidad v1 → v2

### 4.1 Bump de versión

- `BackupService.schemaVersion = 2` (const).
- `_snapshot()` escribe `'schemaVersion': 2`.
- La lista `collections` se actualiza a las **12** gestionadas (ver §5).

### 4.2 Validación en restore (`restoreJson`)

```
version = data['schemaVersion']
if (version is! int || version < 1)  -> FormatException('Respaldo inválido: schemaVersion ausente')
if (version > 2)                     -> FormatException('Respaldo de una versión más nueva')
// version ∈ {1, 2} => aceptar
```

- **Sin migración de formato explícita**: v1 y v2 son ambos JSON con **claves aditivas**. El parser usa
  `(data['<clave>'] as List? ?? [])` para cada colección y *defaults* por campo, de modo que:
  - v2 sin alguna colección (p. ej. `holdings: []` o ausente) ⇒ vacía (robusto).
  - v1 sin claves de inversiones ⇒ **vacías**; sin `localeMode` ⇒ `'es'`.

### 4.3 Semántica con claves ausentes = colecciones vacías (full-replace)

El restore es **full-replace**: limpia TODAS las colecciones gestionadas y reinserta lo que traiga el backup.
Coherente con el diálogo actual (“Esto reemplazará TODOS los datos actuales…”). Por tanto:
- Restaurar un **v1** ⇒ colecciones de inversiones quedan **vacías** (el snapshot no las tenía). Es el
  comportamiento correcto de “restaurar un snapshot”, **no** un bug.
- Restaurar un **v2** ⇒ reconstruye todas las colecciones tal cual.

### 4.4 `dbSchemaVersion` vs `schemaVersion` (del backup) — conceptos distintos

- `schemaVersion` = **formato del respaldo** (1/2). Lo interpreta `BackupService`.
- `AppSettings.dbSchemaVersion` = **migraciones de datos** de la app (0→1 lotes). Lo interpreta
  `MigrationRunner` al arranque.
- El backup **transporta** `dbSchemaVersion` **como un campo de settings** (para fidelidad del round-trip).
  Restaurarlo evita re-ejecutar migraciones ya aplicadas en el origen.
- **Seguridad de compatibilidad**: aunque un backup v1 no traiga `dbSchemaVersion` (⇒ `0`), re-ejecutar
  `LotsMigration.upgrade` es **idempotente** (salta holdings que ya tienen lotes; ver hallazgo #14), por lo
  que no duplica lotes ni corrompe. Se documenta como red de seguridad, no como comportamiento primario.

---

## 5. Orden de restore y FK

Isar **no impone** integridad referencial (los `Id` son enteros sueltos), pero el orden **padre→hijo** se
respeta para coherencia lógica y para que cualquier consumidor que lea entrelazado no vea huérfanos.

### 5.1 Orden canónico (dentro de **un único** `writeTxn`)

```
clear TODAS las colecciones gestionadas
  ↓
1. categories
2. recurringRules
3. budgets
4. savingsGoals
5. savingsContributions
6. transactions
7. holdings                 ◄── padre de 8 y 9
8. holdingContributions     (holdingId → holdings)
9. investmentLots           (holdingId → holdings)
10. priceSnapshots          (independiente; por ticker)
11. importRecords           (sin FK)
12. settings                (singleton id=0)
```

- **Regla dura**: `holdings` se inserta **antes** que `holdingContributions` e `investmentLots`.
- `priceSnapshots` se relaciona por `ticker` (no por `id` de holding); independiente en orden.
- Todo en **una** transacción ⇒ atomicidad (todo o nada). El parseo ocurre **antes** de abrir la transacción,
  de modo que un JSON inválido no altera la base (FR-017).

### 5.2 `collections` (constante) — orden coherente con §5.1

```
['transactions', 'categories', 'budgets', 'recurringRules', 'savingsGoals',
 'savingsContributions', 'holdings', 'holdingContributions', 'priceSnapshots',
 'investmentLots', 'importRecords', 'settings']
```
(La constante lista las 12; el **orden de inserción** lo fija §5.1, no el orden de la lista.)

---

## 6. Cambios concretos por archivo (para BK-T2 — **ningún archivo de `lib/` se toca en BK-T1**)

> Esta sección describe la implementación; BK-T1 **no** la ejecuta.

1. **`lib/data/services/backup_service.dart`** (núcleo):
   - `schemaVersion = 2`; `collections` a las 12.
   - `import`s de modelos nuevos (`holding.dart`, `holding_contribution.dart`, `price_snapshot.dart`,
     `investment_lot.dart`, `import_record.dart`).
   - `_snapshot()`: añadir `holdings`, `holdingContributions`, `priceSnapshots`, `investmentLots`,
     `importRecords`; completar objeto `settings` (§3.6).
   - `restoreJson()`: parsear las 5 colecciones nuevas con `?? []` y defaults; reconstruir los modelos con
     `..id = m['id']`; reconstruir `AppSettings` **completo**; ampliar el `writeTxn` con `clear`+`putAll` en
     el orden de §5.1.
   - `exportAndShare()` / `restoreFile()` sin cambios de firma (coherencia automática).
2. **`lib/features/settings/screens/settings_data_screen.dart`** (opcional pero recomendado, FR-015):
   - Tras `restoreJson`/`restoreFile` exitoso, invalidar `holdingRepoProvider`, `investmentLotRepoProvider`,
     `priceSnapshotRepoProvider`, `holdingContributionRepoProvider`, `holdingsProvider`, `latestPricesProvider`
     (y `holdingLotsProvider` se invalida por familia al refrescar holdings) para reflejar inversiones sin
     reiniciar. **Sin** cambiar textos.
3. **`test/data/services/backup_service_test.dart`** (obligatorio):
   - Ampliar `Isar.open([...])` con los 5 esquemas nuevos y el `clear()` del `setUp`.
   - Añadir los casos de §7.

No se tocan `database.dart` (el esquema Isar ya registra las 12) ni migraciones (cambio aditivo, sin migración
de datos).

---

## 7. Plan de tests (TDD: rojo → verde) — Art. III

Archivo: `test/data/services/backup_service_test.dart` (unit, Isar en `Directory.systemTemp`).

### 7.1 Actualización del arnés de test (precondición)

- `Isar.open([...])` incluir `HoldingSchema, HoldingContributionSchema, PriceSnapshotSchema,
  InvestmentLotSchema, ImportRecordSchema` (ya se abren los 7 actuales).
- `setUp`: `clear()` de las 5 colecciones nuevas además de las actuales.

### 7.2 Casos de prueba

| ID | Nombre | Qué verifica | Traza |
|----|--------|--------------|-------|
| T-01 | `export incluye inversiones y schemaVersion=2` | Sembrar 1 holding + 2 lotes + 2 contribs + 1 snapshot; `exportJson`; parsear JSON: `schemaVersion==2`, 4 claves presentes, conteos correctos | SC-001, US1 |
| T-02 | `round-trip reconstruye inversiones idénticas` | Exportar; mutar (borrar todo); `restoreJson`; comparar campo a campo holding/lotes/contribs/snapshots (incluye `valuationMode`, `navBps`, `navUpdatedAt`, `remainingQtyBps`, `origin`) | SC-002, US2 |
| T-03 | `montos exactos (amountBps intactos)` | Usar valores `Bps` no triviales (p. ej. `15050`, `999999`, `123456789`); round-trip; igualdad exacta `int` en todos los `*Bps` | SC-003, US2, Art. V |
| T-04 | `v1 backward-compat: sin inversiones no falla` | JSON v1 a mano (solo 7 colecciones, `settings` sin `localeMode`); `restoreJson` no lanza; inversiones vacías; `localeMode=='es'` | SC-004, US3 |
| T-05 | `localeMode persiste (es/en/system)` | Parametrizado; `localeMode` fijado; round-trip; igual | SC-005, US4 |
| T-06 | `settings completos sobreviven round-trip` | Poblar flags/avatar/fab/fechas/`dbSchemaVersion` con no-default; round-trip; igual field-by-field | SC-006, US5 |
| T-07 | `FK holdingId consistente` | Tras restore, set de `holdings.id` ⊇ set de `holdingId` de lotes y contribs | SC-007, US2/US6 |
| T-08 | `collections enumera las 12` | Comparar `BackupService.collections` con el set canónico | SC-008 |
| T-09 | `rechaza versión futura / acepta 1 y 2` | `schemaVersion=3` ⇒ `FormatException`; `1` y `2` no lanzan | SC-009 |
| T-10 | `restore idempotente y full-replace` | Restaurar dos veces mismo backup ⇒ mismo estado; restaurar v2 sobre base más poblada ⇒ conteos = backup | SC-010, §4.3 |
| T-11 | (existente) `backup -> restore reconstructs identical data` | Sigue verde | SC-011 (regresión) |
| T-12 | (existente) `restore rejects invalid snapshot` | Sigue verde | SC-011 (regresión) |

### 7.3 Matriz de trazabilidad

`FR-001..017` ↔ `T-01..T-12` ↔ `SC-001..011`. Cobertura mínima exigida para considerar BK-T2 “verde”.

### 7.4 Arnés de verificación (obligatorio, BK-T2)

```bash
dart format --set-exit-if-changed lib/data/services/backup_service.dart \
  lib/features/settings/screens/settings_data_screen.dart test/data/services/backup_service_test.dart
flutter analyze
flutter test test/data/services/backup_service_test.dart
flutter test            # suite completa: 0 regresiones
```

No formatear el repo completo; no tocar keystore/CI/Obtainium.

---

## 8. Constitution Check

| Artículo | Cumplimiento |
|---|---|
| **I. Offline-First** | Backup/restore es local (JSON en disco); no usa red. ✔ |
| **II. Privacy by Design** | El respaldo es local; no se añade telemetría ni subida. `pinHash` ya se respaldaba; sin cambios de exposición. ✔ |
| **III. Test-First** | Plan de tests (§7) primero (rojo→verde) con matriz de trazabilidad. ✔ |
| **IV. Simplicity & YAGNI** | Cambio **aditivo** (claves JSON + campos settings); sin migración de datos, sin nuevas abstracciones, sin cifrado/compresión. ✔ |
| **V. Data Integrity** | Montos `int *Bps` exactos (nunca float), restore atómico, orden FK padre→hijo, sin pérdida de datos ni config. ✔ |
| **VI. UX Consistency** | Restore refleja inversiones sin reinicio (invalidación de providers, FR-015); sin textos nuevos. ✔ |

Gate de pre-implementación: **pasa** con las salvaguardas anteriores. No hay excepciones que documentar.

---

## 9. Riesgos y mitigaciones

| Riesgo | Mitigación |
|---|---|
| Olvidar una colección al añadir una futura | Test **T-08** compara `collections` con el set canónico de 12; se actualiza conscientemente al añadir colecciones. |
| Restaurar v1 borra inversiones actuales y confunde | Documentado como full-replace esperado (§4.3, ADR-008 D3); el diálogo ya advierte “reemplazará TODOS los datos”. |
| `dbSchemaVersion` restaurado en `0` re-dispara migración | Idempotencia de `LotsMigration.upgrade` (salta holdings con lotes) + se persiste `dbSchemaVersion` en v2 (§4.4). |
| Conversión accidental a `double` en montos | Regla: copiar `int` tal cual; test T-03 con enteros grandes. |
| Orden de inserción rompe FKs lógicas | Orden fijo §5.1 + test T-07 de consistencia de `holdingId`. |
| Inflar alcance a cifrado/compresión/nube | Marcado explícitamente **fuera de alcance** en spec y ADR. |

---

## 10. Definition of Done (para BK-T2)

- [ ] `BackupService.schemaVersion == 2`; `collections` == 12 canónicas.
- [ ] `_snapshot()` incluye las 5 colecciones nuevas + `settings` completo (§3.6).
- [ ] `restoreJson()` parsea las 5 nuevas con `?? []`, reconstruye modelos y `AppSettings` completo, y
      hace full-replace atómico en orden §5.1.
- [ ] Tests T-01..T-12 verdes; suite completa sin regresiones; `flutter analyze` 0 issues;
      `dart format --set-exit-if-changed` limpio en archivos tocados.
- [ ] (Recomendado) `settings_data_screen.dart` invalida providers de inversiones tras restore.
- [ ] Sin cambios en `database.dart`, migraciones, keystore, CI ni Obtainium.

---

## 11. Fuera de alcance (recordatorio)

Nada de cifrado/compresión/firma, nube/sync/merge, backup selectivo, migraciones de esquema Isar, cambios de
UI de texto, ni tocar `lib/` en **BK-T1**. **No** crear rama. **No** tocar keystore/CI/Obtainium/release.
