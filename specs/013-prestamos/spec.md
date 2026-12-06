# Feature Specification: Préstamos (plan de amortización, conciliación con banco y estrategias)

**Feature Branch**: `013-prestamos` (feature greenfield — `lib/features/loans` no existe)

**Created**: 2026-12-05

**Status**: Draft (diseño consolidado T1 — sin código, sin branch)

**Input**: Prompt validado del operador (`Key Feature/PROMPT-implementar-prestamos.md`) + mockups UX validados `Key Feature/Noova-Prestamo-Feature-Analysis.html` (v1), `v2-Estrategias`, `v3-Conciliacion`, `v4-PorCuota`, `v5-Condiciones` (y v6/v7 interactivos, referencia) + fixture `Key Feature/GG Plan de Pago v2.xlsx` (hoja `Historial` + hoja `New Feature`, fuente de verdad de los 26 intereses reales).

## Alcance

Módulo **Préstamos** para registrar préstamos y generar un **plan de amortización** con desglose **interés vs. capital al centavo**, condiciones por **tramo** en el tiempo y **estrategias** para liquidar antes con descripción de impacto. Dos modos de motor:

1. **Modo `real` (cuadrar con el banco, interés real por pago):** el plan usa el **interés real registrado en cada `LoanPayment`**; `capital = cuota − interésReal − FECI − seguro − comisión`; `saldo −= capital`. Reproduce el estado del banco **al centavo en todos los pagos**. Si faltan pagos reales, se **proyecta** el resto con `calc` (D5).
2. **Modo `calc` (30/360 o días reales):** sin interés del banco; el interés se calcula por fórmula sobre el saldo (`saldo × tasa/12` para 30/360; `saldo × tasa × días / base` para actual360/actual365).

Incluye en v1: modelos Isar + `loan_calculator` + `strategy_engine` + UI (lista, registro/edición, detalle con tabs **Resumen / Plan / Condiciones / Estrategias**) + **export Excel** (syncfusion) + integración **recurring → `LoanPayment`** + **dashboard de deuda consolidada** + migración/registro Isar.

**Fuera de v1** (spec `013.1` aparte, ver §Out of Scope): **import de estado de cuenta** (Excel/CSV del banco), **export PDF**, estrategia **`refinanciar`**.

## Glosario

- **bps (diezmilésimas)**: unidad entera de dinero/tasa en Isar (`5.5% = 550`, `$1.903,55 = 19035500`). **Todo el dinero y las tasas se guardan en `int` bps** y la aritmética se hace con `Decimal` (Art. V). **Nunca `double`/float.**
- **`Loan`**: préstamo (principal, emisión, día de pago, base anual, convención, modo, saldo inicial, ajuste inicial, FECI, moneda, estado).
- **`ConditionSegment` (tramo)**: condiciones vigentes en un rango de fechas (tasa, **cuota**, seguro, comisión, `fechaInicio`, `fechaFin`). Un préstamo tiene 1..N tramos; el último con `fechaFin = null` está **en curso**.
- **`LoanPayment` (pago real)**: pago efectivamente cobrado por el banco (fecha, cuota, **interés real**, FECI, seguro, comisión, origen). Solo en modo `real` / import.
- **`Strategy`**: escenario guardado para liquidar antes (`abonoMensual`, `cuotaPct`, `abonoAnual`, `pagoUnico`, `metaFecha`; `refinanciar` reservado, fuera de v1).
- **`AmortRow` (fila del plan)**: período con fecha, días, tasa, interés, FECI, seguro, comisión, capital, **TotalPagado** y saldo; `real` indica si proviene de un pago del banco.
- **Tramo resuelto por fecha**: para el período cuyo pago cae en `d`, se usa el `ConditionSegment` con **mayor `fechaInicio ≤ d`** (D-condiciones).
- **FECI**: cargo de seguro/costo financiero sobre el saldo (tasa en bps sobre el saldo por período).
- **negAmort (amortización negativa)**: la cuota no cubre interés + cargos ⇒ el capital no amortiza (≤ 0).
- **TotalPagado**: ver D1 (doble definición fila vs. KPI).

## Relación con cambios previos

