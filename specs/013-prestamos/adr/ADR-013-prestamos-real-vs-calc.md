# ADR-013 — Préstamos: motor de doble modo (real vs calc), redondeo exacto a 2 decimales por período, tramos por fecha y estrategias sobre la porción proyectada

- **Estado**: Aceptado
- **Fecha**: 2026-12-05
- **Feature**: `013-prestamos` (greenfield; P1 — toca **dinero**)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI) y aprobación humana (P1)
- **Relacionados**: `specs/013-prestamos/spec.md`, `specs/013-prestamos/plan.md`, `specs/013-prestamos/data-model.md`, `specs/007-lotes-inversiones/data-model.md` (patrón Isar aditivo + migración), `specs/010-i18n-fase-b/adr/ADR-010-formato-por-locale-y-frontera-i18n.md`, `specs/011-pin-security-harden/adr/ADR-011-endurecer-pin-y-screenshots.md` (datos sensibles protegidos), Constitución (`Art. I, II, III, IV, V, VI`)

---

## 1. Contexto

Noova Finance (Flutter offline-first, Isar, Riverpod, `Decimal`) no tiene módulo de **Préstamos**
(`lib/features/loans` no existe). El operador validó un **prompt funcional completo** y **mockups UX**
(v1–v7) para un módulo que registre préstamos y genere un **plan de amortización** al centavo, con
condiciones por tramo y estrategias para liquidar antes. El activo crítico es un **fixture real**
(`GG Plan de Pago v2.xlsx`) que fija la verdad de los **26 intereses reales** de un préstamo de `$345.150`
con dos tramos de tasa (5,5% y 6,25%).

Hay que cerrar decisiones que, mal tomadas, rompen el "cuadra al centavo" o la reversibilidad del esquema:

1. **Dos modos** conviven: `real` (interés del banco por pago) y `calc` (fórmula). ¿Cómo se integra el real
   con la proyección cuando faltan pagos?
2. **Convención de conteo de días**: 30/360 vs días reales (actual360/actual365). ¿Cómo se elige y aplica?
3. **Redondeo**: ¿dónde y con qué escala para cuadrar con el banco?
4. **Tramos por fecha**: un préstamo cambia tasa/cuota en el tiempo; ¿cómo se resuelve el tramo vigente de un período?
5. **`TotalPagado`**: ¿por período o acumulado? (doble uso en Plan vs Resumen). ¿Cómo interactúa con `ajusteInicial`?
6. **Estrategias**: ¿sobre qué porción se calcula el ahorro (todo el plan o sólo lo proyectado)?
7. **Persistencia/migración**: colecciones nuevas; ¿cómo se versiona sin pérdida?

Estas son las decisiones D1–D5 de la spec y las decisiones técnicas que las materializan.

---

## 2. Decisión

**Se construye un motor puro (`loan_calculator`) con dos modos —`real` y `calc`—, todo en `Decimal` + `int`
bps, con redondeo a 2 decimales por período; resolución de tramo por fecha; estrategias calculadas sobre la
porción proyectada con meta por búsqueda binaria; y colecciones Isar aditivas migradas V2→V3.** Concretamente:

### 2.1 Modo `real` vs `calc` (núcleo)

- **`real`** — el plan usa el **interés real** de cada `LoanPayment`:
  `capital = cuota − interésReal − FECI − seguro − comisión` (menos `ajusteInicialBps` **sólo** en el primer
  pago real si `>0`, **D2**); `saldo −= capital`. Reproduce el banco **al centavo**. Si faltan pagos reales,
  se **proyecta** el resto con la fórmula `calc` desde el saldo/fecha del último pago real (filas `real=false`,
  **D5**); sin pagos reales, se proyecta desde la emisión.
- **`calc`** — sin interés del banco: `interés = round2(saldo × tasa / 12)` (30/360) o
  `round2(saldo × tasa × días / base)` (días reales); `capital = cuota − interés − FECI − seguro − comisión`;
  `saldo −= capital`. Arranca de `saldoInicialBps` si existe, si no de `principalBps` (**D3**; `principal` es
  informativo).

### 2.2 Convención de días: 30/360 vs actual360/actual365

- La convención es **por préstamo** (`Loan.convencion`), con `baseAnual ∈ {360,365}`.
- **30/360 (`conv30360`)**: `días = 30` (fijo); `interés = saldo × tasa / 12`.
- **actual360 / actual365**: `días = (fecha − fechaAnterior).inDays` reales; `interés = saldo × tasa × días / base`.
- **FECI** sigue la misma base (`saldo × feciRate × (30|días) / base`).
- **Razón**: los bancos usan convenciones distintas; el fixture usa 30/360 con cuotas fijas, pero préstamos con
  días reales (p. ej. desembolsos a media temporada) requieren `actual*`. El modo `real` **manda** sobre la
  convención para las filas del banco (el interés es dato, no fórmula); la convención sólo rige la **proyección**.

