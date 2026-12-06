# Plan técnico — Préstamos (plan de amortización, conciliación con banco y estrategias)

**Feature**: `013-prestamos` (feature greenfield, P1 — toca **dinero**, requiere aprobación humana)
**Spec fuente**: `specs/013-prestamos/spec.md`
**Data model**: `specs/013-prestamos/data-model.md`
**ADR**: `specs/013-prestamos/adr/ADR-013-prestamos-real-vs-calc.md`
**Fecha**: 2026-12-05 · **Rama de trabajo**: `main` (esta tarea **no** crea branch; solo artefactos en `specs/013-prestamos/`)
**Estado**: Draft de diseño (no implementado)

> Documento de **qué y cómo** construir. **No** contiene código de producción ni toca `lib/`. La
> implementación se ejecuta en **T2** (siguiente del pipeline) con **TDD** (Art. III). **Toca dinero**: toda
> la aritmética es `Decimal` + `int` bps (Art. V); **nunca** `double`/float. **No** toca keystore/CI/Obtainium.

---

## 1. Objetivo

Registrar préstamos y generar su **plan de amortización** con desglose **interés vs. capital al centavo**,
condiciones por **tramo**, y **estrategias** para liquidar antes. Dos modos de motor: **`real`** (usa el
interés real del banco por pago y cuadra al centavo) y **`calc`** (calcula el interés por fórmula 30/360 o
días reales). UI completa (lista, registro/edición, detalle Resumen/Plan/Condiciones/Estrategias), export
Excel, integración con recurrentes y dashboard de deuda consolidada. Alcance y out-of-scope se heredan de
`spec.md`.

---

## 2. Hallazgos de inspección (estado actual del código)

`graphify` **no está disponible** en el entorno (`command -v graphify` → *not found*; se menciona en
`AGENTS.md` como fuente de verdad deseada, igual que se documentó en `specs/011/plan.md` y `specs/012/plan.md`).
El análisis de impacto se hizo por **inspección directa** de `lib/`, `test/`, `pubspec.yaml` y los mockups
(lectura + búsqueda + `grep`). Hallazgos verificables (HEAD `main`):

| # | Archivo | Hallazgo relevante (verificado) |
|---|---------|----------------------------------|
| 1 | `lib/data/database.dart` | `Isar.open([...])` con 12 esquemas actuales; **aquí** se registran `LoanSchema`, `ConditionSegmentSchema`, `LoanPaymentSchema`, `StrategySchema`. |
| 2 | `lib/data/migrations/migration_runner.dart` | `currentVersion = PinSecurityMigration.targetVersion` (**2**); encadena V0→V1→V2. Se añade el bloque **V2→V3** (`LoansMigration`). |
| 3 | `lib/data/migrations/pin_security_migration.dart:16` | `targetVersion = 2`. Confirma que la versión actual de esquema es **2** → la nueva es **3**. |
| 4 | `lib/data/models/app_settings.dart:77` | `int dbSchemaVersion = 0;` **ya existe** (no requiere campo nuevo; sólo bump a 3). |
| 5 | `lib/data/models/recurring_rule.dart` | Modelo con `@collection`, `@Enumerated`, `@ignore`, `amountBps`. **Se añade** `int? loanId` (aditivo) para recurring→LoanPayment. Requiere `build_runner`. |
| 6 | `lib/data/services/recurring_generator.dart` | `generateDue` crea `Transaction` idempotente por período. **Se extiende**: si `rule.loanId != null`, además crea un `LoanPayment` (idempotente por `recurringRuleId`+período). |
| 7 | `lib/data/services/excel_exporter.dart` | Patrón `syncfusion_flutter_xlsio` (`Workbook`, `worksheets.addWithName`, `getRangeByIndex`, `saveAsStream`, `dispose`). **Se reutiliza** para el export del plan. |
| 8 | `lib/core/utils/decimal_utils.dart` | Helpers `Decimal` existentes: `round2`, `round4`, `sum`, `fromBps`/`toBps`, `equalsRounded`, `fromDouble`. **Se reutilizan** en el motor. |
| 9 | `lib/data/providers.dart` | Patrón `FutureProvider`/`Provider` con `isarProvider`. **Se añaden** repos/servicios de préstamos y `loansDebtProvider`. |
| 10 | `lib/core/router.dart` | `GoRouter` con `routes: [...]` y `redirect` (lock/onboarding/investments). **Se añaden** rutas `/loans`, `/loans/new`, `/loans/:id`, `/loans/:id/edit`. |
| 11 | `lib/theme/app_colors.dart` | Paleta navy (`AppColors.dark`: bg `#071C2C`, surface `#0E2A40`, primary `#35C7EE`, mint `#3DDC97`, coral `#FF6B6B`, warn `#F6C453`). **Se usa** `AppColors`/`context.app`. |
| 12 | `lib/features/dashboard/dashboard_screen.dart:480-555` | `_InvestmentsCards` calcula `net = cash + invValue` y muestra `dashNetWorth` ("Patrimonio neto"). **Se integra** la deuda de préstamos (`net = cash + invValue − debt`) y una tarjeta "Deuda". |
| 13 | `pubspec.yaml` | Ya incluye `decimal ^3.0.2`, `syncfusion_flutter_xlsio ^27.2.5`, `fl_chart ^0.69.2`, `go_router ^14.6.2`, `intl ^0.19.0`, `isar`, `build_runner`/`isar_generator`. **Sin dependencias nuevas.** |
| 14 | `lib/data/models/investment_lot.dart` | Patrón de modelo con `@Index(composite: [...])` y dinero en bps. Referencia para `ConditionSegment`/`LoanPayment`. |
| 15 | `Key Feature/PROMPT-implementar-prestamos.md` | Spec funcional completa (modelos, motor, estrategias, UI, tests). Fuente de requisitos. |
| 16 | `Key Feature/GG Plan de Pago v2.xlsx` | Fixture. `Historial`/`Interes` (24 pagos con fechas del banco) + `New Feature` (26 pagos, modelo). Extraído y verificado (ver §2.1). |
| 17 | `Key Feature/Noova-Prestamo-*.html` (v1–v7) | Mockups UX: análisis, estrategias, conciliación, por-cuota, condiciones. Referencia de estructura de UI (tabs, cards, tabla del plan). |
| 18 | `test/` | Árbol por feature (`test/data/services`, `test/features/*`, `test/l10n`). Los tests nuevos siguen esa estructura. |