- **`007-lotes-inversiones` / `data-model.md`**: fija el patrón de **colección Isar aditiva**, `@collection` + `part 'x.g.dart'`, `AppSettings.dbSchemaVersion` y `MigrationRunner` (V0→V1→V2). Este feature sigue ese mismo patrón y sube a **V3**.
- **`010-i18n-fase-b` / ADR-010**: toda cadena visible va al catálogo **ARB es/en** (sin *hardcode*).
- **`011-pin-security-harden` / ADR-011** y **`012-biometric-activation`**: los datos de deuda son **sensibles**; quedan protegidos por el PIN/biometría existentes. No se altera la seguridad.
- **`recurring_generator` / `recurring_rule`**: se **extiende** para poder ligar una regla recurrente a un préstamo y generar `LoanPayment` (ver plan §D-integración).
- **`excel_exporter` / `syncfusion_flutter_xlsio`**: se reutiliza el patrón de export para el plan.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Registrar un préstamo con sus condiciones por tramo (Priority: P1)

Como usuario, quiero registrar un préstamo (monto, banco, emisión, día de pago, base, convención, modo, saldo inicial, ajuste inicial, FECI) y sus **condiciones por tramo** (desde/hasta/tasa/cuota/seguro/comisión), para que la app genere su plan de amortización.

**Why this priority**: sin el registro y los tramos no existe plan; es la base de todo el feature.

**Independent Test**: Crear un préstamo de `$345.150`, emisión `2022-11-30`, día de pago 1, base 360, convención 30/360, modo `real`, `ajusteInicial = 18.95`; agregar tramo 1 (`2022-11-30`, 5.5%, cuota `1.903,55`, seguro `24,17`, comisión `8,56`) y tramo 2 (`2023-10-01`, 6.25%, cuota `2.009,94`, seguro `24,17`, comisión `8,56`). El préstamo aparece en la lista con saldo actual y badge de modo; el detalle abre en la tab **Resumen**.

**Acceptance Scenarios**:

1. **Given** un préstamo nuevo, **When** se guarda con ≥1 tramo válido, **Then** se persiste en Isar y aparece en la lista con saldo y cuota vigente calculados.
2. **Given** un préstamo con **dos** tramos, **When** se consulta el tramo de una fecha `d`, **Then** el motor usa el tramo con **mayor `fechaInicio ≤ d`** (el tramo 2 aplica desde `2023-10-01`).
3. **Given** un tramo no final, **When** se agrega un tramo posterior, **Then** el `fechaFin` del anterior se recalcula automáticamente (día antes del siguiente) y el último queda "en curso" (`fechaFin = null`).
4. **Given** un préstamo sin tramos, **When** se intenta guardar, **Then** se rechaza con validación clara (mínimo 1 tramo).

---

### User Story 2 - Modo `real`: cuadrar con el banco al centavo (Priority: P1)

Como usuario con el desglose del banco, quiero registrar el **interés real de cada pago** para que el plan reproduzca el estado del banco **exactamente al centavo**.

**Why this priority**: es el diferenciador central (el "cuadra siempre"); valida el motor con el fixture real.

**Independent Test**: Con el préstamo de US1 en modo `real`, cargar los **26 pagos reales** (interés real de la tabla §Datos de verificación). El plan debe mostrar pago 1 → capital `130.73` / saldo `345.019,27`; pago 2 → `289.52` / `344.729,75`; pago 3 → `396.06` / `344.333,69`; y **saldo final tras 26 pagos = `340.447,79`** con diferencia `0.0000` respecto al Excel (tolerancia ≤ `0.01`).

**Acceptance Scenarios**:

1. **Given** un préstamo `real` con 26 pagos reales, **When** se genera el plan, **Then** `capital_i = cuota_i − interésReal_i − FECI_i − seguro_i − comisión_i` (menos `ajusteInicial` **solo** en el primer pago real si `> 0`) y `saldo_i = saldo_{i−1} − capital_i` cuadran al centavo con la tabla.
2. **Given** el ajuste inicial `18.95 > 0`, **When** se calcula el pago 1, **Then** el capital es `= 130.73` (neto del ajuste) y **solo** en el pago 1; del pago 2 en adelante el ajuste **no** aplica.
3. **Given** que el banco no cobra FECI, **When** se registran FECI = 0, **Then** el componente FECI es `0.00` en todas las filas reales.
4. **Given** un pago real con cambio de tramo (pago 10, cuota `2.009,94`), **When** se genera, **Then** la cuota usada cambia de `1.903,55` a `2.009,94` a partir de `2023-10-01`.

---

### User Story 3 - Modo `calc`: calcular 30/360 y días reales (Priority: P1)

Como usuario sin el desglose del banco, quiero que la app **calcule** el interés por fórmula (30/360 o días reales) para obtener un plan completo.

**Why this priority**: cubre préstamos sin interés del banco; es un modo de primera clase del motor.

