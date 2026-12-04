# Feature Specification: Backup/Restore de inversiones y cobertura total de colecciones (schemaVersion 2)

**Feature Branch**: `008-backup-inversiones`
**Created**: 2026-12-04
**Status**: Draft
**Input**: El respaldo local (`.noova`, JSON versionado) **no incluye** las colecciones de inversiones
(`Holding`, `HoldingContribution`, `PriceSnapshot`, `InvestmentLot`) ni persiste `settings.localeMode`.
Un backup/restore **hoy pierde todas las inversiones y el idioma elegido**. El objetivo es extender
backup/restore para cubrir **todas** las colecciones de datos de usuario, subir a **`schemaVersion = 2`**
con **compatibilidad hacia atrás** (un backup v1 sin inversiones debe restaurarse sin error) y garantizar un
**round-trip fiel** (montos `amountBps` intactos; FKs `holdingId`/lote consistentes; sin pérdida de datos).

> Este documento es **solo especificación** (el *qué* y el *porqué*). Las decisiones técnicas (mapeo de
> campos, estrategia de compatibilidad v1→v2, orden de restore/FK, plan de tests) viven en `plan.md` y
> `adr/ADR-008-*.md`. Esta tarea (BK-T1) **no toca `lib/`**, **no crea rama** y **no** toca
> keystore/CI/Obtainium/release.

## Alcance

Este cambio convierte el backup/restore local en un **guardrail de datos completo**: todo dato que el
usuario crea en la app debe poder exportarse y reconstruirse idénticamente, incluidas las inversiones.

- **En alcance (v2)**:
  - Incluir en el respaldo las colecciones de inversiones: **`Holding`**, **`HoldingContribution`**,
    **`PriceSnapshot`**, **`InvestmentLot`**.
  - Incluir en el respaldo **`importRecords`** (cobertura total de colecciones — ver `ADR-008`).
  - Persistir y restaurar **`settings.localeMode`** (idioma Auto/Español/English) y el resto de campos
    escalares de `AppSettings` para que un restore **no pierda configuración**.
  - Subir el respaldo a **`schemaVersion = 2`**, manteniendo lectura de **v1** (sin inversiones).
  - **Round-trip fiel**: montos `amountBps`/`*Bps` intactos (enteros, sin float); FKs `holdingId` y lotes
    consistentes; fechas/nulos preservados.
  - Restore **atómico** (una transacción) y con **orden padre→hijo** (holdings antes que lotes/contribuciones).
- **Fuera de alcance (v2)**:
  - Cambios en el formato de cifrado, compresión o empaquetado del archivo `.noova` (sigue siendo JSON plano
    local, offline-first).
  - Sincronización en la nube / multi-dispositivo / merge de respaldos.
  - Backup selectivo por colección o por rango de fechas.
  - Migrar datos entre versiones de esquema Isar distintas de lo aquí descrito (eso lo gobierna
    `MigrationRunner` / `dbSchemaVersion`, no el backup).
  - Tocar keystore, CI, pipeline de release u Obtainium.
  - Implementar código en esta tarea (BK-T1 = solo documentos).

### Glosario

- **Backup / `.noova`**: archivo JSON local con un snapshot completo de las colecciones, con un entero
  `schemaVersion` que identifica su formato.
- **`schemaVersion` (del backup)**: versión del **formato del respaldo** (1 = legado sin inversiones;
  2 = cobertura total con inversiones). **Distinto** de `AppSettings.dbSchemaVersion` (versión de las
  migraciones de datos de la app). Ver `ADR-008` D5.
- **`dbSchemaVersion`**: versión de migraciones de datos de la app (0 = pre-lotes, 1 = migración de lotes
  aplicada), persistida en `AppSettings`. El backup la transporta como un campo más de settings.
- **Round-trip**: exportar → (mutar/reinstalar) → restaurar → el estado reconstruido es **idéntico** al
  exportado.
- **bPS / diezmilésimas**: unidad entera `1/10 000` usada para montos, cantidades y precios. **Nunca**
  `double`/float en dinero (Constitución Art. V).
- **FK lógica**: relación por `int id` (p. ej. `InvestmentLot.holdingId` → `Holding.id`). Isar no impone la
  FK; el restore debe garantizar que los hijos apunten a padres presentes.