### 2.1 Verificación del fixture (hecho en T1)

Se copió `GG Plan de Pago v2.xlsx` a un temp (evita el *lock* `~$…`) y se leyó con `openpyxl`:

- La hoja **`Historial`** tiene **24** filas (pagos **3..26**) con fechas de posteo del banco y la columna
  `Interes`; su columna `Saldo Capital` es el **capital** del período (`396.06+1474.76+24.17+8.56=1903.55`).
- La hoja **`New Feature`** tiene el modelo completo de **26 pagos** (filas 15–40). Los pagos 1–2
  (`1721.14`, `1581.30`) están ahí pero **no** en `Historial`.
- **Cruce programático**: las 24 filas de `Historial` coinciden exactamente (interés y capital) con
  `New Feature` pagos 3..26; `Σcapital(26)=4702.21`; `345150−4702.21=340447.79` ✔.
- **Simulación del algoritmo** (real, `Decimal`, redondeo a 2 por período): 26/26 filas cuadran a **0.00**;
  checkpoints p1 `130.73/345019.27`, p2 `289.52/344729.75`, p3 `396.06/344333.69`, final `340447.79`. ✔
- **Simulación calc 30/360** (prueba 2): PMT=1611.19, cuota total 1631.19, cierra 240 pagos saldo 0.00,
  capital total 200000.00, interés total ≈186683.89. ✔

La tabla completa de los 26 intereses está en `spec.md` §Datos de verificación.

### 2.2 Consecuencia de impacto (resumen)

- **Greenfield acotado**: 4 colecciones nuevas + `loan_calculator` + `strategy_engine` + feature folder
  `lib/features/loans` + repos/providers + routing + export + integración recurring/dashboard + migración.
- **Aditivo**: colecciones nuevas (Isar auto-migra) + 1 campo opcional en `RecurringRule`. **No** destructivo.
- **Alto riesgo en exactitud** (toca dinero): validado por el fixture al centavo; el motor es el núcleo crítico.
- **Sin cambios** en seguridad (PIN/biometría), keystore, CI.

---

## 3. Enfoque técnico (decisiones de diseño)

### D1 — Modelos Isar + registro + migración (ver `data-model.md`)
4 colecciones (`Loan`, `ConditionSegment`, `LoanPayment`, `Strategy`) con `@collection`, enums
`@Enumerated(EnumType.name)`, `@Index` en `loanId`/`importHash`; dinero/tasas en `int` bps. Registro en
`database.dart`. **Migración V2→V3** (`LoansMigration`, cortafuegos de versión idempotente, sin backfill
porque el esquema es aditivo). `RecurringRule` recibe `int? loanId` (aditivo, requiere `build_runner`).

### D2 — Motor `loan_calculator` (núcleo; `Decimal`, redondeo a 2 por período)
`lib/data/services/loan_calculator.dart`, servicio **estático/puro**. Firmas:

```dart
class AmortRow { DateTime fecha; int dias; Decimal tasa, interes, feci, seguro, comision, capital, totalPagado, saldo; bool real; }
class LoanPlan { List<AmortRow> rows; Decimal interesTotal, capitalTotal, feciTotal, seguroTotal, comisionTotal, totalPagadoAcum, saldoActual, cuotaVigente; DateTime? fechaLiquidacion; bool negAmort, alcanzadoLimite1500, liquidado; }

LoanPlan build(Loan loan, List<ConditionSegment> conds, {List<LoanPayment> pagos = const [], Strategy? strategy, Decimal extraMensual = Decimal.zero, ({DateTime fecha, Decimal monto})? pagoUnico});
StrategyComparison compareStrategies(Loan loan, List<ConditionSegment> conds, {List<LoanPayment> pagos = const []});
Decimal requiredMonthlyExtra(Loan loan, List<ConditionSegment> conds, DateTime meta, {List<LoanPayment> pagos = const []});
```

**Conversión de unidades:** `money(bps) = Decimal.fromInt(bps) / 10000` (o `DecimalUtils.fromBps`);
`tasa(bps) = Decimal.fromInt(bps) / 10000`. Toda operación con `Decimal`; `round2` = `DecimalUtils.round2`
(half-up, escala 2).

**Resolutor de tramo por fecha** (`_segmentAt(conds, d)`): devuelve el `ConditionSegment` con
**mayor `fechaInicio ≤ d`** (si hay empate, el de `fechaInicio` más reciente). `fechaFin` **no** interviene
en el cálculo. Si `d < min(fechaInicio)`, usar el primer tramo (robustez).