**Independent Test**: Préstamo `P = 200.000`, tasa `7.5%`, plazo `240`, seguro+comisión `20` por período, convención 30/360. El plan debe cerrar en **240 pagos con saldo `0.00`**, cuota total por período `1.631,19`, capital total `200.000,00`, interés total `≈ 186.684`, y pago 1 = `1.250,00` interés + `361,19` capital + `20,00` cargos.

**Acceptance Scenarios**:

1. **Given** `calc` 30/360, **When** se calcula cada período, **Then** `días = 30` y `interés = round2(saldo × tasa / 12)`.
2. **Given** `calc` actual360 / actual365, **When** se calcula cada período, **Then** `días = (fecha − fechaAnterior).inDays` e `interés = round2(saldo × tasa × días / base)`, con `base = 360` o `365` según la convención.
3. **Given** un plan `calc`, **When** el saldo es menor que el capital de la última cuota, **Then** el último capital se ajusta al saldo remanente para **cerrar en `0.00`** y el préstamo pasa a `liquidado`.

---

### User Story 4 - Tab Plan con TotalPagado por período e interés editable en modo real (Priority: P1)

Como usuario, quiero ver la tabla del plan período a período con columnas `# / Fecha / Días / Tasa / Interés / Seg+Com / FECI / Capital / TotalPagado / Saldo`, poder **editar el interés de cada pago real** y ver el **KPI Total Pagado acumulado** en Resumen.

**Why this priority**: es la vista operativa del feature; el "interés editable" es el equivalente a la columna del banco y dispara recálculo.

**Independent Test**: En modo `real`, la celda **Interés** de cada fila `real=true` es editable; editar el interés de un pago recalcula capital, saldo y todos los siguientes, y actualiza el KPI **Total Pagado** del Resumen. En modo `calc` la columna Interés es **solo lectura**.

**Acceptance Scenarios**:

1. **Given** el plan, **When** se muestra, **Then** cada fila muestra `TotalPagado = interés + FECI + seguro + comisión + capital` (período, **no** acumulado) y en la última columna el saldo del período.
2. **Given** el KPI "Total Pagado" del Resumen, **When** se calcula, **Then** es el **acumulado Σ filas** del `TotalPagado` (ver D1).
3. **Given** modo `real`, **When** el usuario edita el interés de un pago real, **Then** se persiste en el `LoanPayment` y se recalcula el plan completo (capital, saldo, totales).
4. **Given** modo `calc`, **When** el usuario intenta editar el interés, **Then** la celda está deshabilitada (read-only).
5. **Given** el plan, **When** el usuario pulsa "Exportar", **Then** se genera un `.xlsx` con la tabla del plan (syncfusion).

---

### User Story 5 - Estrategias para liquidar antes + meta por fecha (Priority: P2)

Como usuario, quiero comparar **estrategias** (abono mensual, % de cuota, abono anual, pago único, meta de fecha) con su **impacto** (fecha de liquidación, tiempo ganado, interés futuro ahorrado, descripción en español), para decidir cómo pagar antes.

**Why this priority**: alto valor, pero depende del motor; puede entregarse después del plan base. P2 (aditivo).

**Independent Test**: Con el préstamo de US2 y su porción proyectada, aplicar `+$300/mes`: el resultado muestra `mesesAhorrados > 0` e `interesFuturoAhorrado > 0` con descripción ("Abonar $300/mes adelanta la liquidación … y ahorra $… de intereses futuros."). Con **meta de fecha**, `requiredMonthlyExtra > 0` y la liquidación resultante `≤ meta`.

**Acceptance Scenarios**:

1. **Given** un préstamo con porción proyectada, **When** se compara una estrategia de `abonoMensual(monto)`, **Then** se calcula sobre la porción **proyectada** (los pagos reales quedan fijos): `interesFuturoAhorrado = Σinterés(proy base) − Σinterés(proy estrategia)`, `mesesAhorrados = nProy(base) − nProy(estrategia)`, `fechaLiquidacion`; se ordenan por interés ahorrado desc y se marca la "mejor".
2. **Given** la meta de fecha, **When** se pide el abono mensual extra necesario, **Then** se resuelve por **búsqueda binaria** y la proyección líquida en `≤ meta`.
3. **Given** varias estrategias guardadas, **When** se aplica una, **Then** se guarda como `Strategy` (nombre, tipo, `paramsJson`, `impactoResumen`) asociada al préstamo.

---

### User Story 6 - Export, integración recurrentes y deuda consolidada (Priority: P2)

Como usuario, quiero **exportar** el plan a Excel, que la **cuota recurrente** del préstamo genere un `LoanPayment` al confirmarse, y ver el **saldo insoluto de los préstamos** en el dashboard como **deuda consolidada**.

