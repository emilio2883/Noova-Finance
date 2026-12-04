# ADR-008 — Cobertura total de colecciones en el backup y versionado v1 → v2

- **Estado**: Aceptado
- **Fecha**: 2026-12-04
- **Feature**: `008-backup-inversiones`
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas
  (tests/lint/CI)
- **Relacionados**: `specs/008-backup-inversiones/spec.md`, `plan.md`, `lib/data/services/backup_service.dart`
  (HEAD `ace57cf`), `lib/data/migrations/migration_runner.dart`, `lib/data/migrations/lots_migration.dart`,
  Constitución (`Art. I`, `Art. IV`, `Art. V`, `Art. VI`), ADR-007 (lotes/migración)

---

## 1. Contexto

El respaldo local (`.noova`, JSON versionado) en `lib/data/services/backup_service.dart` (HEAD `ace57cf`)
tiene `schemaVersion = 1` y solo serializa 7 elementos: `transactions`, `categories`, `budgets`,
`recurringRules`, `savingsGoals`, `savingsContributions` y `settings`. Sin embargo, el esquema Isar registra
**12 colecciones** (`lib/data/database.dart`). Las 5 no respaldadas son:

- `Holding` (posiciones de inversión),
- `HoldingContribution` (aportes),
- `PriceSnapshot` (precios cacheados),
- `InvestmentLot` (lotes de compra), e
- `ImportRecord` (auditoría de importaciones).

Además, el objeto `settings` serializado omite varios campos de `AppSettings`, en particular **`localeMode`**
(Cambio 4) y `dbSchemaVersion`. Como consecuencia: **un backup/restore hoy pierde el 100% de las inversiones y
parte de la configuración del usuario (incluido el idioma)**.

Al extender la cobertura surgen decisiones que condicionan el formato y la compatibilidad:

1. ¿Se incluye **`ImportRecord`** (es una colección, pero es un *log* de importaciones, no dato financiero)?
2. ¿Cómo versionar el salto **v1 → v2** sin romper la restauración de respaldos existentes (v1 sin inversiones)?
3. ¿Qué semántica tiene el restore cuando un backup **no trae** ciertas claves (v1)?
4. ¿Se persiste **solo `localeMode`** o **todo `AppSettings`**?
5. ¿Cómo se relaciona el **`schemaVersion` del backup** con **`AppSettings.dbSchemaVersion`** (migraciones)?

---

## 2. Decisiones

### D1 — Incluir `ImportRecord`: cobertura total de colecciones (**Sí**)

**Decisión:** el backup v2 incluye **las 12 colecciones** del esquema Isar, incluida `ImportRecord`.

**Rationale:**
- El objetivo es un **guardrail de datos completo**: “todas las colecciones de datos de usuario”. Excluir una
  colección deja la promesa incompleta y crea una categoría mental ambigua (“casi todas”).
- `ImportRecord` es **dato del usuario** (qué archivos importó, cuándo, cuántas filas). Perderlo degrada la
  experiencia (historial de importaciones) sin razón técnica.
- Es **aditivo y barato**: 5 campos, sin FKs, sin riesgo de integridad. El costo de incluirlo es mínimo y el
  beneficio es una regla simple y verificable (“backup = 100% de colecciones”).
- Permite un **test guardián** (comparar `BackupService.collections` con el set canónico de 12) que evita
  olvidos futuros (ver `plan.md` §7, T-08).

**Consecuencias:**
- `collections` pasa a 12; el JSON v2 añade la clave `importRecords`.
- Un v1 (sin la clave) se restaura con `importRecords` vacíos (ver D3).
- Alternativa descartada: excluirlo por ser “log reciclable”. Se rechaza porque el propósito declarado es
  cobertura total y porque excluirlo exige una regla especial (“todas salvo…”), más compleja y propensa a
  error.

### D2 — Versionado del backup por `schemaVersion` entero, bump 1 → 2 (sin migración de formato)

**Decisión:** el formato del respaldo se versiona con el entero `schemaVersion`. v2 = **`2`**. No se
introduce migrador de JSON: v1 y v2 son **el mismo formato JSON con claves aditivas**, y el parser tolera
claves ausentes.

**Rationale:**
- El cambio es **puramente aditivo** (nuevas claves + nuevos campos de settings); no hay renombrados ni
  cambios de tipo. Un “migrador de formato” sería sobre-ingeniería (Art. IV Simplicity/YAGNI).
- El entero permite **rechazar** respaldos de versiones futuras (`> 2`) y **aceptar** `1` y `2`, tal como ya
  hace `restoreJson` (`version is! int || version < 1` → inválido; `version > schemaVersion` → futuro).
- Mantener un único número simple facilita el razonamiento y la verificación.

**Consecuencias:**
- Export escribe `schemaVersion: 2`.
- Restore acepta `{1, 2}` y rechaza `> 2` con `FormatException`.
- El test T-09 fija este contrato.

### D3 — Restore = full-replace; clave ausente = colección vacía

**Decisión:** el restore **reemplaza por completo** todas las colecciones gestionadas (clear + insert en un
único `writeTxn`). Una colección **ausente** en el JSON se interpreta como **lista vacía**.

**Rationale:**
- Es coherente con la UX actual del diálogo: *“Esto reemplazará TODOS los datos actuales con el contenido del
  respaldo”* (`settings_data_screen.dart`). El usuario espera que el estado tras restaurar **iguale** el
  snapshot.
- “Clave ausente = vacía” hace la **compatibilidad v1 trivial** (un v1 no trae holdings ⇒ quedan vacías) sin
  ramas especiales por versión: el parser usa `(data['x'] as List? ?? [])` para todas las colecciones.
- Evita estados híbridos sorprendentes (mezclar datos actuales de una colección con los del backup).

