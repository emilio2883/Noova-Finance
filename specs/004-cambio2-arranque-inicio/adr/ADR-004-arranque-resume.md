# ADR-004 — Destino al arrancar y al reanudar: Inicio por defecto, borrador como excepción

- **Estado**: Aceptado
- **Fecha**: 2026-12-03
- **Feature**: `004-cambio2-arranque-inicio` (Cambio 2 de 4)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI)
- **Reemplaza/revierte**: recomendación original de este cambio (**"resume → preservar última pantalla"**) → **"resume → Inicio, salvo borrador de captura abierto"**
- **Relacionados**: `specs/004-cambio2-arranque-inicio/spec.md`, `specs/004-cambio2-arranque-inicio/plan.md`, Constitución (`Art. III`, `Art. IV`, `Art. VI`)

---

## 1. Contexto

La app Noova Finance restauraba la última pantalla visitada al reabrirla. Un usuario que cerraba
la app en **Metas** volvía a **Metas**, no a **Inicio (Dashboard, `/dashboard`)**, rompiendo la
expectativa de "abrir en casa". Esto ocurre en dos caminos:

1. **Cold start** (proceso muerto): el punto de entrada.
2. **Resume** (vuelta de segundo plano con el proceso vivo): el estado de navegación en memoria
   se conserva.

Hallazgos de inspección relevantes (ver `plan.md` §2):

- `lib/core/router.dart:35` ya usa `initialLocation: '/dashboard'` → el **cold start ya entra a
  Inicio**; el defecto visible proviene sobre todo del **resume** (proceso vivo) y de flujos donde
  el entry point no se fuerza.
- **No existe `restorationScopeId`** ni restauración de estado entre procesos (0 coincidencias en
  `lib/`). El problema es de **destino de entrada**, no de restauración del SO.
- La captura de transacciones converge en un único widget, `QuickAddModal`
  (`lib/features/transaction/quick_add_modal.dart`), abierto desde Inicio, Consumo, tarjetas de
  categoría y flujo de voz.

Durante el grill previo de este cambio existía una **recomendación inicial**: en *resume*,
**preservar** la última pantalla (no forzar nada) y solo forzar Inicio en *cold start*. Tras
analizar la experiencia de uso y los casos de pérdida de datos, esa recomendación se **revierte**.

## 2. Decisión

**Al volver a la app (cold start y resume) se entra siempre a Inicio (`/dashboard`), con una única
excepción: si hay un borrador de captura de transacción abierto con datos, ese borrador se
preserva y NO se navega.** Precedencia de evaluación:

**Onboarding > Bloqueo > destino (Inicio por defecto; excepción borrador solo en resume).**

Concretamente:

1. **Cold start** → Inicio (`initialLocation '/dashboard'`, conservado y blindado con test).
2. **Resume** → Inicio, **salvo** que exista un **borrador dirty** de captura → se preserva.
3. **Onboarding incompleto** → Onboarding (precede a todo).
4. **Bloqueo activo** → se muestra el bloqueo; no se navega a Inicio durante el bloqueo.
5. **Borrador vacío** (modal abierto sin datos) → **no** cuenta como borrador → Inicio (FR-008).
6. **Notificaciones v1** → Inicio, **sin deep-links** (payload ignorado).
7. **Sin `restorationScopeId`**: no se restaura pila de navegación entre procesos (confirmado).

La decisión se materializa en un **resolver puro único** (`resolveEntryDestination`) consumido por
un **observer de ciclo de vida** en la raíz (`lib/app.dart`) y por el helper de navegación
(`lib/core/app_lifecycle.dart`). El `redirect` de `router.dart` se mantiene como **guarda de
seguridad** independiente (lock/onboarding/investments) y **no** se convierte en forzador de
Inicio en cada navegación.

## 3. Alternativas consideradas