**Fechas de pago** (`_nextDate`): mensuales con `diaPago` (clamp al último día del mes):
`DateTime(y, m+1, min(diaPago, lastDayOfMonth))`. `dias = fecha.subtract(prev).inDays` (para actual360/365);
en `conv30360`, `dias = 30` para el cálculo.

**Cálculo por período** (pseudocódigo, todo `Decimal`):

```
saldo := arranque(loan)               // ver D3 abajo
prev  := null
for i in 1..1500:
    fecha := resolver fecha del período i (real: pagos[i].fecha; proyección: _nextDate(prev, diaPago))
    dias  := (conv==conv30360) ? 30 : fecha.diff(prev).inDays
    seg   := _segmentAt(conds, fecha)
    tasa  := Decimal(seg.tasaBps)/1e4
    cuota := Decimal(seg.cuotaBps)/1e4        // en real, cuota = pagos[i].cuotaBps (monto del banco)
    // --- interés ---
    if (pago real con interés conocido: pagos[i].interesRealBps > 0)
        interes := Decimal(pagos[i].interesRealBps)/1e4
    else if (conv==conv30360)
        interes := round2(saldo * tasa / 12)
    else
        interes := round2(saldo * tasa * dias / base)     // base = 360 o 365
    // --- FECI ---
    feci := round2(saldo * Decimal(loan.feciBps)/1e4 * ((conv==conv30360)?30:dias) / base)
    // --- cargos (reales usan los del banco; proyección usa el tramo) ---
    seguro  := real ? pagos[i].seguro  : seg.seguro
    comision:= real ? pagos[i].comision: seg.comision
    // --- capital ---
    ajuste := (i==1 && real && loan.ajusteInicialBps>0) ? Decimal(loan.ajusteInicialBps)/1e4 : 0
    capital := round2(cuota - interes - feci - seguro - comision - ajuste)
    if (strategy aplica este período) capital += extra del período   // abono mensual/anual/pago único
    // --- guarda negAmort ---
    if (capital <= 0 && saldo > 0) { marcar negAmort; emitir fila; BREAK }
    // --- cierre exacto ---
    if (saldo - capital < 0.005) { capital := saldo; saldo := 0; }
    else saldo := round2(saldo - capital)
    totalPagado := round2(interes + feci + seguro + comision + capital)   // D1 fila
    emitir AmortRow(fecha,dias,tasa,interes,feci,seguro,comision,capital,totalPagado,saldo, real)
    prev := fecha
    if (saldo == 0) { liquidado := true; fechaLiquidacion := fecha; BREAK }
```

**Redondeo:** cada componente (interés, feci, capital) y el saldo se redondean a **2 decimales por período**
(`DecimalUtils.round2`). Esto es lo que garantiza "cuadra al centavo" (verificado en §2.1). El **último**
capital se fuerza al saldo remanente para cerrar en `0.00`.

### D3 — Arranque (`saldoInicial` vs `principal`) y modo `real` vs `calc`
- **`calc`**: `saldo := Decimal(loan.saldoInicialBps ?? loan.principalBps)/1e4`; `prev := loan.fechaEmision`;
  todas las filas son `real=false`; recorre con fórmula hasta cerrar.
- **`real`**: `saldo := Decimal(loan.saldoInicialBps ?? loan.principalBps)/1e4`. Se procesan **primero los
  pagos reales** (`pagos` ordenados por fecha): por cada `LoanPayment`, `fecha = pago.fecha`, `cuota = pago.cuotaBps`,
  interés = `pago.interesRealBps` (si `> 0`, real; si `== 0`, ver D-integración), cargos del pago; fila `real=true`.
  `capital` neto del ajuste en el **primer** pago real (D2). Tras el último pago real, si `saldo > 0` se
  **proyecta** con la fórmula `calc` desde `saldo`/`fecha` del último pago real (filas `real=false`, D5).
  Si **no** hay pagos reales, se proyecta desde `saldoInicial ?? principal` en `fechaEmision`.
- **`principal` es informativo** en `real`; el saldo se ancla en los pagos reales (D3).

### D4 — FECI, capital, saldo, TotalPagado (D1)
- **FECI** = `round2(saldo × feciRate × (30|días) / base)`; `0` si `feciBps = 0`.
- **Capital** = `cuota − interés − FECI − seguro − comisión` (− `ajusteInicial` en pago 1 real); + abono extra
  de estrategia en proyección.
- **Saldo** = `saldo − capital`, cerrado a `0.00` en el último período.
- **TotalPagado (fila)** = `interés + FECI + seguro + comisión + capital` (**por período**, no acumulado).
- **KPI "Total Pagado" (Resumen)** = `Σ rows.totalPagado` (**acumulado**). **D1 doble definición.**
  - *Borde (pago 1 real con `ajusteInicial>0`):* la fila = `cuota − ajuste`; ver §9 (confirmación sobre si el
    KPI debe sumar el `ajusteInicial` una vez para igualar `Σ cuotas`).

### D5 — Guardas: negAmort y tope 1500 (D-guardas)
- Si `capital ≤ 0` con `saldo > 0` ⇒ `negAmort = true`; se **emite** la fila del período (para que el usuario
  vea el descuadre) y se **detiene** (sin bucle infinito).
- Tope de seguridad **1500** períodos: si no cierra, `alcanzadoLimite1500 = true` y se detiene.
- Estas guardas son **deterministas y testeables** (prueba 3).