**Consecuencias / nota explícita:**
- Restaurar un backup **v1** sobre un dispositivo con inversiones **deja las inversiones vacías**. Esto es el
  comportamiento **esperado** de restaurar un snapshot antiguo (que no las tenía), **no** un bug. Se documenta
  en `spec.md` (Assumptions) y `plan.md` §4.3.
- Un JSON v2 con `holdings: []` produce el mismo resultado (vacío).
- Alternativa descartada: *“preservar inversiones actuales si la clave falta”*. Se rechaza porque produce un
  estado que **no** equivale al respaldo y rompe la semántica de “restaurar”.

### D4 — Persistir **todo** `AppSettings` (incl. `localeMode` y `dbSchemaVersion`), no solo `localeMode`

**Decisión:** la serialización de `settings` cubre **todos** los campos escalares de `AppSettings`, no
únicamente `localeMode`.

**Rationale:**
- Hoy `restoreJson` reconstruye `AppSettings` con un subconjunto de campos; el resto vuelve a **defaults**
  (p. ej. `onboardingDone=false` re-dispara onboarding, `investmentsEnabled=false` oculta Inversiones,
  `navReminderEnabled`/`voiceEntryEnabled` se resetean, se pierde `avatarPath` y la posición del FAB). Eso es
  **pérdida de configuración**, que contradice el guardrail “sin pérdida de datos” (Art. V) y la consistencia
  de UX (Art. VI).
- `localeMode` es el caso **reportado** (Cambio 4), pero es **un campo más** del mismo problema. Persistir el
  modelo completo es más simple y correcto que una lista blanca parcial que habrá que ampliar en cada cambio.
- Persistir `dbSchemaVersion` evita re-ejecutar migraciones de datos ya aplicadas en el origen (ver D5).

**Consecuencias:**
- El objeto `settings` de v2 añade ★ los campos faltantes (ver mapping en `plan.md` §3.6).
- `restoreJson` construye `AppSettings` completo con defaults por campo.
- `fabFracX/Y` (double, posiciones de UI, **no dinero**) se serializan como número; no viola Art. V.
- Alternativa descartada: persistir solo `localeMode`. Se rechaza por dejar una deuda de fidelidad conocida.

### D5 — Separar “versión del backup” de “versión de migraciones de datos”

**Decisión:** `BackupService.schemaVersion` (formato del respaldo, 1/2) y `AppSettings.dbSchemaVersion`
(migraciones de datos de la app, 0→1 lotes) son **conceptos independientes** y **no se reutilizan** entre sí.
El backup **transporta** `dbSchemaVersion` como un campo de settings (D4), pero **el backup no ejecuta**
migraciones ni interpreta `dbSchemaVersion` para decidir el parseo.

**Rationale:**
- Confundirlos acopla dos ciclos de vida distintos: el formato del archivo y el esquema de datos local. Un
  respaldo viejo puede tener `schemaVersion=1` y provenir de una app con `dbSchemaVersion` 0 o 1; son ejes
  ortogonales.
- Mantenerlos separados preserva la claridad y evita que un restore “decida” migrar datos.
- La idempotencia de `LotsMigration.upgrade` (salta holdings que ya tienen lotes) es la **red de seguridad**
  si `dbSchemaVersion` restaurado fuera `0`: re-ejecutar no duplica lotes (hallazgo verificado en
  `lots_migration.dart`).

**Consecuencias:**
- `MigrationRunner` sigue siendo el único que interpreta `dbSchemaVersion`, al arranque (`main.dart`).
- `BackupService` es agnóstico a migraciones de datos.
- Se documenta la distinción en glosario (`spec.md`) y §4.4 (`plan.md`).

---

## 3. Consecuencias globales

- **Positivas**: backup/restore pasa a ser un guardrail **completo** (inversiones + config + importaciones);
  round-trip fiel con montos exactos; compatibilidad v1 sin regresiones; regla simple (“12 colecciones”)
  verificable por test guardián.
- **Negativas / costos**: mayor tamaño del JSON (aceptable: local, sin red); responsabilidad de mantener
  `collections` sincronizada (mitigada por T-08); leve ampliación de scope de settings (D4) respecto a la
  petición mínima.
- **Neutras**: no cambia el esquema Isar ni requiere migración de datos; `database.dart` y
  `migrations/` no se tocan.

## 4. Alternativas consideradas (resumen)

| Alternativa | Veredicto |
|---|---|
| Excluir `ImportRecord` del backup | Rechazada (rompe “cobertura total”, exige regla especial). |
| Migrador de formato JSON v1→v2 | Rechazada (cambio aditivo; sobre-ingeniería, Art. IV). |
| Preservar inversiones actuales si la clave falta | Rechazada (rompe semántica de “restaurar un snapshot”). |
| Persistir solo `localeMode` | Rechazada (deja pérdida de config conocida). |
| Reutilizar `schemaVersion` para migraciones de datos | Rechazada (acopla ciclos de vida distintos, D5). |

## 5. Referencias

- `specs/008-backup-inversiones/spec.md` (requisitos FR-001..017, SC-001..011)
- `specs/008-backup-inversiones/plan.md` (mapeo de campos §3, versionado §4, orden §5, tests §7)
- `lib/data/services/backup_service.dart` (estado actual, HEAD `ace57cf`)
- `lib/data/database.dart` (12 esquemas registrados)
- `lib/data/migrations/migration_runner.dart`, `lots_migration.dart` (idempotencia)
- Constitución Noova Finance — `Art. I` (offline), `Art. IV` (simplicity), `Art. V` (data integrity),
  `Art. VI` (UX)
- ADR-007 — Lotes como entidad y migración versionada/reversible