**Why this priority**: integración de valor; aditiva. P2.

**Independent Test**: (a) Export produce `.xlsx` legible con todas las filas; (b) una `RecurringRule` ligada al préstamo, al confirmarse el período, crea un `LoanPayment` (`origen=recurrente`, idempotente) y avanza el plan; (c) el dashboard muestra una tarjeta de **Deuda** con `Σ saldo insoluto` de préstamos activos, incluida en el patrimonio neto.

**Acceptance Scenarios**:

1. **Given** un plan calculado, **When** se exporta, **Then** el `.xlsx` contiene `# / Fecha / Días / Tasa / Interés / Seg+Com / FECI / Capital / TotalPagado / Saldo` con montos exactos (formateados con `Decimal`).
2. **Given** una regla recurrente ligada a un préstamo, **When** se genera el período (confirmación), **Then** se crea **un** `LoanPayment` con `importHash`/`recurringRuleId` para idempotencia (no duplica), y el plan real se recalcula.
3. **Given** ≥1 préstamo activo, **When** se abre el dashboard, **Then** la deuda consolidada = `Σ saldo insoluto` de préstamos `activo` y el patrimonio neto la refleja.

---

### Edge Cases

- **Sin pagos reales en modo `real`** (D5): no se bloquea; se **proyecta** con `calc` desde el último pago real (o desde la emisión si no hay ninguno), filas `real=false`.
- **Amortización negativa** (cuota < interés + cargos): `negAmort = true`, se detiene la iteración (no bucle infinito) y se avisa al usuario.
- **Tope de seguridad 1500 períodos**: si la proyección no cierra en 1500 períodos (p. ej. cuota insuficiente), se detiene y se marca `alcanzadoLimite1500`.
- **Ajuste inicial > 0 pero no hay pago real 1**: el ajuste **no** se aplica en `calc` (D2); solo en el primer pago **real**.
- **Cambio de tramo en curso**: la fecha `d` exactamente igual a `fechaInicio` de un tramo resuelve al tramo **nuevo** (`max fechaInicio ≤ d`).
- **Saldo inicial ≠ principal**: en `calc` se arranca de `saldoInicialBps` si existe, si no de `principalBps` (D3). `principal` es informativo.
- **Día de pago 29/30/31**: se hace *clamp* al último día del mes.
- **Redondeo**: cada componente se redondea a **2 decimales por período**; el capital de cierre se ajusta para dejar saldo `0.00` exacto.
- **Moneda**: USD/PAB 1:1 (sin FX en v1).
- **Editar interés real** hacia un valor que produzca `capital ≤ 0`: se marca `negAmort` en esa fila y se corta.
- **Préstamo liquidado**: no genera nuevas filas; la proyección termina.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El sistema MUST modelar `Loan`, `ConditionSegment`, `LoanPayment` y `Strategy` como **colecciones Isar** (`@collection`, `part '*.g.dart'`) con dinero/tasas en **`int` bps** y enums `@Enumerated(EnumType.name)`; ver `data-model.md`.
- **FR-002**: `Loan` MUST registrar `principalBps`, `fechaEmision`, `diaPago`, `baseAnual` (360|365), `convencion` (`conv30360`|`actual360`|`actual365`), `modo` (`real`|`calc`), `saldoInicialBps?`, `ajusteInicialBps` (default 0), `feciBps` (default 0), `moneda`, `estado` (`activo`|`liquidado`).
- **FR-003**: Un préstamo MUST tener **1..N `ConditionSegment`**; el motor MUST resolver el tramo de una fecha `d` como el de **mayor `fechaInicio ≤ d`**; `fechaFin` es informativa (día antes del siguiente tramo; el último en curso = `null`).
- **FR-004**: El motor MUST calcular las **fechas de pago** mensuales con `diaPago` (clamp a fin de mes) y `días = (fecha − fechaAnterior).inDays`; en `calc` 30/360, `días = 30`.
- **FR-005**: En modo `real`, el **interés** de cada pago MUST ser el `interesRealBps` del `LoanPayment`; `capital = cuota − interésReal − FECI − seguro − comisión` (−`ajusteInicialBps` **solo** en el primer pago real si `>0`); `saldo −= capital` (D2).
- **FR-006**: En modo `calc`, `interés = round2(saldo × tasa / 12)` (30/360) o `round2(saldo × tasa × días / base)` (actual360/365). **Todo con `Decimal`; redondeo a 2 decimales por período.**
- **FR-007**: La **FECI** de cada período MUST calcularse como `round2(saldo × feciRate × (30|días) / base)` (0 si `feciBps = 0`).
- **FR-008**: El **capital** y el **saldo** de cada fila MUST calcularse y redondearse a 2 decimales por período; el **último** capital se ajusta para cerrar en saldo `0.00`.
- **FR-009**: `TotalPagado` (fila) MUST ser `interés + FECI + seguro + comisión + capital` (**por período**, no acumulado). El **KPI "Total Pagado" del Resumen** MUST ser el **acumulado Σ filas** (D1). Para el pago 1 real con `ajusteInicialBps>0`, la fila refleja `cuota − ajusteInicialBps` (el ajuste se expone aparte; ver §Clarifications/§Preguntas).
- **FR-010**: Si `capital ≤ 0` (cuota no cubre interés + cargos) MUST marcar `negAmort = true` y **detener** la iteración (sin bucle); tope de seguridad **1500** períodos → `alcanzadoLimite1500`.
- **FR-011**: En modo `real` con pagos reales incompletos, MUST **proyectar** el resto con la fórmula `calc` desde el saldo/fecha del **último pago real** (filas `real=false`), **sin** bloquear (D5). Sin pagos reales, proyectar desde `saldoInicialBps ?? principalBps` en `fechaEmision`.
- **FR-012**: En modo `calc`, MUST arrancar de `saldoInicialBps` (si existe) o `principalBps` (D3); `principalBps` es informativo.
- **FR-013**: El **comparador de estrategias** MUST operar sobre la **porción proyectada** (los pagos reales quedan fijos): `interesFuturoAhorrado = Σinterés(proy base) − Σinterés(proy estrategia)`, `mesesAhorrados = nProy(base) − nProy(estrategia)`, `fechaLiquidacion`; ordenar por interés ahorrado desc y marcar la **mejor**. Cada resultado incluye `totalPagado` y `descripcion` en español.
- **FR-014**: La **meta por fecha** MUST resolverse por **búsqueda binaria** del abono mensual extra que hace que la proyección liquide `≤ meta`; `requiredMonthlyExtra > 0` cuando la meta es alcanzable con abono.
- **FR-015**: Las estrategias soportadas en v1 MUST ser `abonoMensual(montoBps)`, `cuotaPct(pct)`, `abonoAnual(montoBps, mes)`, `pagoUnico(fecha, montoBps)` y `metaFecha(fecha)`. **`refinanciar` queda fuera de v1** (enum reservado, no implementado).
- **FR-016**: La **UI** MUST proveer: **lista** de préstamos (saldo actual, cuota vigente, % pagado, badge conciliado/calculado, deuda consolidada, FAB "Nuevo préstamo"); **registro/edición** con tramos ("+ Agregar condición"); **detalle** con tabs **Resumen / Plan / Condiciones / Estrategias**; y **meta de fecha** en Estrategias, según los mockups (v1–v5).
- **FR-017**: En la tab **Plan**, la celda **Interés** de cada fila `real=true` MUST ser **editable** (equivale a la columna D del banco); al editar, persistir en `LoanPayment` y **recalcular** el plan. En `calc`, es read-only.
- **FR-018**: El **export a Excel** MUST usar `syncfusion_flutter_xlsio` y producir la tabla del plan con columnas `# / Fecha / Días / Tasa / Interés / Seg+Com / FECI / Capital / TotalPagado / Saldo`.
- **FR-019**: La integración **recurring → `LoanPayment`** MUST permitir ligar una `RecurringRule` a un préstamo y, al confirmarse el período, crear **un** `LoanPayment` (`origen=recurrente`, idempotente por `importHash`/`recurringRuleId`) y avanzar el plan.
- **FR-020**: El **dashboard** MUST incluir el **saldo insoluto** de los préstamos (`activo`) en la **deuda consolidada** y reflejarlo en el patrimonio neto.
- **FR-021**: Nuevas colecciones MUST registrarse en `lib/data/database.dart` (`Isar.open([...])`) y la versión de esquema MUST subir con **migración** en `MigrationRunner` (V2 → V3; ver `data-model.md`).
- **FR-022**: Toda la **UI MUST estar en español** (i18n ARB es/en, sin *hardcode*), respetando `AppColors`/tipografía del tema (`AppColors.dark`: bg `#071C2C`, surface `#0E2A40`, primary `#35C7EE`, mint `#3DDC97`, coral `#FF6B6B`, warn `#F6C453`), y ser **offline** (sin red).
- **FR-023**: **NUNCA** usar `double`/float en cálculos monetarios; **solo `Decimal` y bps** (Art. V). Redondeo half-up a 2 decimales por período (`DecimalUtils.round2`).
- **FR-024**: No se toca el **keystore de firma, CI ni Obtainium**; los datos de deuda quedan protegidos por el PIN/biometría existentes.