### D6 — Estrategias (`strategy_engine.dart`) sobre la porción PROYECTADA
`lib/data/services/strategy_engine.dart`. Tipos y su efecto sobre la proyección (los **pagos reales quedan fijos**):

| Tipo | Parámetros (`paramsJson`) | Efecto en la proyección |
|------|---------------------------|--------------------------|
| `abonoMensual` | `{montoBps}` | Suma `monto` al **capital** de cada período proyectado. |
| `cuotaPct` | `{pct}` | Suma `pct%` de la cuota vigente al capital de cada período proyectado. |
| `abonoAnual` | `{montoBps, mes}` | Suma `monto` al capital del período cuyo mes == `mes` (cada año). |
| `pagoUnico` | `{fecha, montoBps}` | En el período con `fecha` más cercana, suma `monto` al capital (una vez). |
| `metaFecha` | `{fecha}` | Resuelve (D7) el `extraMensual` mínimo que liquida `≤ fecha` y lo aplica. |
| `refinanciar` | `{nuevaTasaBps, fecha}` | **Fuera de v1** (no implementado; oculto en UI). |

**Comparación** (`compareStrategies`): construir el plan **base** de la porción proyectada y un plan **con
estrategia**; por cada estrategia:
`interesFuturoAhorrado = Σinterés(proy base) − Σinterés(proy estrategia)`;
`mesesAhorrados = nFilasProy(base) − nFilasProy(estrategia)`;
`fechaLiquidacion`, `totalPagado`; `descripcion` en español (plantilla abajo). Ordenar por
`interesFuturoAhorrado` desc; marcar `esMejor` la primera con ahorro `> 0`.

Plantilla de descripción (es): `"Abonar {monto}/mes adelanta la liquidación {a} años {m} meses ({mes/año}) y ahorra {ahorro} de intereses futuros."` (singular/plural y formato de moneda con `MoneyFormat`).

### D7 — Meta por fecha (búsqueda binaria)
`requiredMonthlyExtra(loan, conds, meta)`: búsqueda **binaria** sobre el abono mensual extra `x ∈ [0, cuota]·N`
(hasta un techo razonable, p. ej. `saldo`) que hace que `build(...).fechaLiquidacion ≤ meta`.
- Cotas: `lo = 0` (base). Si `base.fechaLiquidacion ≤ meta` ⇒ `x = 0` (no hace falta abonar). `hi` = un valor
  que garantice liquidar antes de `meta` (p. ej. el saldo completo). Si ni con `hi` se alcanza ⇒ devolver
  `Decimal.zero`/señal de no alcanzable (la UI informa "meta no alcanzable").
- Precisión: iterar ~40 pasos (o hasta `hi − lo < 0.01`) y devolver `lo` (o `round2`). Determinista y testeable
  (prueba 4).

### D8 — Integración `recurring → LoanPayment`
- **Modelo**: `RecurringRule.loanId` (int?, aditivo). En la UI del préstamo, "Programar cuota recurrente" crea
  (o liga) una `RecurringRule` mensual con `amountBps = cuota vigente`, `activationDay = diaPago`, `loanId = loan.id`.
- **Generación**: `RecurringGenerator.generateDue` se **extiende**: cuando `rule.loanId != null`, además de (o en
  lugar de) la `Transaction`, crea **un** `LoanPayment` (`origen=recurrente`, `recurringRuleId=rule.id`,
  `fecha = occurrence`, `cuotaBps = rule.amountBps`, `interesRealBps = 0` por defecto = **desconocido**,
  cargos del tramo). **Idempotencia**: no crear si ya existe un `LoanPayment` con ese `recurringRuleId` y misma
  fecha/período (mismo patrón que las transacciones recurrentes).
- **Interés desconocido**: `interesRealBps == 0` ⇒ el motor calcula el interés de ese período con `calc` (D2/D-integración
  de `data-model.md` §8). Al editar el interés en la tab Plan, se vuelve real.
- **Decisión de producto a confirmar** (§9): ¿la cuota recurrente genera **solo** `LoanPayment`, o **además** una
  `Transaction` de gasto (doble registro)? v1 propuesto: **solo** `LoanPayment` para no duplicar el gasto en
  transacciones; se documenta y se confirma con el operador.

### D9 — Dashboard: deuda consolidada
- Nuevo `loansDebtProvider` (FutureProvider) que suma `saldoActual` de los `Loan` con `estado == activo`
  (reutiliza `loan_calculator.build` sobre cada préstamo).
- En `_InvestmentsCards`/dashboard: `net = cash + invValue − debt`; agregar una **tarjeta "Deuda"** con
  `Σ saldo insoluto` (mismo patrón visual que `dashNetWorth`). Nueva clave i18n `dashDebt`.
- **Decisión**: restar la deuda del patrimonio neto **cambia la semántica** actual (`net = cash + inv`). Se
  implementa como mejora explícita y se **documenta** (riesgo §8 / confirmar §9). Si el operador prefiere,
  la tarjeta de deuda puede mostrarse **sin** alterar `net` (sólo informativa).

### D10 — Export Excel del plan (syncfusion)
`lib/data/services/loan_excel_exporter.dart` (o método en `ExcelExporter`). Genera un `Workbook` con una hoja
por préstamo; encabezado con metadatos (nombre, banco, principal, tasa vigente) y la tabla del plan:
`# | Fecha | Días | Tasa | Interés | Seg+Com | FECI | Capital | TotalPagado | Saldo`. Montos con
`setNumber` desde `Decimal` (nunca float más allá de la representación de celda; el valor exacto se calcula en
`Decimal` y sólo se serializa a `double` para la celda de Excel, como ya hace `excel_exporter.dart`). Fila de
totales. `saveAsStream()` → `share_plus`/`file_picker` (patrón de export existente).