### 2.3 Redondeo exacto a 2 decimales por período

- **Cada componente** (interés, FECI, capital) y el **saldo** se redondean a **2 decimales por período**
  (`DecimalUtils.round2`, half-up).
- El **capital del último período** se **fuerza** al saldo remanente para cerrar en `0.00` exacto.
- **Razón y evidencia**: es lo que hace "cuadra al centavo". Se **verificó en T1** simulando el algoritmo con
  `Decimal`: las **26 filas** del fixture cuadran a **0,00** (p1 `130,73/345.019,27`; p2 `289,52/344.729,75`;
  p3 `396,06/344.333,69`; final `340.447,79`; `Σcapital=4.702,21`). El redondeo por período (no sólo al mostrar)
  es **requisito**, no un detalle de presentación.

### 2.4 Resolución de tramo por fecha (`max fechaInicio ≤ d`)

- Para el período cuyo pago cae en `d`, se usa el `ConditionSegment` con **mayor `fechaInicio ≤ d`**.
- `fechaFin` es **informativa** (día antes del siguiente tramo; el último en curso `null`); **no** decide el cálculo.
- **Razón**: un préstamo cambia tasa y **cuota** en el tiempo (tramo 1: 5,5% cuota `1.903,55`; tramo 2 desde
  `2023-10-01`: 6,25% cuota `2.009,94`). El fixture confirma que el pago 10 (`2023-10-01`) ya usa la cuota del
  tramo 2. El resolutor `max fechaInicio ≤ d` reproduce exactamente ese cambio.

### 2.5 `TotalPagado` — doble definición (D1)

- **Columna del Plan**: `TotalPagado(fila) = interés + FECI + seguro + comisión + capital` **por período** (no acumulado).
- **KPI "Total Pagado" del Resumen**: **acumulado `Σ filas`**.
- **`ajusteInicial` (D2)**: se resta **sólo** en el primer pago **real** si `>0`; en `calc` no aplica.
  *Borde*: en el pago 1 real con ajuste, la fila = `cuota − ajuste` (el ajuste se expone aparte). Si el operador
  quiere que el KPI iguale `Σ cuotas`, se suma el ajuste una vez (punto de confirmación del `plan.md` §9).

### 2.6 Guardas: negAmort y tope 1500

- `capital ≤ 0` (la cuota no cubre interés+cargos) ⇒ `negAmort = true`, se emite la fila del descuadre y se
  **detiene** (sin bucle infinito).
- Tope de seguridad **1500** períodos ⇒ `alcanzadoLimite1500 = true` y se detiene. Determinista y testeable.

### 2.7 Estrategias sobre la porción proyectada + meta por búsqueda binaria

- La comparación de estrategias se calcula **sólo sobre la porción proyectada** (los **pagos reales quedan fijos**):
  `interesFuturoAhorrado = Σinterés(proy base) − Σinterés(proy estrategia)`;
  `mesesAhorrados = nProy(base) − nProy(estrategia)`; más `fechaLiquidacion` y `descripcion` en español.
- **Meta por fecha**: `requiredMonthlyExtra` se resuelve por **búsqueda binaria** del abono mensual extra que
  liquida `≤ meta`.
- **Razón**: mezclar el ahorro con los pagos ya ocurridos daría cifras engañosas; el usuario decide sobre lo
  que **aún** puede pagar. La binaria es monótona (a más abono, antes liquida) y determinista.
- Estrategias v1: `abonoMensual`, `cuotaPct`, `abonoAnual`, `pagoUnico`, `metaFecha`. **`refinanciar` fuera de v1**.

### 2.8 Persistencia aditiva y migración V2→V3

- **4 colecciones Isar nuevas** (`Loan`, `ConditionSegment`, `LoanPayment`, `Strategy`) + 1 campo aditivo
  (`RecurringRule.loanId`). Isar auto-migra el esquema (aditivo, sin renombrar/borrar).
- `AppSettings.dbSchemaVersion` sube **2 → 3** vía `LoansMigration` (idempotente, sin backfill de datos porque no
  hay datos previos que transformar). Reversible: la versión previa ignora las colecciones nuevas.

### 2.9 Integración recurring y dashboard

- **recurring → `LoanPayment`**: `RecurringRule.loanId` liga la cuota; `RecurringGenerator` crea un `LoanPayment`
  idempotente (`origen=recurrente`, `recurringRuleId`). Si el interés es desconocido (`interesRealBps == 0`), el
  motor lo calcula por fórmula (ver §3 alt. A2 y `data-model.md` §8).
- **Dashboard deuda consolidada**: `Σ saldoActual` de préstamos `activo`; se refleja en el patrimonio neto
  (`net = cash + inv − debt`) con tarjeta "Deuda" (semántica a confirmar, `plan.md` §9).