### Key Entities

- **`Loan`** (nueva): cabeza del préstamo. Campos en `data-model.md` §2.
- **`ConditionSegment`** (nueva): tramo de condiciones (`loanId` `@Index`).
- **`LoanPayment`** (nueva): pago real (`loanId` `@Index`, `importHash` `@Index`).
- **`Strategy`** (nueva): escenario guardado (`loanId` `@Index`).
- **`AmortRow` / `LoanPlan` / `StrategyComparison`** (derivadas, **no persistidas**): resultado del `loan_calculator` / `strategy_engine`.
- **`RecurringRule`** (existente, **campo aditivo** `int? loanId`): liga una regla recurrente a un préstamo (ver plan §D-integración).

## Datos de verificación (fixture `GG Plan de Pago v2.xlsx`) *(mandatory)*

> **D4 — Fuente de verdad.** El fixture `Key Feature/GG Plan de Pago v2.xlsx` es la **fuente de verdad exacta** de los **26 intereses reales**. Se copió a un temp (existe `~$GG Plan de Pago v2.xlsx` con *lock* de Excel) y se leyó con `openpyxl`. Hallazgos clave:
> - La hoja **`Historial`** contiene la columna **`Interes`** de **24** pagos (los pagos **3..26**), con las **fechas de posteo reales del banco** (2023-03-01 … 2025-01-31). Su columna **`Saldo Capital`** es, en realidad, el **capital** de cada período (`396.06 + 1474.76 + 24.17 + 8.56 = 1903.55`).
> - La hoja **`New Feature`** contiene el modelo completo del operador con los **26 pagos** (filas 15–40, pagos 1..26, fechas 1.º de mes), y reproduce exactamente capital y saldo. Los **pagos 1 y 2** (interés `1.721,14` y `1.581,30`) **no** están en `Historial` (éste arranca en el pago 3) pero sí en `New Feature` y en el prompt validado.
> - **Verificación cruzada programática**: las 24 filas de `Historial` coinciden **exactamente** (interés y capital) con `New Feature` pagos 3..26; `Σ capital(26) = 4.702,21`; `345.150 − 4.702,21 = 340.447,79` ✔.