### D11 — UI por los mockups (`lib/features/loans/`)
Estructura (referencia: mockups v1–v5; tokens `AppColors`/`app.spacing`):

```
lib/features/loans/
  loans_screen.dart            // LISTA: cards con saldo actual, cuota vigente, % pagado, badge modo, total deuda; FAB "Nuevo préstamo"
  loan_edit_screen.dart        // REGISTRO/EDICIÓN: form (monto, banco, emisión, díaPago, base, convención, modo, saldoInicial, ajuste, FECI) + tramos ("+ Agregar condición")
  loan_detail_screen.dart      // DETALLE (DefaultTabController): tabs Resumen | Plan | Condiciones | Estrategias
  widgets/
    loan_resumen_tab.dart      // KPIs (cuota, saldo actual, interés total, total pagado), split interés/capital (barra), gráfico saldo (fl_chart), próximo pago, fecha de liquidación
    loan_plan_tab.dart         // tabla período a período (10 columnas) + Interés EDITABLE en modo real + botón "Exportar"
    loan_condiciones_tab.dart  // edición de tramos (fechaInicio/fin auto-recalculado)
    loan_estrategias_tab.dart  // comparador (liquida, tiempo ganado, interés futuro ahorrado, descripción) + campo meta de fecha + "Aplicar estrategia"
    loan_widgets.dart          // cards/labels compartidos
  loans_providers.dart         // providers específicos del feature (si conviene aislarlos)
```

- **Lista**: `ListView` de `Card` con `saldo actual`, `cuota vigente`, `% pagado` (`capitalPagado/principal`),
  badge `conciliado`(real)/`calculado`(calc), y una **cabeza** con la deuda consolidada; FAB → `/loans/new`.
- **Registro/edición**: `Form` + validadores (`DecimalUtils.tryParse`); editor de tramos con
  `ReorderableList`/`Column` y "+ Agregar condición"; `fechaFin` del tramo previo se recalcula.
- **Detalle tabs** (exactamente 4): Resumen, Plan, Condiciones, Estrategias (según mockups v1–v5).
  - **Plan**: `DataTable`/`ListView.separated` con las 10 columnas; celda **Interés** editable sólo si
    `row.real` y `modo==real` (→ actualiza `LoanPayment` + recalcula); encabezado sticky; "Exportar".
  - **Estrategias**: `compareStrategies` + campo meta (date picker) → `requiredMonthlyExtra`; "Aplicar" guarda `Strategy`.
- **Tema**: navy Noova (`AppColors.dark`); mint/coral para positivos/negativos; `fl_chart` para el saldo.
- **i18n**: todas las cadenas al ARB es/en (D12).

### D12 — Routing y i18n
- `router.dart`: añadir `GoRoute('/loans')`, `'/loans/new'`, `'/loans/:id'`, `'/loans/:id/edit'`. (Opcional:
  guardia `AppFlags.loansEnabled` análoga a `investmentsEnabled`; v1 puede quedar siempre visible.)
- i18n (ARB es/en, sin hardcode; paridad de claves), lista no exhaustiva:
  `loansTitle`, `loansNew`, `loansDebt`, `loansBadgeReal`, `loansBadgeCalc`, `loansTabResumen`,
  `loansTabPlan`, `loansTabCondiciones`, `loansTabEstrategias`, `loansKpiCuota`, `loansKpiSaldoActual`,
  `loansKpiInteresTotal`, `loansKpiTotalPagado`, `loansColFecha/Dias/Tasa/Interes/SegCom/Feci/Capital/TotalPagado/Saldo`,
  `loansExport`, `loansAddCondition`, `loansMetaFecha`, `loansApplyStrategy`, `loansNegAmortWarning`, etc.

---

## 4. Flujos

**A) Build del plan (modo real con proyección):**
```mermaid
flowchart TD
  S[saldo := saldoInicial ?? principal] --> R{¿hay LoanPayment?}
  R -- sí --> P[por pago real ordenado: interes=pago.interesRealBps>0?real:calc; capital=cuota-int-feci-seg-com-ajuste(1º); saldo-=capital]
  P --> R2{¿saldo>0?}
  R2 -- sí --> PROY[proyectar con calc desde último pago real (real=false)]
  R2 -- no --> DONE[liquidado]
  R -- no --> PROY2[proyectar con calc desde emisión]
  PROY --> DONE
  PROY2 --> DONE
```

**B) Guardas y cierre:**
```mermaid
flowchart TD
  L[loop período] --> C{capital <= 0?}
  C -- sí --> NEG[negAmort=true; emitir fila; STOP]
  C -- no --> Z{saldo - capital < 0.005?}
  Z -- sí --> CLOSE[capital:=saldo; saldo:=0; liquidado]
  Z -- no --> NEXT[saldo:=round2(saldo-capital); continuar]
  NEXT --> T{¿i==1500?}
  T -- sí --> LIM[alcanzadoLimite1500=true; STOP]
```

