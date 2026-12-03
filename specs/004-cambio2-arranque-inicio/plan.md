# Plan técnico — Arranque siempre en Inicio (Cambio 2 de 4)

**Feature**: `004-cambio2-arranque-inicio`
**Spec fuente**: `specs/004-cambio2-arranque-inicio/spec.md`
**Fecha**: 2026-12-03 · **Rama de trabajo**: `main` (no se crea branch; solo artefactos en `specs/004-…/`)
**Estado**: Draft de diseño (no implementado)

> Documento de **qué cómo** construir. No contiene código de producción. La implementación se
> ejecuta en una tarea posterior siguiendo este plan y el ciclo TDD de la constitución.

---

## 1. Objetivo

Garantizar que la app **abra siempre en Inicio (Dashboard, `/dashboard`)** tanto en *cold start*
(proceso muerto) como en *resume* (vuelta de segundo plano), corrigiendo el defecto de "restaura
la última pantalla visitada". Única excepción de destino en *resume*: **borrador de captura
abierto con datos** → se preserva (no se navega). Precedencia:
**Onboarding > Bloqueo > destino (Inicio por defecto; excepción borrador en resume)**.

Alcance y out-of-scope se heredan literalmente de `spec.md` (§Alcance, §Out of Scope). Este plan
no re-define el contenido de Inicio ni la navegación normal entre pantallas.

---

## 2. Hallazgos de inspección (estado actual del código)

`graphify` **no está disponible** en el entorno (no está en `PATH` y solo se menciona en
`AGENTS.md:25` como fuente de verdad deseada). El análisis de impacto se realizó por **inspección
directa** de `lib/` y `test/` con `ripgrep`/lectura de archivos. Resultados verificables:

| # | Archivo | Hallazgo relevante (verificado) |
|---|---------|----------------------------------|
| 1 | `lib/core/router.dart:35` | `buildRouter()` ya define `initialLocation: '/dashboard'`. **Cold start ya entra a Inicio.** Solo falta blindarlo con test. |
| 2 | `lib/core/router.dart:36-52` | `redirect` síncrono aplica guardas: `/lock` si `pinRequired && !unlocked`; `/onboarding` si `!onboardingDone`; rebota `/investments` a `/dashboard` si `!investmentsEnabled`. **Estas guardas se conservan sin cambios.** |
| 3 | `lib/core/router.dart:25-30` | `UnlockState` (singleton) cachea `pinRequired` (en `main.dart`) y `unlocked` que arranca `false`. |
| 4 | `lib/core/router.dart:137-139,144-150` | `LockGate`: si no hay PIN → `context.go('/dashboard')`; `onUnlocked` → `context.go('/dashboard')`. |
| 5 | `lib/app.dart:10-31` | Raíz `NoovaApp` (`ConsumerState`). `_router = buildRouter()` **creado una sola vez** como campo (clave: el observer debe usar esta instancia estable, no reconstruir router). **Aquí se ubica el observer de ciclo de vida.** |
| 6 | `lib/main.dart:32-41` | En arranque se cachean `UnlockState.pinRequired` y `AppFlags.onboardingDone / investmentsEnabled / voiceEntryEnabled` desde `AppSettings`. |
| 7 | `lib/core/app_flags.dart` | Clase estática de flags síncronos (`onboardingDone`, `investmentsEnabled`, `voiceEntryEnabled`). Adecuada para guardas del `redirect`; **no** para estado reactivo de borrador. |
| 8 | `lib/features/transaction/quick_add_modal.dart` | `QuickAddModal` es **el único modal de captura de transacción** y es compartido por todos los flujos (ver #9). Tiene el estado del formulario: `_amountText`, `_categoryId`, `_descCtrl`, `_date`, `_type` (`:39-67`), guarda en `_save()` (`:74-103`) y limpia en `dispose()` (`:63-67`). **Único punto de instrumentación del borrador.** |
| 9 | Openers de `QuickAddModal` (ninguno cambia, solo lo abren) | `dashboard_screen.dart:53-59` (FAB NoovaFab), `dashboard/widgets/category_dashboard_card.dart:36-44` (swipe/tap), `quincenal_screen.dart:265-272` (FAB), `voice_entry_sheet.dart:27-39` (voz pre-rellenando). `dashboard/widgets/quick_add_button.dart` define `QuickAddButton` pero **no se usa** hoy. |
| 10 | `lib/core/services/notification_service.dart:13-25` | `_plugin.initialize(settings)` **sin** `onDidReceiveNotificationResponse` → **no existen deep-links ni routing por payload**. Tocar una notificación solo abre/reanuda la app. En v1 el destino es Inicio de forma natural. |
| 11 | `lib/data/models/app_settings.dart` | `onboardingDone` (`:39`) e `investmentsEnabled` (`:42`) persistidos; ya cacheados por `main.dart`. |
| 12 | Ciclo de vida | **No existe** ningún `WidgetsBindingObserver` ni `didChangeAppLifecycleState` en `lib/` (0 coincidencias). Se introduce por primera vez en este cambio. |
| 13 | Restoration | **Confirmado: NO hay `restorationScopeId` / `RestorationScopeId` / `restorationId` en `lib/`** (0 coincidencias) ni en `MaterialApp.router` (`app.dart:23-30`). No hay restauración de estado de navegación entre procesos. El defecto "vuelve a Metas" proviene del **estado en memoria del proceso vivo**, no de `restorationScopeId`. |
| 14 | `test/` | 19 archivos de test; existen `test/widget_test.dart` (pumpea `NoovaApp` y verifica Dashboard) y `test/core/utils/*`. **No hay** tests de router/arranque/ciclo de vida → se agregan. |

### 2.1 Consecuencia de impacto (resumen)

- El cambio es **acotado y de bajo radio**: se toca `lib/app.dart` (observer), se agrega
  `lib/core/app_lifecycle.dart` (resolver + helper), un provider de borrador y se instrumenta
  `quick_add_modal.dart`. El `redirect` y las rutas existentes **no se reescriben**.
- No hay `restorationScopeId`, por lo que no procede "desactivar restauración": basta con forzar
  el destino en cold start (ya vía `initialLocation`) y en resume (vía observer).
- Como todos los flujos de captura convergen en `QuickAddModal`, marcar/limpiar el borrador en un
  único widget cubre el 100% de los formularios de transacción (sin tocar cada opener).

---

## 3. Enfoque técnico (decisiones de diseño)

### D1 — Cold start: conservar `initialLocation: '/dashboard'` y blindarlo con test
`router.dart:35` ya entra a Inicio en arranque frío. **No se cambia.** Se añade un test de
regresión que asserta que `buildRouter()` expone `/dashboard` como ruta inicial (y/o que el primer
render no sea otra pantalla). No se introduce `initialLocation` dinámico.

### D2 — Observer de ciclo de vida en la raíz
`_NoovaAppState` (`lib/app.dart`) pasa a `with WidgetsBindingObserver`:
- `initState()`: `WidgetsBinding.instance.addObserver(this)`.
- `dispose()`: `WidgetsBinding.instance.removeObserver(this)`.
- `didChangeAppLifecycleState(state)`: en `AppLifecycleState.resumed` → delegar en el coordinador
  `onAppResumed(router: _router, isLocked: …, draftCount: …, onboardingDone: …)`.
La lógica pura del resolver se aísla en **`lib/core/app_lifecycle.dart`** para poder testearla sin
UI (TDD). El `State` solo conecta Flutter (observer) + el `_router` **estable** ya existente.

> Se descarta crear `app_lifecycle.dart` como widget `StatefulWidget` separado: añadiría un nodo
> extra al árbol sin beneficio (Art. IV). El observer vive en la raíz existente; el módulo
> `app_lifecycle.dart` contiene **solo** funciones puras + un helper de acción de navegación.

### D3 — Resolver único de destino de entrada (`resolveEntryDestination`)
Función **pura**, testeable, con precedencia exacta del spec:

```
enum EntryDestination { onboarding, lock, dashboard, preserve }

EntryDestination resolveEntryDestination({
  required bool isResume,        // false = cold start, true = resume
  required bool onboardingDone,  // AppFlags.onboardingDone
  required bool lockRequired,    // UnlockState.pinRequired
  required bool unlocked,        // UnlockState.unlocked
  required int activeDraftCount, // borradores con datos (ver D4)
}) {
  if (!onboardingDone) return EntryDestination.onboarding;              // 1º onboarding (precede a todo)
  if (lockRequired && !unlocked) return EntryDestination.lock;          // 2º bloqueo
  if (isResume && activeDraftCount > 0) return EntryDestination.preserve; // excepción SOLO en resume (FR-013)
  return EntryDestination.dashboard;                                    // por defecto Inicio
}
```

- `isResume = false` garantiza que un **cold start nunca preserva** borrador (FR-013), aunque
  existiera un contador residual (no debería, el proceso murió).
- Precedencia coherente con el metadata del padre: `Onboarding > Bloqueo > destino`.

### D4 — Excepción de borrador: contador global reactivo (no `AppFlags`)
Se introduce un provider **`activeDraftCountProvider`** (Riverpod `NotifierProvider<int>` /
`StateProvider<int>`) en
`lib/features/transaction/providers/draft_provider.dart` (junto a `transaction_provider.dart`).
- **Por qué counter y no bool:** FR-008 exige que un modal *vacío* NO cuente como borrador. Un
  simple `AppFlags.draftOpen` marcado "al abrir" violaría FR-008. El contador cuenta **solo
  borradores *dirty*** (con al menos un dato), de forma robusta ante anidamiento/múltiples hojas.
- **Instrumentación única en `QuickAddModal`** (`quick_add_modal.dart`):
  - Cada instancia obtiene un token/no-marca `_counted = false`.
  - Getter `_hasDraftData`: `_amountText` no vacío **o** `_categoryId != null` **o**
    `_descCtrl.text` no vacío (un modal recién abierto y vacío → `false`).
  - En `build`/`onChanged`: si `_hasDraftData && !_counted` → `ref.read(activeDraftCountProvider.notifier).increment(); _counted = true`.
  - En `dispose()`: si `_counted` → `decrement()` (cubre descartar cerrando la hoja).
  - En `_save()` (ambas rutas: `_saveAndAnother` y cierre): si `_counted` → `decrement(); _counted = false` (FR: "guardado/descartado justo antes de reanudar → no hay borrador").
  - Tras `_saveAndAnother` el formulario se limpia (`:89-99`) → vuelve a `_hasDraftData == false`
    hasta que el usuario introduzca de nuevo datos → se re-cuenta correctamente.
- **Por qué no `AppFlags`:** `AppFlags` es estático y no notifica a la UI; el observer necesita
  leerlo sincrónicamente, pero el *estado* de borrador es dinámico y debe poder decrementarse al
  guardar. Un provider en `ProviderScope` (vida de app) lo mantiene accesible desde el
  `ConsumerState` raíz vía `ref.read(...)`.

### D4b — Modal vacío al reanudar (caso borde)
Si existe una hoja de captura **vacía** (`activeDraftCount == 0`) y el resume resuelve `dashboard`,
para evitar un overlay residual sobre Inicio el coordinador debe **descartar la ruta modal de
captura vacía antes** de `go('/dashboard')` (p. ej. `Navigator.pop` de la hoja, inocuo porque no
hay datos). Se cubre con test de widget (FR-008 + US2). Si no hay hoja abierta, no-op.

### D4c — Auditoría de flujos de captura (qué cuenta como borrador)
El spec define "borrador de captura" como **formulario/modal de captura de transacción
(ingreso/gasto)** con ≥1 dato sin guardar. Clasificación para el implementador (auditar, no
sobre-marcar):

| Flujo | Archivo | ¿Cuenta como borrador? | Motivo |
|-------|---------|------------------------|--------|
| Captura rápida de transacción | `features/transaction/quick_add_modal.dart` | **Sí (único punto, cubre todos sus openers)** | Es el formulario de captura de ingreso/gasto. |
| Voz → transacción | `features/voice/voice_entry_sheet.dart:27-39` | **Sí, vía `QuickAddModal`** | Desemboca en el mismo widget; ya cubierto. |
| **Edición** de transacción existente | `features/transaction/transaction_detail_screen.dart` | **No (fuera de alcance)** | No es captura nueva; es edición de un registro ya persistido. |
| Importación Excel/CSV | `features/import/*` | **No (fuera de alcance)** | Es importación por lotes, no un "borrador de captura" del spec. Si a futuro retuviera estado largo sin guardar, sería otro cambio. |
| Otros modales (metas, presupuestos, categorías, recurrentes, inversiones) | `features/*` | **No** | No son captura de transacción ingreso/gasto. |

> Regla para el implementador: instrumentar **solo** `QuickAddModal` (cubre captura + voz). No
> marcar edición ni import como borrador (evita falsos positivos que bloquearían el reset a Inicio).

### D5 — Guardas (no resetear en casos sensibles)
El coordinador **no navega** cuando:
- `!AppFlags.onboardingDone` → destino `onboarding` (permanece/va a Onboarding) (FR-004/FR-010).
- `UnlockState.pinRequired && !UnlockState.unlocked` → destino `lock` (no se navega a Inicio
  durante el bloqueo) (FR-009, US4.4).
- `investmentsEnabled`: el destino por defecto es `/dashboard`, siempre permitido; el `redirect`
  ya rebota `/investments` → `/dashboard` si el flag está apagado. **No se navega nunca a rutas de
  inversión** desde el resume, por lo que el flag se respeta por construcción (FR implícito).

### D6 — Idempotencia y "sin parpadeo" (FR-014, US2.3)
El coordinador solo ejecuta `router.go(destino)` si el destino difiere de la ubicación actual
(`router.routerDelegate.currentConfiguration.uri.path`, go_router ^14.6.2 ya en `pubspec.yaml:45`).
Reanudar estando ya en `/dashboard` → **no-op** (sin recarga ni parpadeo). Múltiples resumes
seguidos → mismo resultado (idempotente).

### D7 — Sin restauración de estado (confirmado)
Verificado (#13): no existe `restorationScopeId`. No se añade. El comportamiento se logra
forzando destino; no se persiste/restaura pila de navegación.

### D8 — Notificaciones v1: forzar Inicio, sin deep-links
`NotificationService` no tiene `onDidReceiveNotificationResponse` (#10). En v1:
- Cold start desde notificación → `initialLocation '/dashboard'` (ya correcto).
- Resume desde notificación (tap con app viva) → dispara `resumed` → coordinador → Inicio.
- **No se registra ningún handler de payload/deep-link** (FR-011/FR-012). Si en el futuro se
  añade, deberá ignorar el `payload` y delegar en `resolveEntryDestination`. Se documenta como
  verificación, no como cambio de código.

### D9 — Interacción bloqueo/onboarding (nota de alcance)
Este cambio **no introduce re-bloqueo al pasar a segundo plano**. El código actual no re-arma
`UnlockState.unlocked=false` en `paused`/`inactive`. Por tanto US4 escenario 2 ("resume → se exige
desbloqueo") solo se satisface cuando el bloqueo *ya* estaba visible (guard D5) o en cold start
(`unlocked=false` inicial). **Si el negocio requiere re-bloqueo en cada resume, es un cambio de
seguridad separado** (ver §9 Preguntas abiertas). Se mantiene fuera de alcance para respetar
Art. IV (simplicidad) y el enfoque pedido.

---

## 4. Diagrama de decisión (redirect / resume)

**A) `redirect` (guarda de seguridad, sin cambios) — se evalúa en cada navegación:**

```mermaid
flowchart TD
  A[Navegación solicitada -> loc] --> B{loc == /lock?}
  B -- sí --> Z[permitir /lock]
  B -- no --> C{pinRequired && !unlocked?}
  C -- sí --> L[-> /lock]
  C -- no --> D{!onboardingDone && loc != /onboarding?}
  D -- sí --> O[-> /onboarding]
  D -- no --> E{onboardingDone && loc == /onboarding?}
  E -- sí --> H[-> /dashboard]
  E -- no --> F{loc iniciaWith /investments && !investmentsEnabled?}
  F -- sí --> H
  F -- no --> Z2[permitir navegación normal]
```

**B) Resolver de entrada (cold start + resume) — decide a dónde entrar:**

```mermaid
flowchart TD
  R[Evento: cold start ó resume] --> Q1{onboardingDone?}
  Q1 -- no --> ONB[ONBOARDING -> /onboarding]
  Q1 -- sí --> Q2{pinRequired && !unlocked?}
  Q2 -- sí --> LCK[LOCK -> /lock]
  Q2 -- no --> Q3{isResume && activeDraftCount > 0?}
  Q3 -- sí --> PRS[PRESERVE -> no navegar, dejar borrador]
  Q3 -- no --> DSH[DASHBOARD -> /dashboard si no estamos ya ahí]
```

**C) Tabla de acciones del coordinador (`onAppResumed` / arranque):**

| Destino | Condición | Acción |
|---|---|---|
| `onboarding` | `!onboardingDone` | `router.go('/onboarding')` si aplica |
| `lock` | `pinRequired && !unlocked` | `router.go('/lock')` si aplica |
| `preserve` | `isResume && draftCount>0` | **no navegar** (borrador intacto) |
| `dashboard` | por defecto | descartar hoja vacía (D4b) y `go('/dashboard')` si `location != /dashboard` |

---

## 5. Archivos a crear / modificar

> Ningún archivo se toca en esta tarea de planificación. Tabla para la tarea de implementación.

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Nuevo** | `lib/core/app_lifecycle.dart` | `EntryDestination`, `resolveEntryDestination(...)` (puro) + `applyEntryDestination(router, dest, draftCount)` (helper de navegación idempotente). |
| **Nuevo** | `lib/features/transaction/providers/draft_provider.dart` | `activeDraftCountProvider` (`NotifierProvider<int>` con `increment/decrement/reset`). |
| **Modificar** | `lib/app.dart` | `_NoovaAppState with WidgetsBindingObserver`; `addObserver/removeObserver`; `didChangeAppLifecycleState` → coordinador usando `_router` estable + `ref.read(activeDraftCountProvider)`. |
| **Modificar** | `lib/features/transaction/quick_add_modal.dart` | Marcar/limpiar `activeDraftCountProvider` según `_hasDraftData`; decrementar en `_save()` y `dispose()`. (Sin cambios de UI/UX.) |
| **Sin cambios** | `lib/core/router.dart` | `initialLocation '/dashboard'` se conserva; `redirect` intacto (solo se cubre con test). |
| **Sin cambios** | `lib/core/services/notification_service.dart` | v1 sin deep-links; solo verificación (D8). |
| **Sin cambios** | `lib/core/app_flags.dart`, `lib/main.dart` | Ya exponen/cachean las guardas necesarias. |
| **Nuevo** | `test/core/app_lifecycle_test.dart` (o `test/app_lifecycle_test.dart`) | Unit tests del resolver (matriz de precedencia). |
| **Nuevo** | `test/core/router_test.dart` | `initialLocation` resuelve a `/dashboard`; `redirect` respeta onboarding/lock/investments. |
| **Nuevo/Ampliar** | `test/integration/startup_navigation_test.dart` | Widget/integración: cold start→Inicio, resume→Inicio, borrador→preserva, vacío→Inicio, onboarding→Onboarding, lock→lock. |
| **Ampliar** | `test/widget_test.dart` | Aserta `initialLocation '/dashboard'` de `buildRouter()` (regresión cold start). |

---

## 6. Plan TDD / pruebas (orden Red → Green → Refactor)

La constitución exige test que falla primero. Orden propuesto (los nombres de archivo son
orientativos; `test/core/router_test.dart` y `test/app_lifecycle_test.dart` son aceptables):

1. **Unit — resolver** (`test/core/app_lifecycle_test.dart`):
   - `!onboardingDone` + cualquier estado → `onboarding` (precede aunque `lockRequired`).
   - `onboardingDone && pinRequired && !unlocked` → `lock`.
   - `onboardingDone && !pinRequired && isResume && draftCount>0` → `preserve`.
   - `onboardingDone && !pinRequired && isResume && draftCount==0` → `dashboard`.
   - `onboardingDone && !pinRequired && !isResume && draftCount>0` → `dashboard` (**FR-013: cold start no preserva**).
   - Idempotencia: misma entrada → misma salida.
2. **Unit — contador de borrador** (mismo archivo o `draft_provider_test.dart`):
   - Abrir modal vacío no incrementa; introducir monto incrementa; guardar decrementa; cerrar decrementa; doble count no duplica.
3. **Widget — cold start** (`test/integration/startup_navigation_test.dart` + `widget_test.dart`):
   - `buildRouter().routerDelegate.currentConfiguration.uri.path == '/dashboard'` (o primer render Dashboard). FR-001/FR-002/FR-003.
4. **Widget — resume sin borrador**: simular `didChangeAppLifecycleState(resumed)` en una pantalla no-Inicio → termina en `/dashboard`. FR-006, US2.
5. **Widget — resume con borrador (dirty)**: abrir `QuickAddModal`, introducir monto, simular `resumed` → la hoja sigue abierta y en la misma pantalla, sin navegar. FR-007, SC-003.
6. **Widget — resume con modal vacío**: abrir hoja sin datos, simular `resumed` → navega a Inicio (y no queda overlay). FR-008, D4b.
7. **Widget — onboarding incompleto**: `AppFlags.onboardingDone=false` → resume/cold start quedan en `/onboarding`. FR-004/FR-010.
8. **Widget — bloqueo**: `pinRequired=true, unlocked=false` → resume/cold start → `/lock`; tras unlock (mock) → Inicio. FR-005/FR-009.
9. **Notificación v1**: arranque desde "notificación" (equivalente a cold start / resumed) → Inicio; payload ignorado. FR-011/FR-012.

Verificación final (harness del repo): `flutter analyze` (0), `flutter test` (verde),
`dart format --set-exit-if-changed .` (sin diffs), y `dart run tool/check_raw_values.dart` (exit 0)
si no hay tokens nuevos (esperado: no se añaden colores/valores crudos).

Matriz de trazabilidad FR → prueba:

| FR | Prueba |
|----|--------|
| FR-001/002/003 | 3 (cold start → Inicio) |
| FR-004/010 | 7 (onboarding) |
| FR-005/009 | 8 (bloqueo) |
| FR-006 | 4 (resume sin borrador) |
| FR-007 | 5 (resume con borrador) |
| FR-008 | 6 (modal vacío) |
| FR-011/012 | 9 (notificación) |
| FR-013 | 1 (cold start no preserva) |
| FR-014 | 1 (idempotencia) |

---

## 7. Constitution Check

| Artículo | Principio | Cómo lo cumple este plan |
|----------|-----------|--------------------------|
| **III — Test-First (NO NEGOCIABLE)** | Test que falla antes de código; TDD red-green-refactor | §6 define el orden: resolver y contador se prueban primero (unit, puros); luego widget/integración por escenario. Nada de código sin test rojo previo. |
| **IV — Simplicity & YAGNI** | Mínimo viable; sin abstracciones especulativas | Un único resolver puro; un único punto de instrumentación (`QuickAddModal`); reutiliza `AppFlags`/`UnlockState`/`_router` existentes. **No** se añade restauración, ni deep-links, ni re-bloqueo (D9 explícito fuera de alcance). |
| **VI — UX Consistency** | Navegación consistente; punto de partida predecible | Inicio como hub estable; resume idempotente sin parpadeo (D6); nunca se pierde el borrador (FR-007). Respeta la nav inferior existente (sin cambios). |
| **V — Data Integrity** | Decimal, no float | **No aplica**: no se toca dinero ni cálculos monetarios. (Se deja constancia para el revisor.) |

**Complexity Tracking:** sin violaciones. No se requieren excepciones justificadas.

---

## 8. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| `router.go('/dashboard')` deja overlay de la hoja de captura | UI residual sobre Inicio | D4b: descartar hoja **vacía** antes de navegar; nunca navegar con borrador dirty. Test 6. |
| Falso "borrador" en modal vacío | Violaría FR-008 | Contador solo cuenta cuando `_hasDraftData`; init vacío = no-op. Test de contador + test 6. |
| Detección de datos incompleta (p. ej. fecha/tipo) | Subestimar borrador | `_hasDraftData` = monto O categoría O descripción; la fecha por defecto no cuenta (evita falsos positivos). Revisar en code-review vs §Borrador de spec. |
| Observer recreado / múltiples instancias | Navegaciones duplicadas | Observer en el `State` raíz único; `removeObserver` en `dispose`; `go` idempotente (D6). |
| `ref.read` del provider antes de montar `ProviderScope` | Crash | El observer vive bajo `NoovaApp` dentro de `ProviderScope` (main.dart:69); lectura en `resumed`, nunca en `initState`. |
| Confusión "resume → lock" (US4.2) sin re-bloqueo | Expectativa vs. código actual | Documentado en D9/§9; si negocio lo exige, tarea aparte. |
| Regresión de cold start por cambio de router | Abrir en pantalla equivocada | No se toca `initialLocation`; test de regresión (test 3). |

---

## 9. Preguntas abiertas / supuestos

1. **Re-bloqueo en resume (US4 escenario 2):** el código actual **no** re-arma el bloqueo al
   pasar a segundo plano. Este cambio no lo introduce (D9). *Decisión propuesta:* tratarlo como
   cambio de seguridad separado; si el PO confirma que se requiere ya, se planifica aparte
   (armar `UnlockState.unlocked=false` en `paused` y hacer `LockGate.onUnlocked` consciente de
   borrador). **No bloquea** el objetivo de "arranque en Inicio".
2. Se asume que un modal de captura vacío puede descartarse sin pérdida (D4b).
3. Se asume definición operativa de borrador = "≥1 dato introducido y no guardado" (spec §Assumptions).
4. v1: notificaciones sin payload/deep-link (D8).

---

## 10. Definition of Done

- [ ] `lib/core/app_lifecycle.dart` + `draft_provider.dart` creados (puros/testables).
- [ ] `app.dart` registra/desregistra observer y delega en el coordinador con `_router` estable.
- [ ] `quick_add_modal.dart` marca/limpia el contador sin cambiar UI.
- [ ] Todos los tests de §6 en verde; matriz FR→test completa.
- [ ] `flutter analyze` 0, `flutter test` verde, `dart format` sin diffs, `check_raw_values` exit 0.
- [ ] `initialLocation '/dashboard'` intacto; `redirect` intacto; sin `restorationScopeId`.
- [ ] ADR-004 aceptado y enlazado desde este plan.