**Parámetros del préstamo del fixture:** principal `345.150,00`; emisión `2022-11-30`; `diaPago = 1`; base `360`; convención 30/360; modo `real`; `ajusteInicial = 18,95`; FECI `0`; tramo 1 (desde `2022-11-30`): tasa `5,5%`, cuota `1.903,55`, seguro `24,17`, comisión `8,56`; tramo 2 (desde `2023-10-01`): tasa `6,25%`, cuota `2.009,94`, seguro `24,17`, comisión `8,56`.

### Tabla de los 26 intereses reales (fuente: `Historial`/`Interes` para pagos 3–26; `New Feature`/prompt para pagos 1–2)

| # | Fecha (modelo, 1.º de mes) | Fecha banco (`Historial`) | **Interés real** | Capital | Saldo tras pago | Cuota nominal |
|---:|:---|:---|---:|---:|---:|---:|
| 1 | 2023-01-01 | *(no en Historial)* | **1.721,14** | 130,73 | 345.019,27 | 1.903,55 |
| 2 | 2023-02-01 | *(no en Historial)* | **1.581,30** | 289,52 | 344.729,75 | 1.903,55 |
| 3 | 2023-03-01 | 2023-03-01 | **1.474,76** | 396,06 | 344.333,69 | 1.903,55 |
| 4 | 2023-04-01 | 2023-04-01 | **1.630,91** | 239,91 | 344.093,78 | 1.903,55 |
| 5 | 2023-05-01 | 2023-05-01 | **1.577,10** | 293,72 | 343.800,06 | 1.903,55 |
| 6 | 2023-06-01 | 2023-06-01 | **1.628,43** | 242,39 | 343.557,67 | 1.903,55 |
| 7 | 2023-07-01 | 2023-07-01 | **1.610,50** | 260,32 | 343.297,35 | 1.903,55 |
| 8 | 2023-08-01 | 2023-08-01 | **1.847,60** | 23,22 | 343.274,13 | 1.903,55 |
| 9 | 2023-09-01 | 2023-09-01 | **1.847,60** | 23,22 | 343.250,91 | 1.903,55 |
| 10 | 2023-10-01 | 2023-10-02 | **1.847,29** | 129,92 | 343.120,99 | 2.009,94 |
| 11 | 2023-11-01 | 2023-11-01 | **1.787,10** | 190,11 | 342.930,88 | 2.009,94 |
| 12 | 2023-12-01 | 2023-12-01 | **1.786,20** | 191,01 | 342.739,87 | 2.009,94 |
| 13 | 2024-01-01 | 2023-12-29 | **1.904,00** | 73,21 | 342.666,66 | 2.009,94 |
| 14 | 2024-02-01 | 2024-01-30 | **1.784,70** | 192,51 | 342.474,15 | 2.009,94 |
| 15 | 2024-03-01 | 2024-02-29 | **1.724,34** | 252,87 | 342.221,28 | 2.009,94 |
| 16 | 2024-04-01 | 2024-03-27 | **1.841,71** | 135,50 | 342.085,78 | 2.009,94 |
| 17 | 2024-05-01 | 2024-04-30 | **1.781,70** | 195,51 | 341.890,27 | 2.009,94 |
| 18 | 2024-06-01 | 2024-05-30 | **1.840,16** | 137,05 | 341.753,22 | 2.009,94 |
| 19 | 2024-07-01 | 2024-06-28 | **1.779,90** | 197,31 | 341.555,91 | 2.009,94 |
| 20 | 2024-08-01 | 2024-07-27 | **1.838,30** | 138,91 | 341.417,00 | 2.009,94 |
| 21 | 2024-09-01 | 2024-08-30 | **1.896,64** | 80,57 | 341.336,43 | 2.009,94 |
| 22 | 2024-10-01 | 2024-09-27 | **1.718,54** | 258,67 | 341.077,76 | 2.009,94 |
| 23 | 2024-11-01 | 2024-10-30 | **1.835,51** | 141,70 | 340.936,06 | 2.009,94 |
| 24 | 2024-12-01 | 2024-12-01 | **1.834,89** | 142,32 | 340.793,74 | 2.009,94 |
| 25 | 2025-01-01 | 2025-01-02 | **1.834,27** | 142,94 | 340.650,80 | 2.009,94 |
| 26 | 2025-02-01 | 2025-01-31 | **1.774,20** | 203,01 | **340.447,79** | 2.009,94 |