- **v1 / v2**: `schemaVersion` 1 (legado: sin inversiones, `localeMode` ausente) y 2 (este cambio).

## User Scenarios & Testing *(mandatory)*

### User Story 1 — El backup incluye todas las inversiones (Priority: P1)

El usuario exporta un respaldo y el archivo JSON contiene sus `holdings`, `holdingContributions`,
`priceSnapshots` e `investmentLots` (además de lo que ya respaldaba), con `schemaVersion = 2`.

**Why this priority**: Sin esto, cualquier backup **pierde el 100% de las inversiones** — el fallo de datos
más grave del guardrail. Es el núcleo del cambio.

**Independent Test**: Sembrar 1 holding + 2 lotes + 2 contribuciones + 1 snapshot; `exportJson()`; parsear el
JSON y verificar que las 4 claves existen con los conteos y campos esperados y `schemaVersion == 2`.

**Acceptance Scenarios**:
1. **Given** una base con inversiones, **When** se ejecuta `exportJson()`, **Then** el JSON incluye
   `holdings`, `holdingContributions`, `priceSnapshots`, `investmentLots` con todos sus campos y
   `schemaVersion = 2`.
2. **Given** un holding con `valuationMode`, `navBps`, `manualValueBps`, `investedBps` y fechas, **When** se
   exporta, **Then** esos campos viajan completos (incluidos nulos como `null`).

### User Story 2 — El restore reconstruye inversiones idénticas (Priority: P1)

Al restaurar, la app recrea **exactamente** las inversiones: mismo número de holdings, lotes, contribuciones
y snapshots; montos `amountBps` intactos; FKs `holdingId` consistentes; fechas y nulos preservados.

**Why this priority**: Guardrail de datos: el round-trip debe ser **fiel** (Constitución Art. V).

**Independent Test**: exportar; mutar (borrar/alterar); `restoreJson()`; comparar campo a campo contra el
estado original (counts + valores `Bps` exactos + `holdingId` + fechas).

**Acceptance Scenarios**:
1. **Given** un backup v2 con 1 holding + ≥2 lotes + contribuciones + snapshot, **When** se restaura sobre
   una base distinta, **Then** los 4 conjuntos se reconstruyen idénticos (conteos y campos).
2. **Given** montos `amountBps`/`pricePerShareBps`/`quantityBps`/`investedBps` arbitrarios, **When** se hace
   round-trip, **Then** cada entero se preserva **exacto** (cero deriva de redondeo).
3. **Given** lotes y contribuciones restaurados, **When** se verifica la FK, **Then** cada `holdingId`
   referencia un holding presente en el conjunto restaurado.

### User Story 3 — Compatibilidad hacia atrás con backups v1 (Priority: P1)

Un respaldo **v1** (creado por la app anterior, sin claves de inversiones ni `localeMode`) debe restaurarse
**sin error** y sin corromper los datos. Las colecciones ausentes se tratan como **vacías**.

**Why this priority**: Romper la restauración de respaldos existentes destruiría la confianza en el único
mecanismo de recuperación del usuario (Art. V, Art. VI).

**Independent Test**: construir un JSON v1 a mano (sin `holdings`/etc., `settings` sin `localeMode`);
`restoreJson()` no lanza; la app queda consistente; las colecciones de inversiones quedan vacías;
`localeMode` toma su default (`'es'`).

**Acceptance Scenarios**:
1. **Given** un JSON con `schemaVersion: 1` y sin claves de inversiones, **When** se restaura, **Then** no
   lanza y las colecciones ausentes quedan vacías.
2. **Given** un v1 con `settings` sin `localeMode`, **When** se restaura, **Then** `localeMode` = `'es'`
   (default de `AppSettings`) y el resto de settings presentes se respeta.
3. **Given** un JSON con `schemaVersion` ausente o no entero, **When** se restaura, **Then** lanza
   `FormatException` (validación existente conservada).

### User Story 4 — El idioma (localeMode) sobrevive al backup/restore (Priority: P2)

Si el usuario eligió Español/English/Auto, tras exportar y restaurar la app mantiene ese idioma.

**Why this priority**: `localeMode` (Cambio 4) hoy no se respalda → el restore revierte a Español. Pérdida de
preferencia de usuario.