| # | Alternativa | Descripción | Por qué se descarta |
|---|-------------|-------------|---------------------|
| A | **Resume → preservar** (recomendación original) | En resume no forzar nada; el usuario continúa donde estaba | Deja la app en estados inconsistentes y es el origen del defecto percibido ("abre donde no quiero"). No cumple el objetivo "siempre Inicio". |
| B | **Forzar Inicio siempre, sin excepción** | Cold start y resume → `/dashboard` sin mirar borradores | **Pérdida de datos**: destruiría un formulario de captura a medio llenar (viola integridad/UX y Art. VI). Riesgo inaceptable. |
| C | **Restaurar última pantalla (estado actual)** | Persistir/restaurar pila de navegación | Es el defecto reportado; además requiere mecanismos de restauración (no hay `restorationScopeId`) → complejidad innecesaria (Art. IV). |
| D | **Deep-link desde notificaciones** | Que la notificación abra su pantalla destino | Fuera de alcance v1; añade routing por payload y superficie de pruebas. Se ignora el destino y se entra a Inicio. |
| ✅ | **Inicio por defecto + excepción de borrador (elegida)** | Resolver con precedencia; borrador dirty se preserva solo en resume | Cumple el objetivo sin perder datos del usuario; implementación mínima y testeable. |

## 4. Consecuencias

### Positivas
- Punto de partida **predecible**: la app siempre "abre en casa".
- **Cero pérdida** de un borrador de captura abierto con datos (FR-007/SC-003).
- Implementación **mínima**: un resolver puro + un observer raíz + instrumentación en un único
  widget (`QuickAddModal`) que cubre todos los flujos de captura.
- Sin dependencia de red (offline-first) ni de `restorationScopeId`; no se añade restauración.
- Idempotente y sin parpadeo: reanudar en Inicio no recarga.

### Negativas / costos asumidos
- **Cambio de comportamiento en resume**: el usuario que dejó la app en Metas volverá a Inicio
  (es justamente lo buscado, pero es un cambio perceptible que debe comunicarse en changelog).
- Se introduce **estado global de borrador** (contador reactivo) y un **observer de ciclo de vida**
  por primera vez en la app → nueva superficie a testear.
- **Re-bloqueo en resume no incluido**: el código actual no re-arma el bloqueo al pasar a segundo
  plano; este ADR no lo introduce (fuera de alcance / cambio de seguridad separado). US4 esc.2 se
  satisface solo cuando el bloqueo ya estaba visible o en cold start.

### Neutras
- El contenido/diseño de Inicio no cambia.
- La navegación normal entre pantallas durante el uso no cambia (el `redirect` sigue siendo solo
  guarda).

## 5. Implicaciones de implementación (resumen; detalle en `plan.md`)

- Nuevo `lib/core/app_lifecycle.dart`: `enum EntryDestination`, `resolveEntryDestination(...)`
  (puro) y `applyEntryDestination(router, dest, draftCount)` (navegación idempotente).
- Nuevo `lib/features/transaction/providers/draft_provider.dart`: `activeDraftCountProvider`
  (cuenta solo borradores *dirty*; cumple FR-008).
- `lib/app.dart`: `_NoovaAppState with WidgetsBindingObserver`; en `resumed` → resolver con
  `AppFlags.onboardingDone`, `UnlockState.pinRequired/unlocked`, `activeDraftCount`; `go` al destino
  solo si difiere de la ubicación actual.
- `lib/features/transaction/quick_add_modal.dart`: marca al primer dato, limpia en `save`/`dispose`.
- `lib/core/router.dart`: **sin cambios** de `initialLocation`/`redirect`; solo se cubre con test.
- `lib/core/services/notification_service.dart`: v1 sin deep-links (verificación).

## 6. Verificación (gates deterministas)

Criterios de aceptación medibles (de `spec.md`) verificados por:
- Unit tests del resolver y del contador de borrador (puros).
- Widget/integración: cold start→Inicio; resume→Inicio; resume+borrador→preserva; modal
  vacío→Inicio; onboarding→Onboarding; bloqueo→lock.
- `flutter analyze`=0, `flutter test` verde, `dart format --set-exit-if-changed` sin diffs.

Una decisión solo se considera cumplida cuando **todos** los tests de la matriz FR→test del
`plan.md` §6 pasan (Art. III).

## 7. Referencias

- `specs/004-cambio2-arranque-inicio/spec.md` — requisitos FR-001…FR-014, US1–US6.
- `specs/004-cambio2-arranque-inicio/plan.md` — enfoque técnico, diagramas, TDD, riesgos.
- `.specify/memory/constitution.md` — Art. III (TDD), IV (simplicidad), VI (UX).
- Código inspeccionado: `lib/core/router.dart`, `lib/app.dart`, `lib/core/app_flags.dart`,
  `lib/main.dart`, `lib/features/transaction/quick_add_modal.dart`,
  `lib/core/services/notification_service.dart`.