**Totales de control:** `Σ interés real(26) = 45.728,79`; `Σ capital(26) = 4.702,21`; `345.150 − 4.702,21 = 340.447,79`.

### Números esperados (checkpoints obligatorios de la prueba 1)

- Pago 1 → capital **130,73** / saldo **345.019,27**.
- Pago 2 → capital **289,52** / saldo **344.729,75**.
- Pago 3 → capital **396,06** / saldo **344.333,69**.
- Pago 26 → saldo **340.447,79**.
- **Diferencia con el Excel = 0,0000** en capital y saldo (tolerancia ≤ 0,01).

### Pruebas de aceptación (obligatorias en `test/`, ejecutadas por T3)

1. **Modo real cuadra con el banco (fixture):** con los parámetros y los 26 intereses reales anteriores, el `loan_calculator.build(loan, conds, pagos)` en modo `real` MUST reproducir los checkpoints (capital/saldo) con diferencia ≤ 0,01 (objetivo 0,0000). *(Verificado en T1 con simulación `Decimal`: 26/26 filas cuadran a 0,00; saldo final 340.447,79.)*
2. **Modo calc 30/360 (identidad cerrada):** `P=200.000`, tasa `7,5%`, plazo `240`, seg+com `20` ⇒ cuota total `1.631,19`; interés total `≈ 186.684` (con redondeo por período ≈ `186.683,89`); cierra en **240** pagos con saldo `0,00`; capital total `= 200.000,00`; pago 1 = `1.250,00` interés + `361,19` capital + `20,00` cargos.
3. **Guarda de amortización negativa:** `cuota < interés + cargos` ⇒ `negAmort = true`, sin bucle; respeta el tope 1500.
4. **Estrategias:** `+$300/mes` ⇒ `mesesAhorrados > 0` e `interesFuturoAhorrado > 0`; con `metaFecha` ⇒ `requiredMonthlyExtra > 0` y liquidación `≤ meta`.
5. `flutter analyze` sin warnings nuevos; `flutter test` verde; `dart format --set-exit-if-changed` sin diffs.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: La prueba 1 (modo `real`, fixture) cuadra **26/26** pagos con diferencia de capital y saldo `≤ 0,01` (objetivo `0,0000`) y saldo final `340.447,79`.
- **SC-002**: La prueba 2 (modo `calc` 30/360) cierra en **240** pagos con saldo `0,00`, capital total `200.000,00` y cuota total `1.631,19` (tolerancia de interés `≤ 1,00`).
- **SC-003**: **0** uso de `double`/float en cálculo monetario; **100%** de las operaciones con `Decimal`/bps (revisión + grep + tests).
- **SC-004**: La tab **Plan** muestra `TotalPagado` por fila y el KPI Resumen = `Σ filas`; en modo `real` el interés de cada pago es **editable** y recalcula (test de widget).
- **SC-005**: Estrategias: `+$300/mes` produce `mesesAhorrados > 0` e `interesFuturoAhorrado > 0`; `metaFecha` produce `requiredMonthlyExtra > 0` y liquida `≤ meta` (test).
- **SC-006**: Migración Isar registrada (V2→V3); **0** pérdida de datos existentes; arranque idempotente (test).
- **SC-007**: Export `.xlsx` genera el plan con las 10 columnas y montos exactos; recurring→`LoanPayment` es **idempotente** (no duplica); el dashboard muestra la deuda consolidada (tests + verificación manual).
- **SC-008**: `flutter analyze` = 0 warnings nuevos; suite existente (≈415 tests) **verde**; `dart format` sin diffs; sin tocar keystore/CI/Obtainium.

