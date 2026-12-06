# Data Model — Préstamos (`013-prestamos`, greenfield)

**Feature**: `013-prestamos`
**Fecha**: 2026-12-05 · **HEAD de referencia**: `main` (rama de trabajo en T2; esta tarea T1 no crea branch)
**Estado**: Draft de diseño (no implementado)
**Documentos relacionados**: `spec.md`, `plan.md`, `adr/ADR-013-prestamos-real-vs-calc.md`

> Esquema de datos del módulo **Préstamos**: 4 colecciones Isar nuevas (`Loan`, `ConditionSegment`,
> `LoanPayment`, `Strategy`), un campo aditivo en `RecurringRule`, y tipos derivados **no persistidos**
> (`AmortRow`, `LoanPlan`, `StrategyComparison`).
> **Unidades monetarias y de tasa: `int` en diezmilésimas (bps = 1/10 000). Nunca `double` (Art. V).**
> Este documento describe el modelo; **no** es código de producción y **no** toca `lib/`.

---

## 1. Resumen del modelo

```
Loan (nueva, 1)
 │  id
 │  principalBps, fechaEmision, diaPago, baseAnual, convencion, modo
 │  saldoInicialBps?, ajusteInicialBps, feciBps, moneda, estado, notas?, createdAt
 │
 ├── 1..N ConditionSegment   (tramos de condiciones en el tiempo; loanId @Index)
 ├── 0..N LoanPayment        (pagos reales; loanId @Index, importHash @Index)
 └── 0..N Strategy           (escenarios guardados; loanId @Index)

RecurringRule (EXISTENTE)  +  int? loanId   (campo ADITIVO → liga la cuota recurrente a un préstamo)
```

Regla de oro: **`Loan` + `ConditionSegment` + `LoanPayment` son la fuente de verdad**; el plan
(`AmortRow`/`LoanPlan`) es **derivado** y **no se persiste** (se recalcula con `loan_calculator` a
partir de la configuración). `Strategy` es la única que persiste un escenario, como *input* (parámetros +
resumen de impacto), nunca como plan materializado.

Convención de nombres/estructura idéntica al módulo de inversiones (`007-lotes`): `lib/data/models/*.dart`
con `@collection`, `part '*.g.dart'`, `@Enumerated(EnumType.name)`, `@Index`; repositorios en
`lib/data/repositories/`; servicios estáticos con `Decimal` en `lib/data/services/`.

---

## 2. `Loan` (nueva colección Isar)

Archivo previsto: `lib/data/models/loan.dart` (`@collection`, `part 'loan.g.dart'`).

| Campo | Tipo Dart / Isar | Unidad | Oblig. | Default | Descripción |
|-------|------------------|--------|:------:|---------|-------------|
| `id` | `Id` / `long` | — | auto | `Isar.autoIncrement` | PK. |
| `nombre` | `String` / `string` | — | sí | `''` | Nombre del préstamo (p. ej. "Préstamo Consumo GG"). |
| `banco` | `String?` / `string` | — | no | `null` | Banco / entidad (opcional). |
| `principalBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | Monto del préstamo (**informativo** en `real`, base en `calc` si no hay saldo inicial, D3). `> 0`. |
| `fechaEmision` | `DateTime` / `dateTime` | fecha | sí | `DateTime.now()` | Fecha de emisión/desembolso. Punto de arranque inicial. |
| `diaPago` | `int` / `long` | día (1–31) | sí | `1` | Día de pago mensual (clamp a fin de mes). |
| `baseAnual` | `int` / `long` | días (360/365) | sí | `360` | Base anual para el cálculo de días (30/360/actual). |
| `convencion` | `enum` `Convencion` | — | sí | `conv30360` | `conv30360` \| `actual360` \| `actual365` (`@Enumerated(EnumType.name)`). |
| `modo` | `enum` `ModoPrestamo` | — | sí | `calc` | `real` (interés del banco) \| `calc` (fórmula). |
| `saldoInicialBps` | `int?` / `long` | diezmilésimas de moneda | no | `null` | Saldo de arranque del `calc` si difiere del principal (D3). `null` ⇒ usa `principalBps`. |
| `ajusteInicialBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | Ajuste inicial del primer **pago real** (D2). `>= 0`. |
| `feciBps` | `int` / `long` | diezmilésimas (tasa) | sí | `0` | Tasa FECI por período (aplicada sobre saldo). `>= 0`. |
| `moneda` | `String` / `string` | — | sí | `'USD'` | `USD` \| `PAB` (1:1, sin FX). |
| `estado` | `enum` `EstadoPrestamo` | — | sí | `activo` | `activo` \| `liquidado`. |
| `notas` | `String?` / `string` | — | no | `null` | Notas libres. |
| `createdAt` | `DateTime` / `dateTime` | fecha-hora | sí | `DateTime.now()` | Auditoría de creación. |