**Independent Test**: fijar `localeMode = 'en'`; exportar; poner `'es'`; restaurar; `settings.localeMode == 'en'`.

**Acceptance Scenarios**:
1. **Given** `localeMode = 'en'`, **When** round-trip, **Then** al terminar `localeMode == 'en'`.
2. **Given** `localeMode = 'system'`, **When** round-trip, **Then** se preserva `'system'`.

### User Story 5 — El restore no pierde configuración (settings completos) (Priority: P2)

Además de `localeMode`, el restore conserva el resto de ajustes del usuario (flags de onboarding/inversiones,
recordatorios, avatar, posición del FAB, fechas de último backup/export, etc.), en lugar de revertirlos a
defaults.

**Why this priority**: Hoy el restore reconstruye `AppSettings` solo con un subconjunto de campos y **borra**
el resto (vuelven a default) → pérdida de configuración (Art. V, Art. VI).

**Independent Test**: fijar valores no-default en todos los campos de `AppSettings`; round-trip; verificar que
todos se preservan.

**Acceptance Scenarios**:
1. **Given** settings con `onboardingDone=true`, `investmentsEnabled=true`, `navReminderEnabled=false`,
   `voiceEntryEnabled=true`, `avatarPath`, `fabFracX/Y`, `lastBackupDate`, `lastExportDate`, `dbSchemaVersion`,
   **When** round-trip, **Then** todos se preservan exactamente.

### User Story 6 — Restore atómico y con integridad referencial (Priority: P2)

El restore se aplica en **una sola transacción** (todo o nada) y en **orden padre→hijo** para no dejar estado
parcial ni FKs rotas.

**Why this priority**: Un fallo a mitad de restore no debe dejar la base inconsistente (Art. V).

**Independent Test**: poblar base; forzar restore; verificar que tras éxito los conteos son los del backup y
las FKs son válidas; (opcional) verificar que un error durante el parseo no altera la base.

**Acceptance Scenarios**:
1. **Given** un backup válido, **When** se restaura, **Then** todas las escrituras ocurren en un único
   `writeTxn` (clear + putAll) y al final holdings existen antes que sus lotes/contribuciones.
2. **Given** un fallo de parseo previo a la transacción, **When** se intenta restaurar, **Then** la base no
   cambia.

### Edge Cases

- **v1 sin inversiones**: claves de inversiones ausentes → colecciones vacías; no error.
- **Colecciones vacías en v2**: `holdings: []` etc. → restore deja esas colecciones vacías sin error.
- **`settings = null`** en el JSON → no se escribe settings (comportamiento actual conservado) o se deja el
  default; documentado en `plan.md`.
- **Fechas nulas**: `navUpdatedAt`, `manualUpdatedAt`, `deadline`, `lastExportDate`, `lastBackupDate` → viajan
  como `null` y se restauran como `null` (no como `now()`).
- **Holding sin lotes** (`nav`/`manual`): válido; no se inventan lotes.
- **`holdingId` huérfano** en el backup: el restore lo conserva tal cual (Isar no impone FK); se documenta
  como dato de origen, no se “repara”.
- **Versión futura**: `schemaVersion > 2` → rechazo con `FormatException` (“respaldo de una versión más
  nueva”).
- **Restore repetido (idempotencia)**: restaurar dos veces el mismo backup deja el mismo estado.
- **`importRecords`**: no referencia nada; se restauran tal cual.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `BackupService.schemaVersion` MUST ser **`2`**.
- **FR-002**: `_snapshot()` MUST serializar **`holdings`** con todos los campos del modelo `Holding`
  (`id, ticker, name, assetClass, quantityBps, avgCostBps, currency, broker, createdAt, valuationMode,
  navBps, navUpdatedAt, manualValueBps, manualUpdatedAt, investedBps`).
- **FR-003**: `_snapshot()` MUST serializar **`holdingContributions`** (`id, holdingId, date, amountBps,
  unitsBps, navBps`).
- **FR-004**: `_snapshot()` MUST serializar **`priceSnapshots`** (`id, ticker, priceBps, changePctBps,
  currency, asOf`).