---

## 3. Alternativas consideradas

| # | Alternativa | Descripción | Por qué se descarta / trade-off |
|---|-------------|-------------|----------------------------------|
| A1 | **Sólo modo `real`** | Exigir siempre el interés del banco | No cubre préstamos **sin** desglose bancario; el operador pidió un modo `calc` de primera clase. Se pierden casos reales. |
| A2 | **Sólo modo `calc`** | Calcular siempre por fórmula | **No cuadra al centavo** con el banco cuando el banco usa su propio desglose (comisiones, ajustes, redondeos). El fixture sólo cuadra respetando el interés real por pago. |
| B | **Redondear sólo al mostrar** | Mantener precisión interna y redondear en UI | **Descuadra**: el banco redondea por período; sin redondeo por período, capital/saldo derivan céntimos y no reproducen el Excel. Verificado: se necesita 2 decimales por período para 26/26 a 0,00. |
| C | **`fechaFin` decide el tramo** | Usar el rango `[inicio,fin]` para resolver | Frágil con tramos "en curso" y solapamientos; `max fechaInicio ≤ d` es robusto y coincide con el fixture (pago 10 ya en tramo 2). |
| D | **`TotalPagado` sólo acumulado** | Una sola definición acumulada | El Plan necesita el valor **por fila** (para leer cada cuota) y el Resumen el acumulado; se documentan **ambas** (D1). |
| E | **Estrategias sobre todo el plan** | Calcular ahorro incluyendo pagos pasados | Cifras engañosas (el pasado no se puede "ahorrar"); el ahorro sólo tiene sentido sobre lo **proyectado**. |
| F1 | **`interesRealBps==0` = interés 0 real** | Tratar 0 como valor real | Inplausible para un préstamo y **descuadra** las cuotas recurrentes recién creadas (interés aún desconocido). Se usa `0` = **desconocido ⇒ calcular** (alt. `interesConocido` documentada). |
| F2 | **Flag `interesConocido` (campo extra)** | Booleano explícito | Válido y más explícito, pero añade un campo; `0` como centinela es suficiente y más simple. Se documenta como alternativa si el operador lo prefiere. |
| G | **Migración destructiva / no versionar** | No tocar la versión de esquema | Rompe el patrón `007-lotes`/`MigrationRunner` y la reversibilidad. Se usa migración **aditiva idempotente** V2→V3. |
| ✅ | **Motor dual `real`/`calc` + redondeo 2/período + tramo por fecha + estrategias sobre proyectado + colecciones aditivas + búsqueda binaria** | §2 | Mínimo, exacto, coherente con la Constitución (Art. V), testeable al centavo con el fixture, y reversible. |

---

## 4. Consecuencias

### Positivas
- **Exactitud verificable**: el motor reproduce el banco **al centavo** (26/26 filas a 0,00 con el fixture),
  gracias al redondeo por período y al modo `real`.
- **Cobertura completa**: `calc` cubre préstamos sin desglose; `real` cubre los que sí lo tienen.
- **Aditivo y reversible**: 4 colecciones nuevas + 1 campo opcional; sin migración destructiva; la versión previa
  sigue operando (ignora las tablas nuevas).
- **Testeable**: motor **puro** (sin Isar) → pruebas al centavo; estrategias deterministas; meta por binaria.
- **Offline y privado**: todo local; datos de deuda tras PIN/biometría existentes.
- **Buen encaje con la fábrica**: feature greenfield con spec/plan/data-model/adr y TDD.

### Negativas / costos asumidos
- **Alta exigencia de exactitud**: cualquier `double` o redondeo mal puesto rompe el cuadre; se mitiga con
  pruebas del fixture y grep de `double`.
- **Complejidad del dual-mode**: el camino `real`+proyección (D5) y la porción-proyectada de estrategias añaden
  lógica; se acota con guardas (negAmort/1500) y pruebas.
- **Semántica nueva en dashboard**: restar deuda cambia el "Patrimonio neto"; se expone como tarjeta y se confirma.
- **Puntos de confirmación** (no bloquean): KPI vs `ajusteInicial`; `interesRealBps==0`=desconocido; recurring
  `LoanPayment` solo vs también `Transaction`; dashboard restar vs informativo.

### Neutras
- La seguridad del dispositivo (PIN/biometría) y el pipeline de release no cambian.
- El export reutiliza el patrón `syncfusion` existente.

---

## 5. Nota de sensibilidad de datos (privacidad)

Los datos de préstamos (saldo, deuda, condiciones) son **financieros y sensibles**: se almacenan **sólo** en
Isar local y quedan protegidos por el **PIN/biometría existentes** (specs 011/012). No se transmite nada por red
(offline-first). No se crea material criptográfico nuevo. *(No es un threat-model completo; el foco de este ADR
es la exactitud monetaria y la reversibilidad del esquema.)*