Enums:

```dart
enum Convencion { conv30360, actual360, actual365 }
enum ModoPrestamo { real, calc }
enum EstadoPrestamo { activo, liquidado }
```

### 2.1 Invariantes de `Loan`

- `principalBps > 0`; `ajusteInicialBps >= 0`; `feciBps >= 0`.
- `diaPago ∈ [1,31]`; `baseAnual ∈ {360,365}`.
- `moneda ∈ {USD, PAB}`.
- `saldoInicialBps == null || saldoInicialBps >= 0`.
- Un `Loan` debe tener **≥ 1 `ConditionSegment`** (validado en UI/repo, no en el modelo para no impedir import/backup parcial).

---

## 3. `ConditionSegment` (nueva colección Isar)

Archivo previsto: `lib/data/models/condition_segment.dart`.

| Campo | Tipo Dart / Isar | Unidad | Oblig. | Default | Descripción |
|-------|------------------|--------|:------:|---------|-------------|
| `id` | `Id` / `long` | — | auto | `Isar.autoIncrement` | PK. |
| `loanId` | `int` / `long` **`@Index`** | — | sí | `0` | FK lógica a `Loan.id`. |
| `fechaInicio` | `DateTime` / `dateTime` | fecha | sí | — | Inicio de vigencia del tramo. |
| `fechaFin` | `DateTime?` / `dateTime` | fecha | no | `null` | Fin (informativa; día antes del siguiente tramo). `null` = tramo **en curso**. |
| `tasaBps` | `int` / `long` | diezmilésimas (tasa) | sí | `0` | Tasa anual del tramo (5.5% = `550`). |
| `cuotaBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | **Cuota total del período** (incluye cargos). `> 0`. |
| `seguroBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | Seguro del período. `>= 0`. |
| `comisionBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | Comisión del período. `>= 0`. |

**Resolución de tramo por fecha (D-condiciones):** para un período cuyo pago cae en `d`, se usa el
`ConditionSegment` con **mayor `fechaInicio ≤ d`** (desempate: el más reciente). `fechaFin` **no** decide
el cálculo (es derivada para mostrar). Invariante de UI: los tramos de un préstamo **no** se solapan y se
mantienen ordenados; al agregar uno nuevo, el `fechaFin` del anterior se recalcula = `nuevo.fechaInicio − 1 día`.

---

## 4. `LoanPayment` (nueva colección Isar)

Archivo previsto: `lib/data/models/loan_payment.dart`.

| Campo | Tipo Dart / Isar | Unidad | Oblig. | Default | Descripción |
|-------|------------------|--------|:------:|---------|-------------|
| `id` | `Id` / `long` | — | auto | `Isar.autoIncrement` | PK. |
| `loanId` | `int` / `long` **`@Index`** | — | sí | `0` | FK lógica a `Loan.id`. |
| `fecha` | `DateTime` / `dateTime` | fecha | sí | — | Fecha del pago real (posteo del banco). |
| `cuotaBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | Cuota **cobrada** por el banco (incluye cargos). |
| `interesRealBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | **Interés real** del banco. **`0` = desconocido** ⇒ el motor calcula por fórmula (ver §8). |
| `feciBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | FECI cobrada en el pago. |
| `seguroBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | Seguro cobrado. |
| `comisionBps` | `int` / `long` | diezmilésimas de moneda | sí | `0` | Comisión cobrada. |
| `origen` | `enum` `OrigenPago` | — | sí | `manual` | `manual` \| `importado` \| `recurrente`. |
| `recurringRuleId` | `int?` / `long` | — | no | `null` | FK lógica a la `RecurringRule` que lo generó (idempotencia). |
| `importHash` | `String?` / `string` **`@Index`** | — | no | `null` | Hash para idempotencia de import/recurrente (reservado; el import es `013.1`). |

Enums: `enum OrigenPago { manual, importado, recurrente }`.

**Invariantes:** `cuotaBps > 0`; `interesRealBps >= 0`; cargos `>= 0`; `fecha` única por `loanId`
(no dos pagos el mismo día; valida UI/repo). `importHash` (si no `null`) **único global**.

---

## 5. `Strategy` (nueva colección Isar)

Archivo previsto: `lib/data/models/strategy.dart`.

| Campo | Tipo Dart / Isar | Unidad | Oblig. | Default | Descripción |
|-------|------------------|--------|:------:|---------|-------------|
| `id` | `Id` / `long` | — | auto | `Isar.autoIncrement` | PK. |
| `loanId` | `int` / `long` **`@Index`** | — | sí | `0` | FK lógica a `Loan.id`. |
| `nombre` | `String` / `string` | — | sí | `''` | Nombre del escenario. |
| `tipo` | `enum` `TipoEstrategia` | — | sí | `abonoMensual` | `abonoMensual` \| `cuotaPct` \| `abonoAnual` \| `pagoUnico` \| `metaFecha` \| `refinanciar` (**reservado, fuera de v1**). |
| `paramsJson` | `String` / `string` | — | sí | `'{}'` | Parámetros serializados (`{"montoBps":30000}` etc.), `int` bps. |
| `impactoResumen` | `String?` / `string` | — | no | `null` | Texto es con el impacto (`"Abonar $300/mes…"`), cache de presentación. |
| `createdAt` | `DateTime` / `dateTime` | fecha-hora | sí | `DateTime.now()` | Auditoría. |

Enums: `enum TipoEstrategia { abonoMensual, cuotaPct, abonoAnual, pagoUnico, metaFecha, refinanciar }`.
`refinanciar` queda en el enum por estabilidad de esquema pero el `strategy_engine` v1 **no lo implementa**
(queda oculto en UI).

---

## 6. `RecurringRule` (existente) — campo aditivo `loanId`

Se añade **un solo campo opcional** a `lib/data/models/recurring_rule.dart`:

| Campo | Tipo | Default | Descripción |
|-------|------|---------|-------------|
| `loanId` | `int?` | `null` | Si no es `null`, la regla está ligada a un préstamo; al confirmarse el período, `RecurringGenerator` crea un `LoanPayment` (`origen=recurrente`). |

- Cambio **aditivo, no destructivo**: `null` en todas las reglas existentes. Isar lo migra solo; requiere
  `build_runner` para regenerar `recurring_rule.g.dart` (`readLongOrNull`).
- La regla recurrente **no** cambia su comportamiento de transacciones; sólo **además** crea el `LoanPayment`.

---

## 7. Tipos derivados (NO persistidos)

Definidos en `lib/data/services/loan_calculator.dart` y `strategy_engine.dart`. Todo en `Decimal`.

### 7.1 `AmortRow`

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `fecha` | `DateTime` | Fecha del período. |
| `dias` | `int` | Días del período (`30` en 30/360). |
| `tasa` | `Decimal` | Tasa anual aplicada (para mostrar). |
| `interes` | `Decimal` | Interés del período (real o calculado), redondeado a 2. |
| `feci` | `Decimal` | FECI del período. |
| `seguro` | `Decimal` | Seguro del período. |
| `comision` | `Decimal` | Comisión del período. |
| `capital` | `Decimal` | Capital amortizado (neto de ajuste en pago 1 real). |
| `totalPagado` | `Decimal` | `interes + feci + seguro + comision + capital` (fila). |
| `saldo` | `Decimal` | Saldo insoluto tras el período. |
| `real` | `bool` | `true` si proviene de un `LoanPayment`; `false` si es proyectada con `calc`. |

### 7.2 `LoanPlan`

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `rows` | `List<AmortRow>` | Filas del plan (reales + proyectadas). |
| `interesTotal`, `capitalTotal`, `feciTotal`, `seguroTotal`, `comisionTotal` | `Decimal` | Totales Σ. |
| `totalPagadoAcum` | `Decimal` | `Σ rows.totalPagado` (KPI Resumen, D1). |
| `saldoActual` | `Decimal` | Último saldo (insoluto). |
| `cuotaVigente` | `Decimal` | Cuota del tramo en curso. |
| `fechaLiquidacion` | `DateTime?` | Fecha del último pago (`null` si no liquida). |
| `negAmort` | `bool` | `true` si el capital llegó a ≤ 0 (cuota insuficiente). |
| `alcanzadoLimite1500` | `bool` | `true` si se cortó por el tope de seguridad. |
| `liquidado` | `bool` | `true` si el saldo cerró en 0. |

### 7.3 `StrategyComparison` / resultado por estrategia

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `nombre` | `String` | Nombre del escenario. |
| `fechaLiquidacion` | `DateTime` | Fecha estimada de liquidación. |
| `mesesAhorrados` | `int` | `nProy(base) − nProy(estrategia)`. |
| `interesFuturoAhorrado` | `Decimal` | `Σinterés(proy base) − Σinterés(proy estrategia)`. |
| `totalPagado` | `Decimal` | Total pagado con la estrategia. |
| `descripcion` | `String` | Texto en español con el impacto. |
| `esMejor` | `bool` | Marca la mejor (mayor interés ahorrado). |

---

## 8. Semántica de `interesRealBps == 0` (pago recurrente sin interés conocido)

Punto de diseño que permite la integración **recurring → `LoanPayment`** sin romper el "cuadra al centavo":

- En modo `real`, si un `LoanPayment` tiene `interesRealBps == 0`, se interpreta como **"interés desconocido"**
  y el motor **calcula** el interés de ese período por la fórmula `calc` (sobre el saldo corriente). Así, una
  cuota recurrente recién confirmada (cuando aún no se conoce el desglose del banco) no fuerza un interés de
  `0.00` que descuadraría el plan.
- Si el usuario conoce el interés (lo edita en la tab Plan, o viene de un import de `013.1`), el valor `> 0`
  se usa tal cual (real).
- Un interés real de un préstamo de `0.00` es implausible; por eso `0` es un centinela seguro. **Confirmación
  requerida con el operador** (ver `plan.md` §9). Si se prefiere, la alternativa es un flag `interesConocido`
  (aditivo) — documentada como opción en ADR-013.

---

## 9. Registro en `AppDatabase` (`lib/data/database.dart`)

Añadir los 4 esquemas a la lista de `Isar.open([...])`:

```dart
import 'models/loan.dart';
import 'models/condition_segment.dart';
import 'models/loan_payment.dart';
import 'models/strategy.dart';
// …
_instance = await Isar.open(
  [
    /* … existentes … */
    InvestmentLotSchema,
    LoanSchema,               // NUEVO
    ConditionSegmentSchema,   // NUEVO
    LoanPaymentSchema,        // NUEVO
    StrategySchema,           // NUEVO
  ],
  directory: dir.path,
  name: 'noova_finance',
);
```

Las 4 colecciones son **aditivas**: Isar crea sus tablas sin destruir ni renombrar las existentes. El campo
`RecurringRule.loanId` también es aditivo. **No** hay migración destructiva a nivel Isar.

---

## 10. Versión de esquema y migración (V2 → V3)

### 10.1 Versión persistida

`AppSettings.dbSchemaVersion` (campo **ya existente**, hoy `= 2` tras `PinSecurityMigration`):

| Estado | Versión |
|--------|:-------:|
| Pre-lots | `0` |
| Tras `LotsMigration` | `1` |
| Tras `PinSecurityMigration` | `2` (**actual**) |
| Tras `LoansMigration` (este feature) | `3` |

### 10.2 `LoansMigration` (V2 → V3)

Nuevo `lib/data/migrations/loans_migration.dart` (`static const int targetVersion = 3`).

Como el cambio de esquema es **puramente aditivo** (4 colecciones nuevas + 1 campo opcional), **no hay
backfill de datos** que hacer. La migración es un **cortafuegos de versión** idempotente:

| Paso | Acción |
|------|--------|
| 1 | Leer `AppSettings.dbSchemaVersion`. Si `>= 3`, **no hacer nada** (idempotente). |
| 2 | (Opcional, saneo) No-op de datos: no hay filas que crear/transformar. Ningún `Loan` preexiste. |
| 3 | Persistir `dbSchemaVersion = 3` en `AppSettings` dentro de una `writeTxn`. |

### 10.3 Cableado en `MigrationRunner`

En `lib/data/migrations/migration_runner.dart`:

```dart
static const int currentVersion = LoansMigration.targetVersion; // 3
// …
if (version < 3) {
  await LoansMigration.upgrade(isar);
  version = 3;
}
```

- **Idempotente**: re-ejecutar es inocuo (versión `>= 3` corta). 
- **Reversible**: un downgrade deja las colecciones nuevas inertes para la versión anterior (que las ignora);
  `AppSettings.dbSchemaVersion` = 2 (la anterior no las usa). Sin pérdida de datos (los préstamos quedan en
  tablas que la versión vieja simplemente no lee). Ver ADR-013.

### 10.4 Matriz de compatibilidad

| Estado de la base | Versión nueva (V3) | Versión previa (V2) |
|-------------------|--------------------|---------------------|
| Previa (V2, sin préstamos) | Migra (registra colecciones; versión 3) | Funciona (ya era su estado) |
| Con préstamos (V3) | Funciona | Funciona (ignora `loans`/`conditionSegments`/`loanPayments`/`strategies`) |
| Revertida (V2 con tablas de préstamos residuales) | Re-migra idempotente | Funciona (ignora tablas) |

---

## 11. Ejemplo de datos (golden para tests)

**Préstamo del fixture** (`GG Plan de Pago v2.xlsx`), cargado como `Loan` + 2 `ConditionSegment` + 26 `LoanPayment`:

```
Loan:
  principalBps   = 3451500000   ($345.150,00)
  fechaEmision   = 2022-11-30
  diaPago        = 1
  baseAnual      = 360
  convencion     = conv30360
  modo           = real
  saldoInicialBps= null
  ajusteInicialBps = 189500     ($18,95)
  feciBps        = 0
  moneda         = USD
  estado         = activo