**C) Estrategia + meta:**
```mermaid
flowchart TD
  BASE[plan base porción proyectada] --> CMP[por estrategia: aplicar extra a capital proyectado; recomputar]
  CMP --> RES[interesFuturoAhorrado, mesesAhorrados, fechaLiquidacion, descripcion]
  RES --> SORT[ordenar desc; marcar mejor]
  META[metaFecha] --> BIN[búsqueda binaria requiredMonthlyExtra] --> APPLY[aplicar extra mensual]
```

---

## 5. Archivos a crear / modificar

> **Esta tarea (PR-T1) NO toca código.** Tabla para la implementación (T2).

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Nuevo** | `lib/data/models/loan.dart` | `@collection Loan` + enums `Convencion`/`ModoPrestamo`/`EstadoPrestamo`. |
| **Nuevo** | `lib/data/models/condition_segment.dart` | `@collection ConditionSegment` (`loanId @Index`). |
| **Nuevo** | `lib/data/models/loan_payment.dart` | `@collection LoanPayment` (`loanId @Index`, `importHash @Index`) + enum `OrigenPago`. |
| **Nuevo** | `lib/data/models/strategy.dart` | `@collection Strategy` + enum `TipoEstrategia`. |
| **Modificar** | `lib/data/models/recurring_rule.dart` | Añadir `int? loanId` (aditivo). `build_runner` → `recurring_rule.g.dart`. |
| **Nuevo** | `lib/data/repositories/loan_repo.dart` | CRUD `Loan` (`_isar.writeTxn`), `getActivos()`. |
| **Nuevo** | `lib/data/repositories/condition_segment_repo.dart` | CRUD por `loanId`, orden por `fechaInicio`. |
| **Nuevo** | `lib/data/repositories/loan_payment_repo.dart` | CRUD por `loanId`, `getByImportHash`, `getByRecurring`, upsert. |
| **Nuevo** | `lib/data/repositories/strategy_repo.dart` | CRUD por `loanId`. |
| **Nuevo** | `lib/data/services/loan_calculator.dart` | `AmortRow`/`LoanPlan`/`build` (real+calc, 30/360/actual), `Decimal`, redondeo 2/período, guardas. |
| **Nuevo** | `lib/data/services/strategy_engine.dart` | `StrategyComparison`, `compareStrategies`, `requiredMonthlyExtra` (binaria), descripciones es. |
| **Nuevo** | `lib/data/services/loan_excel_exporter.dart` | Export `.xlsx` del plan con `syncfusion_flutter_xlsio`. |
| **Nuevo** | `lib/data/migrations/loans_migration.dart` | `targetVersion=3`, `upgrade` idempotente (bump de versión; sin backfill). |
| **Modificar** | `lib/data/database.dart` | Registrar `LoanSchema`, `ConditionSegmentSchema`, `LoanPaymentSchema`, `StrategySchema`. |
| **Modificar** | `lib/data/migrations/migration_runner.dart` | `currentVersion = 3`; bloque `if (version < 3) { LoansMigration.upgrade; version=3; }`. |
| **Modificar** | `lib/data/services/recurring_generator.dart` | Si `rule.loanId != null`, crear `LoanPayment` idempotente (`origen=recurrente`). |
| **Modificar** | `lib/data/providers.dart` | `loanRepoProvider`, `conditionSegmentRepoProvider`, `loanPaymentRepoProvider`, `strategyRepoProvider`, `loansProvider`, `loanPlanProvider(family)`, `loansDebtProvider`. |
| **Nuevo** | `lib/features/loans/loans_screen.dart` | Lista + FAB (D11). |
| **Nuevo** | `lib/features/loans/loan_edit_screen.dart` | Registro/edición + tramos. |
| **Nuevo** | `lib/features/loans/loan_detail_screen.dart` | Detalle con 4 tabs. |
| **Nuevo** | `lib/features/loans/widgets/loan_resumen_tab.dart` | KPIs + split + `fl_chart`. |
| **Nuevo** | `lib/features/loans/widgets/loan_plan_tab.dart` | Tabla del plan + interés editable + export. |
| **Nuevo** | `lib/features/loans/widgets/loan_condiciones_tab.dart` | Edición de tramos. |
| **Nuevo** | `lib/features/loans/widgets/loan_estrategias_tab.dart` | Comparador + meta fecha. |
| **Modificar** | `lib/core/router.dart` | Rutas `/loans`, `/loans/new`, `/loans/:id`, `/loans/:id/edit`. |
| **Modificar** | `lib/features/dashboard/dashboard_screen.dart` | Tarjeta "Deuda" + `net = cash + inv − debt` (`loansDebtProvider`). |
| **Modificar** | `lib/l10n/app_es.arb` + `app_en.arb` (+ generados) | Cadenas de préstamos (D12). |
| **Nuevo** | `test/data/services/loan_calculator_test.dart` | Pruebas 1, 2, 3 (fixture real; calc 30/360; negAmort). |
| **Nuevo** | `test/data/services/strategy_engine_test.dart` | Prueba 4 (abono mensual, metaFecha/requiredMonthlyExtra). |
| **Nuevo** | `test/features/loans/loans_flow_test.dart` | Widget: lista→registro→detalle; tab Plan muestra TotalPagado; interés editable recalcula; export. |
| **Ampliar** | `test/data/services/recurring_generator_test.dart` (si existe) | recurring→LoanPayment idempotente. |
| **Nuevo/ampliar** | `test/l10n/*` (paridad ARB) | Claves es/en presentes. |
| Recomendado | `lib/data/services/backup_service.dart` | Incluir las 4 colecciones en backup/restore (o follow-up documentado). |

---