## Assumptions

- Objetivo primario **Android** (APK vía Obtainium); iOS nota secundaria. Sin dependencias nuevas (todo ya está en `pubspec.yaml`: `decimal`, `syncfusion_flutter_xlsio`, `fl_chart`, `isar`, `go_router`, `intl`).
- Moneda USD/PAB **1:1** (sin FX en v1).
- La app es **offline-first**: todo el feature opera sin red.
- El fixture `GG Plan de Pago v2.xlsx` (hoy en `Key Feature/`) es la fuente de verdad de los 26 intereses; la hoja `Historial` y la hoja `New Feature` se usan para validación cruzada.
- Los pagos reales se cargan de forma **manual** en v1 (el **import automático** del estado de cuenta es `013.1`).
- Un `LoanPayment` con `interesRealBps == 0` se interpreta como **"interés desconocido"** (el motor calcula el interés por fórmula en ese período); un interés real de un préstamo no es plausiblemente `0` (ver plan §D-integración; punto de confirmación).

## Out of Scope

Fuera de v1 (se abordará en **`specs/013.1-prestamos-import`** aparte):
- **Import de estado de cuenta** del banco (Excel/CSV) → `LoanPayment` con `importHash` idempotente (la infraestructura `importHash`/`origen=importado` queda **reservada** en el modelo, pero no se implementa el parser).
- **Export a PDF** del plan.
- Estrategia **`refinanciar`** (cambio de tasa/fecha): el enum queda **reservado**, no implementado.
- **Cifrado en reposo** propio del módulo (se apoya en el PIN/biometría existentes).
- Cambios de **keystore de firma, CI, Obtainium o pipeline de release**.

## Clarifications (Decisiones cerradas — encodificadas en ADR-013)

- **D1 — "Total Pagado" (doble definición).** La **columna del Plan** = `interés + FECI + seguro + comisión + capital` **por período** (no acumulado). El **KPI "Total Pagado" del Resumen** = **acumulado Σ filas**. Ambas se documentan explícitamente. *(Nota de borde: en el pago 1 `real` con `ajusteInicial>0`, la fila = `cuota − ajuste`; ver §Preguntas del `plan.md`.)*
- **D2 — `ajusteInicial`.** Se resta **solo en el primer pago REAL** si `> 0`; en modo `calc` **no** aplica (0).
- **D3 — `saldoInicial` vs `principal`.** En `calc` se arranca de `saldoInicialBps` (si está) o `principalBps`; `principal` es **informativo**. En `real` el saldo se ancla en los **pagos reales**.
- **D4 — Fixture.** `GG Plan de Pago v2.xlsx` (`Historial`/`Interes` para pagos 3–26; `New Feature`/prompt para pagos 1–2) = fuente de verdad exacta de los **26 intereses**; la prueba 1 cuadra al centavo (`≤ 0,01`, objetivo `0,0000`).
- **D5 — `real` sin `LoanPayment`.** Se **proyecta** con `calc` desde el último pago real (filas `real=false`); **no** se bloquea.

Sin `[NEEDS CLARIFICATION]` abiertas. Los dos puntos que requieren **confirmación del operador** (no bloquean T2/T3; documentados en `plan.md` §9) son: (a) si el **KPI Total Pagado** debe **incluir** el `ajusteInicial` una vez; (b) la **semántica de `interesRealBps == 0`** como "desconocido" para la integración recurrente.