ConditionSegment[0]: fechaInicio=2022-11-30, fechaFin=2023-09-30, tasaBps=550, cuotaBps=19035500, seguroBps=241700, comisionBps=85600
ConditionSegment[1]: fechaInicio=2023-10-01, fechaFin=null,        tasaBps=625, cuotaBps=20099400, seguroBps=241700, comisionBps=85600

LoanPayment[1..26]: 26 pagos reales con interesRealBps de la tabla de spec.md §Datos de verificación
                    (p1=17.211.400, p2=15.813.000, p3=14.747.600, … p26=17.742.000 en bps = $×10^4),
                    feciBps=0, seguroBps=241700 ($24,17), comisionBps=85600 ($8,56)
```

Resultado del `loan_calculator.build(loan, conds, pagos)` (modo `real`):

- Fila 1: capital `130,73`, saldo `345.019,27`
- Fila 2: capital `289,52`, saldo `344.729,75`
- Fila 3: capital `396,06`, saldo `344.333,69`
- Fila 26: saldo `340.447,79`; `totalPagadoAcum` = `Σ rows.totalPagado`
- `negAmort = false`, `alcanzadoLimite1500 = false`

> Los valores exactos de capital/saldo de las 26 filas y los totales de control están en `spec.md`
> §Datos de verificación. T3 los usa como golden de la prueba 1.

**Préstamo sintético `calc` 30/360 (prueba 2):**

```
Loan: principalBps=2000000000 ($200.000), fechaEmision=día 0, diaPago=1, baseAnual=360,
      convencion=conv30360, modo=calc, saldoInicialBps=null, ajusteInicialBps=0, feciBps=0, moneda=USD
ConditionSegment: fechaInicio=emisión, fechaFin=null, tasaBps=750, cuotaBps=16311900 ($1.631,19 incl. 20 cargos), seguroBps=200000 ($20), comisionBps=0
→ cierra en 240 pagos, saldo 0,00, capital total 200.000,00, interés total ≈186.683,89, pago1=1250,00+361,19+20,00
```

---

## 12. Impacto en respaldo (hallazgo)

`lib/data/services/backup_service.dart` mantiene una lista explícita de `collections` a exportar/restaurar.
Para no perder préstamos en backup/restore, el `plan.md` incluye como tarea recomendada **extender
`BackupService`** para incluir `Loan`, `ConditionSegment`, `LoanPayment` y `Strategy` (o documentar
explícitamente el follow-up). Se documenta como riesgo en `plan.md` §8.

---

## 13. Trazabilidad

- Requisitos: `spec.md` FR-001…FR-024, SC-001…SC-008, US1–US6.
- Algoritmo/redondeo/migración/wiring: `plan.md` §3–§10.
- Decisiones D1–D5 + real vs calc + 30/360 vs actual: `adr/ADR-013-prestamos-real-vs-calc.md`.