## 6. Plan TDD / pruebas (Red → Green → Refactor)

Art. III exige test que falla primero. Orden:

1. **`loan_calculator_test.dart`**:
   - **Prueba 1 (real, fixture):** Loan+2 tramos+26 `LoanPayment` (interés real de `spec.md`); `build` modo
     real reproduce **26/26** filas (capital/saldo ≤0.01, objetivo 0.00), checkpoints `130.73/345019.27`,
     `289.52/344729.75`, `396.06/344333.69`, final `340447.79`; `Σinterés=45728.79`, `Σcapital=4702.21`.
   - **Prueba 2 (calc 30/360):** `P=200000`, tasa 7.5%, 240, seg+com 20 → cuota `1631.19`; cierra 240 saldo
     `0.00`; capital total `200000.00`; interés total `≈186683.89` (±1); pago1 `1250.00+361.19+20.00`.
   - **Prueba 3 (negAmort):** cuota < interés+cargos → `negAmort=true`, sin bucle; respeta tope 1500.
   - **Pruebas extra:** convención `actual360`/`actual365` (días por fecha); `conv30360` `dias=30`; resolución
     de tramo por fecha (pago 9 vs 10); D5 (real sin pagos → proyección); cierre exacto a 0.
2. **`strategy_engine_test.dart` (prueba 4):** `+$300/mes` → `mesesAhorrados>0`, `interesFuturoAhorrado>0`;
   `metaFecha` → `requiredMonthlyExtra>0` y liquidación `≤ meta`; `compareStrategies` ordena y marca la mejor.
3. **Widget `loans_flow_test.dart`:** navegación lista→registro→detalle; tab **Plan** muestra `TotalPagado`
   por fila; en modo real la celda Interés es editable y recalcula; en calc es read-only; botón Export dispara
   el exporter (mock).
4. **Recurring (`recurring_generator_test.dart`):** una regla con `loanId` genera **un** `LoanPayment`
   idempotente; re-ejecutar no duplica.
5. **i18n:** claves es/en presentes y sin hardcode (`no_hardcoded_strings_test` + paridad ARB).
6. **Migración:** `MigrationRunner` sube a 3; `LoansMigration` idempotente; arranque no pierde datos.
7. **Regresión:** suite existente (≈415) verde; en particular dashboard, investments, recurring.

**Refactor:** aislar el motor en servicio **puro** (sin Isar) para testear al centavo; los repos son delgados;
la UI depende de providers (no de Isar directo).

**Matriz de trazabilidad FR → prueba:**

| FR | Prueba |
|----|--------|
| FR-001..003 (modelos/tramos) | 1 (+ revisión data-model) |
| FR-004..008 (fechas/interés/FECI/capital/saldo/redondeo) | 1, 2 |
| FR-009 (TotalPagado fila + KPI) | 3 (widget) + revisión |
| FR-010 (negAmort/tope) | 1 (prueba 3) |
| FR-011 (D5 real→proyección) | 1 (extra D5) |
| FR-012 (D3 saldoInicial/principal) | 1, 2 |
| FR-013..015 (estrategias) | 2 (`strategy_engine`) |
| FR-016 (UI) | 3 (widget) |
| FR-017 (interés editable) | 3 |
| FR-018 (export) | 3 (mock exporter) |
| FR-019 (recurring→LoanPayment) | 4 |
| FR-020 (dashboard deuda) | 3/regresión dashboard |
| FR-021 (migración) | 6 |
| FR-022 (i18n/tema/offline) | 5 + revisión |
| FR-023 (Decimal, no float) | revisión + grep + tests |
| FR-024 (keystore/CI intactos) | revisión |

Verificación final (harness): `dart format` (solo archivos tocados); `flutter analyze` (0 nuevos);
`flutter test` (verde, sin romper ≈415); `flutter pub get` (no cambia deps).

---

## 7. Constitution Check

| Artículo | Principio | Cómo lo cumple |
|----------|-----------|----------------|
| **I — Offline-First** | Todo sin red | Motor y UI 100% locales (Isar/`Decimal`); export local; sin red. |
| **II — Privacidad** | Datos no salen del dispositivo | Datos de deuda en Isar local; protegidos por PIN/biometría; sin telemetría. |
| **III — Test-First** | Rojo→verde | §6 ordena pruebas (fixture real, calc, guardas, estrategias) antes de UI. |
| **IV — Simplicity/YAGNI** | Mínimo viable | Motor puro + 4 colecciones aditivas; import/PDF/refinanciar fuera de v1. |
| **V — Dinero exacto** | `Decimal`, nunca float | **Núcleo del feature**: `int` bps + `Decimal`; redondeo 2/período; verificado al centavo con el fixture. |
| **VI — UX Consistency** | UX consistente | Tabs/diseño según mockups; `AppColors` navy; i18n es; patrón de lista/detalle del repo. |

**Complexity Tracking:** sin violaciones. La única complejidad no trivial (exactitud al centavo con redondeo
por período + estrategias sobre porción proyectada + meta binaria) es **esencial** al objetivo, no
*future-proofing*. Se documenta como núcleo testeable.

---