- **FR-005**: `_snapshot()` MUST serializar **`investmentLots`** (`id, holdingId, ticker, purchaseDate,
  quantityBps, pricePerShareBps, commissionBps, currency, origin, createdAt, remainingQtyBps`).
- **FR-006**: `_snapshot()` MUST serializar **`importRecords`** (`id, fileName, importedAt, imported,
  skipped`) — cobertura total de colecciones (ver `ADR-008`).
- **FR-007**: `settings` MUST incluir **`localeMode`** y **todos** los campos escalares de `AppSettings`
  (`pinHash, biometricEnabled, reminderEnabled, reminderHour, reminderMinute, defaultCurrency, themeMode,
  localeMode, themeChoiceMade, userName, isImported, onboardingDone, investmentsEnabled, navReminderEnabled,
  voiceEntryEnabled, lastExportDate, lastBackupDate, avatarPath, fabFracX, fabFracY, dbSchemaVersion`).
- **FR-008**: `restoreJson()` MUST leer cada colección nueva con patrón **clave-ausente = lista vacía**
  (`(data['x'] as List? ?? [])`) para compatibilidad v1.
- **FR-009**: `restoreJson()` MUST validar `schemaVersion`: entero, `>= 1`, `<= 2`; rechazar ausente/no
  entero/`> 2` con `FormatException`.
- **FR-010**: `restoreJson()` MUST ser **full-replace atómico**: en un único `writeTxn`, limpiar todas las
  colecciones gestionadas y reinsertar todas, preservando `id`.
- **FR-011**: El orden de restore MUST respetar padres antes que hijos:
  `categories → recurringRules → budgets → savingsGoals → savingsContributions → transactions → holdings →
  holdingContributions → investmentLots → priceSnapshots → importRecords → settings`.
- **FR-012**: Todos los montos MUST preservarse como **enteros** (`amountBps`/`*Bps`), sin conversión a
  `double`/float en ningún punto del round-trip (Constitución Art. V).
- **FR-013**: La constante `BackupService.collections` MUST reflejar las **12** colecciones gestionadas
  (11 de datos + `settings`) en orden coherente con FR-011.
- **FR-014**: `exportAndShare()` y `restoreFile()` MUST seguir siendo coherentes con `_snapshot()` /
  `restoreJson()` (sin lógica duplicada divergente).
- **FR-015**: Tras un restore exitoso, la pantalla de datos MUST invalidar los providers de inversiones
  (`holdingsProvider`, `latestPricesProvider`, `holdingLotsProvider`, y repos de holding/lote) además de los
  ya invalidados, para que la UI refleje los datos restaurados sin reiniciar la app (Constitución Art. VI).
- **FR-016**: Export/restore MUST funcionar **offline** (sin red) (Constitución Art. I).
- **FR-017**: Un fallo de parseo antes de la transacción MUST dejar la base **intacta** (no escritura
  parcial).

### Key Entities

- **`Holding`** (inversión): posición de un ticker con agregados derivados (`quantityBps`, `avgCostBps`,
  `investedBps`) y estado de valuación (`valuationMode`, `navBps`, `manualValueBps`). Raíz de FKs de sus
  hijos.
- **`HoldingContribution`**: aporte de caja a un holding (`holdingId`, `amountBps`, `unitsBps`, `navBps`).
- **`PriceSnapshot`**: precio cacheado por ticker (`ticker`, `priceBps`, `changePctBps`, `currency`, `asOf`);
  independiente de holdings (se relaciona por `ticker`).
- **`InvestmentLot`**: compra concreta (`holdingId`, `ticker`, `purchaseDate`, `quantityBps`,
  `pricePerShareBps`, `commissionBps`, `currency`, `origin`, `remainingQtyBps`). Hijo de `Holding`.
- **`ImportRecord`**: registro de importaciones (`fileName`, `importedAt`, `imported`, `skipped`); sin FKs.
- **`AppSettings`**: singleton (`id = 0`) con toda la configuración de usuario, incluido `localeMode` y
  `dbSchemaVersion`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Un `exportJson()` sobre una base con 1 holding + ≥2 lotes + ≥2 contribuciones + ≥1 snapshot
  produce un JSON con `schemaVersion == 2` y esas 4 claves presentes; **test unitario** verifica conteos y
  campos.