---

## 6. Implicaciones de implementación (resumen; detalle en `plan.md`)

- **Nuevo** `lib/data/services/loan_calculator.dart` — `AmortRow`/`LoanPlan`/`build` (real+calc, 30/360/actual,
  redondeo 2/período, guardas negAmort/tope 1500, proyección D5).
- **Nuevo** `lib/data/services/strategy_engine.dart` — `compareStrategies` (porción proyectada), `requiredMonthlyExtra` (binaria).
- **Nuevo** `lib/data/services/loan_excel_exporter.dart` — export `.xlsx` del plan.
- **Nuevos** modelos `loan.dart`, `condition_segment.dart`, `loan_payment.dart`, `strategy.dart` + repos.
- **Modificar** `database.dart` (registro), `migration_runner.dart` (V2→V3) + **nuevo** `loans_migration.dart`.
- **Modificar** `recurring_rule.dart` (`loanId` aditivo) y `recurring_generator.dart` (crear `LoanPayment`).
- **Nuevos** providers en `providers.dart`; **nuevas** pantallas en `lib/features/loans/`; **rutas** en `router.dart`.
- **Modificar** `dashboard_screen.dart` (tarjeta Deuda) y ARB es/en.
- **No** cambiar: seguridad (PIN/biometría), keystore/CI/Obtainium, ni módulos no relacionados.

---

## 7. Verificación (gates deterministas)

De `spec.md` §Success Criteria, verificado por:
- **Prueba 1 (real, fixture)**: 26/26 pagos cuadran (capital/saldo ≤0,01, objetivo 0,00), saldo final `340.447,79`.
- **Prueba 2 (calc 30/360)**: 240 pagos, saldo `0,00`, capital total `200.000,00`, cuota `1.631,19`, pago1
  `1.250,00+361,19+20,00`.
- **Prueba 3 (negAmort/tope)**: cuota insuficiente ⇒ `negAmort=true`, sin bucle; respeta 1500.
- **Prueba 4 (estrategias)**: `+$300/mes` ⇒ `mesesAhorrados>0`, `interesFuturoAhorrado>0`; `metaFecha` ⇒
  `requiredMonthlyExtra>0` y liquida `≤ meta`.
- **Migración**: `LoansMigration` idempotente, V2→V3, sin pérdida de datos (test de arranque).
- **Integración/UI**: recurring→`LoanPayment` idempotente; tab Plan con `TotalPagado` e interés editable;
  export `.xlsx`; dashboard deuda. `flutter analyze` = 0 nuevos; suite (≈415) verde; `dart format` sin diffs;
  **sin `double`** en dinero (grep + revisión).

Una decisión se considera cumplida cuando **todos** los tests de la matriz FR→test del `plan.md` §6 pasan
(Art. III) y la **prueba 1 cuadra al centavo** con el fixture (Art. V).

---

## 8. Referencias

- `specs/013-prestamos/spec.md` — US1–US6, FR-001…FR-024, SC-001…SC-008, tabla de los 26 intereses reales.
- `specs/013-prestamos/plan.md` — hallazgos, algoritmo (`build`), estrategias, meta binaria, UI, TDD, riesgos, DoD.
- `specs/013-prestamos/data-model.md` — 4 colecciones Isar, `RecurringRule.loanId`, migración V2→V3, golden.
- `specs/007-lotes-inversiones/data-model.md` — patrón de colección aditiva + `dbSchemaVersion` + `MigrationRunner`.
- `specs/010-i18n-fase-b/adr/ADR-010-*.md` — i18n ARB es/en.
- `specs/011-pin-security-harden/adr/ADR-011-*.md` y `specs/012-biometric-activation/adr/ADR-012-*.md` — datos sensibles protegidos por PIN/biometría.
- `.specify/memory/constitution.md` — Art. I (offline), II (privacidad), III (TDD), IV (simplicidad), V (dinero exacto), VI (UX).
- Fixture: `Key Feature/GG Plan de Pago v2.xlsx` (`Historial`, `New Feature`). Prompt: `Key Feature/PROMPT-implementar-prestamos.md`. Mockups: `Key Feature/Noova-Prestamo-*.html`.
- Código inspeccionado (HEAD `main`): `lib/data/database.dart`, `lib/data/migrations/*`, `lib/data/models/{app_settings,recurring_rule,investment_lot}.dart`, `lib/data/services/{recurring_generator,excel_exporter}.dart`, `lib/data/providers.dart`, `lib/core/utils/decimal_utils.dart`, `lib/core/router.dart`, `lib/theme/app_colors.dart`, `lib/features/dashboard/dashboard_screen.dart`, `pubspec.yaml`.