## 8. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| Deriva de céntimos por redondeo | No cuadra con el banco | Redondeo a 2 **por período** y capital de cierre forzado a saldo; **verificado 26/26 a 0.00** con el fixture (prueba 1). |
| Ambigüedad del fixture (`Historial` 24 vs `New Feature` 26) | Test mal definido | Documentado (§2.1): pagos 3–26 de `Historial`, pagos 1–2 de `New Feature`/prompt; cruce programático exacto. |
| `TotalPagado` del pago 1 real ≠ cuota (por `ajusteInicial`) | KPI ambiguo | D1 fija doble definición; borde documentado; **confirmar** si el KPI suma el ajuste (§9). |
| `interesRealBps==0` como "desconocido" | Integración recurrente descuadra | Regla explícita (data-model §8); alternativa `interesConocido` documentada; **confirmar** (§9). |
| Restar deuda cambia "Patrimonio neto" | Cambio semántico percibido | Tarjeta Deuda explícita; opción de mostrarla informativa sin alterar `net` (§9). |
| Migración Isar en datos reales del usuario | Pérdida de datos | Cambio **aditivo** (Isar auto-migra); `LoansMigration` idempotente; matriz de compatibilidad (§10.4 data-model); test de arranque. |
| `double` colándose en export (celdas Excel) | Inexactitud | Cálculo en `Decimal`; sólo se serializa a `double` para la celda (igual que `excel_exporter.dart`); tests de valores. |
| `build_runner`/`.g.dart` desactualizado tras `loanId` | No compila / campo no persiste | Pipeline T2: `flutter pub run build_runner build --delete-conflicting-outputs`. |
| Rendimiento del plan (1500 filas en `DataTable`) | Jank en la tab Plan | Render incremental/`ListView.builder`; el plan se calcula en `FutureProvider` (no en build). |
| Regresión en dashboard/recurring existentes | Suite roja | §6: pruebas de no regresión; cambios aditivos y guardados por `loanId != null` / `investmentsEnabled`. |
| `backup_service` no incluye préstamos | Pérdida en backup/restore | Recomendado extender `BackupService` a las 4 colecciones (o follow-up documentado, riesgo asumido). |

---

## 9. Preguntas abiertas / supuestos (requieren confirmación del operador; **no bloquean** T2/T3)

1. **KPI "Total Pagado" y el `ajusteInicial`.** D1 define la fila = `interés+feci+seguro+comisión+capital`.
   En el pago 1 real con `ajusteInicial>0`, la fila = `cuota − ajuste`. ¿El **KPI acumulado** del Resumen debe
   (a) ser **sólo** `Σ filas` (recomendado, coherente con "por período"), o (b) incluir el `ajusteInicial` una
   vez para igualar `Σ cuotas`? **Propuesto: (a).**
2. **`interesRealBps == 0` como "desconocido".** Para la integración recurrente, se propone que `0` signifique
   "desconocido ⇒ calcular por fórmula". Alternativa: añadir flag `interesConocido` (aditivo). **Propuesto:
   `0` = desconocido** (más simple, sin campo nuevo). Confirmar.
3. **Recurring: `LoanPayment` solo vs también `Transaction`.** v1 propuesto: la cuota ligada al préstamo genera
   **sólo** `LoanPayment` (evita doble conteo del gasto). ¿El operador quiere además una `Transaction` de gasto?
   **Propuesto: solo `LoanPayment`.**
4. **Dashboard: restar deuda del patrimonio neto.** v1 propuesto: `net = cash + inv − debt` + tarjeta "Deuda".
   ¿O la tarjeta de deuda debe ser **informativa** sin alterar `net`? **Propuesto: restar** (con tarjeta visible).
5. **`diaPago` vs fechas reales del banco.** En modo real los `LoanPayment` traen su propia `fecha` (posteo del
   banco, que varía); las proyecciones siguientes usan `diaPago`. No hay conflicto para el cuadre (el interés
   real manda), pero conviene confirmar que la UI muestre la **fecha del banco** en filas reales y `diaPago` en
   proyectadas. **Propuesto: sí.**
6. **Moneda**: USD/PAB 1:1 asumido (sin FX). Confirmar que no se requiere multi-moneda en v1.

Supuestos: `graphify` no disponible (inspección directa, igual que specs 011/012); sin dependencias nuevas;
datos de deuda protegidos por PIN/biometría existentes.

---

## 10. Definition of Done (para T2/T3)

- [ ] 4 colecciones Isar + `RecurringRule.loanId` (aditivo) + `.g.dart` regenerados (`build_runner`).
- [ ] `loan_calculator` (real + calc 30/360/actual360/365, `Decimal`, redondeo 2/período, guardas) — **prueba 1,2,3 verdes**.
- [ ] `strategy_engine` (abonoMensual/cuotaPct/abonoAnual/pagoUnico/metaFecha + binaria) — **prueba 4 verde**.
- [ ] UI: lista, registro/edición (tramos), detalle con **4 tabs** (Resumen/Plan/Condiciones/Estrategias);
      tab Plan con `TotalPagado` por fila e **interés editable** en modo real; **export** `.xlsx`.
- [ ] Integración recurring→`LoanPayment` idempotente; dashboard **deuda consolidada**.
- [ ] Migración registrada **V2→V3** (`LoansMigration`), arranque idempotente sin pérdida de datos.
- [ ] i18n es/en completo; `no_hardcoded_strings_test` verde; tema Noova respetado.
- [ ] **Sin `double`** en dinero (revisión + grep); `flutter analyze` 0 nuevos; `flutter test` verde (≈415 intactos);
      `dart format` sin diffs.
- [ ] Sin tocar keystore/CI/Obtainium. Backups: colecciones incluidas (o follow-up documentado).
- [ ] Rutas `/loans*` añadidas al router; sin regresión de navegación/seguridad.