- **SC-002**: Tras `restoreJson()` sobre una base mutada/vacía, las 4 colecciones de inversiones se
  reconstruyen **idénticas** (conteos y campos uno a uno); **test unitario**.
- **SC-003**: Todos los montos (`amountBps`, `quantityBps`, `pricePerShareBps`, `commissionBps`,
  `investedBps`, `navBps`, `unitsBps`) se preservan **exactos** en el round-trip (0 deriva); **test unitario**
  con valores no triviales.
- **SC-004**: Un JSON **v1** (sin claves de inversiones ni `localeMode`) se restaura **sin error**; las
  colecciones ausentes quedan vacías y `localeMode == 'es'`; **test unitario**.
- **SC-005**: `localeMode` se persiste y restaura fielmente para `'es'`, `'en'` y `'system'`; **test
  unitario**.
- **SC-006**: Todos los campos de `AppSettings` no-default sobreviven el round-trip; **test unitario**.
- **SC-007**: Cada `holdingId` de lotes y contribuciones restaurados referencia un holding restaurado
  presente (FK consistente); **test unitario**.
- **SC-008**: `BackupService.collections` enumera exactamente las 12 colecciones esperadas; **test unitario**
  que compara con el conjunto canónico (evita olvidos futuros).
- **SC-009**: Restaurar un `schemaVersion > 2` lanza `FormatException`; restaurar `1` y `2` no lanza; **test**
  unitario.
- **SC-010**: Restore es atómico (un `writeTxn`) y respeta orden padre→hijo; verificado por inspección de
  código + test de round-trip.
- **SC-011**: **Cero regresiones**: la suite existente (incluida `test/data/services/backup_service_test.dart`)
  sigue en verde y `flutter analyze` reporta 0 issues.
- **SC-012**: Las strings de UI no cambian en esta fase salvo las ya existentes; no se introducen literales
  nuevos hardcodeados (no aplica i18n nueva — el backup es servicio, no UI de texto).

## Assumptions

- El archivo `.noova` sigue siendo **JSON plano local**; no se introduce cifrado/compresión en v2.
- El **restore es full-replace**: reemplaza TODAS las colecciones gestionadas por el contenido del backup
  (coherente con el diálogo actual “Esto reemplazará TODOS los datos actuales…”). Por tanto, restaurar un
  backup **v1** deja las colecciones de inversiones **vacías** — comportamiento esperado de “restaurar un
  snapshot”, no un bug.
- `AppSettings` es singleton `id = 0`; se restaura un único registro.
- Los `id` (autoIncrement) se **preservan** para mantener FKs consistentes.
- `importRecords` se incluye por decisión de `ADR-008` (cobertura total; es dato del usuario, sin FKs).
- Los campos `double` (`fabFracX`, `fabFracY`) son **posiciones de UI**, no montos; su serialización como
  número no viola Art. V (que aplica a **dinero**).
- El versionado del backup (`schemaVersion`) es **independiente** del versionado de migraciones de datos
  (`AppSettings.dbSchemaVersion`); ver `ADR-008` D5.
- `graphify` no está disponible en el entorno; el impacto se verificó por inspección directa (ver `plan.md`).

## Out of Scope

- Cifrado, compresión o firma del archivo de respaldo.
- Sincronización/nube, multi-dispositivo, merge o versionado incremental.
- Backup selectivo (por colección, por rango de fechas, “solo inversiones”).
- Migrar formatos de esquema Isar entre builds (gobierna `MigrationRunner`/`dbSchemaVersion`).
- Cambios de UI de texto nuevos, rediseño de la pantalla de datos, o cambios de comportamiento del file
  picker.
- Tocar `lib/` en esta tarea de planificación (BK-T1). No crear rama. No tocar keystore/CI/Obtainium/release.

## Clarifications

No hay ambigüedades bloqueantes. Quedan fijados aquí: colecciones a cubrir (4 de inversiones + `importRecords`
por ADR), `schemaVersion = 2`, compatibilidad v1 (clave ausente = vacía), `localeMode` + settings completos,
round-trip exacto en enteros, orden/FK y atomicidad. Las decisiones técnicas de **mapeo de campos exacto,
estrategia de compatibilidad, orden de restore y plan de tests** se resuelven y justifican en `plan.md` y
`adr/ADR-008-*.md`.
