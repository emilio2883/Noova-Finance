# Feature Specification: Re-bloqueo de PIN al volver del segundo plano

**Feature Branch**: `009-relock-pin-resume`

**Created**: 2026-12-04

**Status**: Draft

**Input**: Con PIN configurado, al volver del segundo plano la app **no** vuelve a exigir desbloqueo: `UnlockState.unlocked` permanece `true` durante toda la sesión, de modo que cualquiera que retome el dispositivo ve el contenido sin PIN. Hoy el PIN solo se pide en *cold start*. Este cambio cierra esa fuga de seguridad (referida como deuda en ADR-004 §D9 y en `specs/004-.../plan.md` §9, pregunta abierta 1).

## Alcance

Este cambio define **cuándo y cómo se re-exige el desbloqueo** al volver del segundo plano, y la **precedencia entre seguridad y borrador** durante ese retorno. **No** re-define la pantalla de bloqueo (PIN/biometría) ni el arranque en Inicio del Cambio 2; los reutiliza.

Términos operativos:

- **Segundo plano (background)**: la app deja de estar visible y el sistema la suspende; en Flutter corresponde a la transición a `AppLifecycleState.paused` (con `hidden` como estado intermedio en algunas plataformas). **No** incluye `inactive`.
- **Transitorio / `inactive`**: estado breve en que la app aún está visible pero pierde foco (diálogo del sistema, centro de notificaciones, selector de apps, permiso, llamada entrante superpuesta). **No** debe provocar re-bloqueo.
- **Resume**: la app vuelve a primer plano **sin reinicio** del proceso (`paused`→`resumed`).
- **Re-bloqueo**: volver a exigir el desbloqueo (PIN y/o biometría) antes de mostrar contenido tras un *resume*.
- **Grace period**: ventana opcional durante la cual un retorno rápido **no** re-bloquea (por defecto **0 s** ⇒ re-bloqueo inmediato; ver ADR-009).
- **PIN configurado**: `UnlockState.pinRequired == true` (derivado de `AppSettings.pinHash` no vacío en `main.dart`).
- **Borrador de captura**: formulario/modal de captura de transacción abierto con ≥1 dato introducido y no guardado (definición heredada del Cambio 2).

## Relación con el Cambio 2 (spec 004 / ADR-004)

El Cambio 2 fijó **"resume → Inicio salvo borrador *dirty*"** y **excluyó explícitamente** el re-bloqueo (ADR-004 §D9). Este cambio es el **seguimiento de seguridad** de esa deuda. Además **refina/supersede** un caso borde de spec 004 (edge case "Resume con borrador abierto y bloqueo activo": allí, tras desbloquear se regresaba al borrador intacto). A partir de ADR-009 rige **SEGURIDAD > borrador**: con PIN, el resume va a `/lock` y, **tras desbloquear, se va a Inicio**, sin preservar visible el borrador. Ver ADR-009 §2 y §4.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Con PIN, volver del segundo plano exige desbloqueo (Priority: P1)

Como usuario con PIN configurado, al retomar la app tras dejarla en segundo plano quiero que se me exija el PIN antes de mostrar cualquier contenido, para que nadie que tome mi dispositivo vea mis finanzas.

**Why this priority**: Es el defecto de seguridad que motiva el cambio. Sin esto no hay valor entregado: hoy el contenido queda expuesto durante toda la sesión tras el primer unlock.

**Independent Test**: Con PIN configurado y la app desbloqueada en una pantalla cualquiera (p. ej. Inicio o Metas), mandarla a segundo plano (`paused`) y traerla a primer plano (`resumed`); verificar que aparece `/lock` y que **no** se ve contenido ni por un frame.

**Acceptance Scenarios**:

1. **Given** hay PIN configurado y la app está desbloqueada (`unlocked=true`) en Inicio, **When** la app pasa a segundo plano y vuelve (`paused`→`resumed`), **Then** se muestra `/lock` antes de cualquier contenido.
2. **Given** hay PIN configurado y la app está desbloqueada en "Metas" (`/goals`), **When** vuelve del segundo plano, **Then** se muestra `/lock` y NO "Metas".
3. **Given** hay PIN configurado y la app vuelve del segundo plano, **When** el usuario introduce un PIN incorrecto, **Then** permanece en `/lock` y no se muestra contenido.
4. **Given** hay PIN configurado y la app vuelve del segundo plano, **When** el usuario introduce el PIN correcto, **Then** la app navega a Inicio (`/dashboard`).

---

### User Story 2 - Sin PIN, el resume mantiene el comportamiento del Cambio 2 (Priority: P1)

Como usuario sin PIN, al volver del segundo plano quiero el comportamiento ya acordado: entrar a Inicio, salvo que esté a mitad de una captura con datos.

**Why this priority**: Garantía de no-regresión. El cambio no debe alterar a los usuarios sin bloqueo.

**Independent Test**: Sin PIN, con la app en segundo plano en una pantalla distinta de Inicio y sin borrador, reanudar → Inicio. Con borrador *dirty* → se preserva. (Suite del Cambio 2 debe seguir verde.)

**Acceptance Scenarios**:

1. **Given** no hay PIN configurado y no hay borrador, **When** la app vuelve del segundo plano desde "Metas", **Then** navega a Inicio (`/dashboard`).
2. **Given** no hay PIN configurado y hay un borrador *dirty* abierto, **When** la app vuelve del segundo plano, **Then** el borrador se preserva y NO se navega.
3. **Given** no hay PIN configurado y hay un modal de captura **vacío**, **When** la app vuelve del segundo plano, **Then** se descarta el modal vacío y se va a Inicio (FR-008 del Cambio 2).

---

### User Story 3 - No re-bloquear por transiciones transitorias ni en cold start (Priority: P1)

Como usuario, no quiero que la app me pida el PIN por abrir un diálogo del sistema, el centro de notificaciones o el selector de apps; y al abrir la app desde cero el bloqueo debe seguir funcionando como hoy.

**Why this priority**: Evita fricción indebida (falsos positivos) y protege la ruta de *cold start* ya existente.

**Independent Test**: Con PIN y app desbloqueada, provocar `inactive`→`resumed` (sin `paused`) → **no** re-bloquea. Abrir la app en frío con PIN → sigue mostrando `/lock` como hoy.

**Acceptance Scenarios**:

1. **Given** hay PIN y la app está desbloqueada, **When** ocurre una transición `inactive`→`resumed` (diálogo/aviso transitorio, sin `paused`), **Then** NO se re-bloquea y el contenido permanece.
2. **Given** hay PIN, **When** se hace un cold start (proceso muerto), **Then** se muestra `/lock` antes del primer unlock (sin cambios respecto a hoy).
3. **Given** el re-bloqueo está activo y ya estamos en `/lock`, **When** la app se reanuda de nuevo, **Then** no hay navegación adicional (idempotente).

---

### User Story 4 - Precedencia SEGURIDAD > borrador (Priority: P1)

Como responsable de seguridad, con PIN configurado el borrador **nunca** debe quedar visible sin desbloquear; la excepción de borrador del Cambio 2 solo aplica cuando no hay re-bloqueo.

**Why this priority**: Regla de precedencia central del cambio; evita que el contenido del borrador se filtre en la pantalla de bloqueo o antes de ella.

**Independent Test**: Con PIN, abrir un borrador *dirty*, pasar a segundo plano y reanudar → se muestra `/lock`, el borrador NO es visible; tras desbloquear → Inicio (no el borrador).

**Acceptance Scenarios**:

1. **Given** hay PIN y un borrador *dirty* abierto, **When** la app vuelve del segundo plano, **Then** se muestra `/lock` y el borrador NO es visible ni se restaura.
2. **Given** hay PIN y un borrador *dirty*, **When** el usuario desbloquea tras el resume, **Then** la app va a Inicio (`/dashboard`), no al borrador.
3. **Given** no hay PIN y un borrador *dirty*, **When** la app vuelve del segundo plano, **Then** el borrador se preserva (la excepción del Cambio 2 sí aplica).

---

### User Story 5 - Desbloqueo biométrico en la pantalla de bloqueo (Priority: P2)

Como usuario con biometría habilitada, al re-bloquear quiero poder desbloquear con huella/rostro en lugar de teclear el PIN.

**Why this priority**: Mejora de UX sobre la misma pantalla de bloqueo; condicionada a que la biometría esté habilitada. No bloquea el núcleo de seguridad (el PIN es siempre el respaldo).

**Independent Test**: Con `biometricEnabled=true`, al mostrar `/lock` ofrecer desbloqueo biométrico; un desbloqueo biométrico exitoso lleva a Inicio. Con `biometricEnabled=false`, `/lock` solo ofrece PIN.

**Acceptance Scenarios**:

1. **Given** `biometricEnabled=true` y la app re-bloquea, **When** el usuario se autentica biométricamente con éxito, **Then** invoca el mismo `onUnlocked` y navega a Inicio.
2. **Given** `biometricEnabled=true` y la biometría falla o se cancela, **When** el usuario continúa, **Then** permanece en `/lock` y puede usar el PIN.
3. **Given** `biometricEnabled=false`, **When** se muestra `/lock`, **Then** NO se ofrece biometría y solo se acepta PIN.

---

### Edge Cases

- **PIN + borrador + resume simultáneos**: prevalece seguridad; se muestra `/lock`; el borrador no se preserva visible; tras unlock → Inicio (supersede el edge case de spec 004).
- **Resume estando ya en `/lock`**: no se dispara navegación adicional (idempotente); al desbloquear → Inicio.
- **`inactive` repetido sin `paused`** (peek al selector de apps, notificación): no re-bloquea.
- **`paused` de muy corta duración** con grace=0: re-bloquea igualmente (política de seguridad por defecto).
- **Cold start con PIN**: `/lock` antes del primer unlock; el re-bloqueo no altera este camino.
- **Múltiples pause→resume seguidos**: resultado determinista; siempre se resuelve igual para el mismo estado.
- **Modal de captura vacío + PIN**: se descarta; `/lock` primero; tras unlock → Inicio.
- **PIN deshabilitado en caliente mientras la app está abierta**: `pinRequired` se cachea al arrancar; el cambio no re-lee settings en cada resume (ver Assumptions/supuestos). Tras quitar el PIN, el próximo cold start deja de bloquear.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Con PIN configurado (`pinRequired == true`), cuando la app vuelve del **segundo plano** (`paused`→`resumed`), el sistema MUST re-exigir el desbloqueo mostrando `/lock` antes de exponer cualquier contenido.
- **FR-002**: El disparo MUST ser la transición **`paused`→`resumed`**. El sistema MUST NOT re-bloquear por transiciones `inactive`→`resumed` (diálogos/avisos transitorios) ni por `detached`.
- **FR-003**: El sistema MUST aplicar un **grace period** configurable con DEFAULT **0 s** (re-bloqueo inmediato). Si el grace period se configura > 0 s, un retorno dentro del umbral MUST NOT re-bloquear; fuera del umbral, MUST re-bloquear.
- **FR-004**: Tras un desbloqueo exitoso desde el re-bloqueo, el sistema MUST navegar a **Inicio** (`/dashboard`).
- **FR-005**: Con PIN, durante un resume el sistema MUST NOT mostrar el contenido ni el **borrador** de captura antes de desbloquear (precedencia **SEGURIDAD > borrador**).
- **FR-006**: Sin PIN configurado, el resume MUST conservar exactamente el comportamiento del Cambio 2: `resume → Inicio`, salvo borrador *dirty* → preservar; modal vacío → descartar y `→ Inicio`.
- **FR-007**: En **cold start** con PIN, el sistema MUST seguir mostrando `/lock` antes del primer unlock. El re-bloqueo MUST NOT alterar ni adelantar este camino (ya garantizado por `unlocked=false` inicial en `main.dart`/`UnlockState`).
- **FR-008**: Si `biometricEnabled == true`, `/lock` MUST ofrecer desbloqueo biométrico; un desbloqueo biométrico exitoso MUST invocar el mismo callback `onUnlocked` que el PIN (→ Inicio). Si es `false`, `/lock` MUST NOT ofrecer biometría.
- **FR-009**: Reanudar estando ya en `/lock` MUST ser **idempotente**: no se dispara navegación adicional.
- **FR-010**: El re-bloqueo MUST **reutilizar** `resolveEntryDestination` (destino `lock` cuando `lockRequired && !unlocked`) y el coordinador `onAppLifecycleChanged` existentes; MUST NOT duplicar la lógica de precedencia ni crear un segundo resolver.
- **FR-011**: El estado `UnlockState.unlocked` MUST re-armarse a `false` **solo** cuando FR-001..FR-003 lo determinen. MUST NOT re-armarse en cold start antes del primer unlock ni por transiciones `inactive`.
- **FR-012**: La decisión de disparo/grace MUST implementarse como **función pura y testeable** (sin dependencia de UI ni de plataforma).
- **FR-013**: Pause→resume repetidos MUST ser deterministas e idempotentes: el mismo estado de entrada produce el mismo destino.
- **FR-014**: Cuando el re-bloqueo con PIN descarta un borrador, el descarte MUST ocurrir **sin exponer** el contenido del borrador en ningún frame.

### Key Entities

- **Estado de sesión de bloqueo** (`UnlockState`): `pinRequired` (cacheado al arrancar) y `unlocked` (de sesión; se re-arma a `false` en re-bloqueo).
- **Transición de ciclo de vida**: par (`paused`/`inactive`/`resumed`) que dispara o no el re-bloqueo.
- **Política de re-bloqueo**: umbral de grace period + regla de precedencia SEGURIDAD > borrador.
- **Borrador de captura**: contador de borradores *dirty* (heredado del Cambio 2).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: En el **100%** de los casos con PIN, un `paused`→`resumed` desde cualquier pantalla termina en `/lock` (suite automatizada), con **0** frames que expongan contenido.
- **SC-002**: El **100%** de los desbloqueos exitosos desde el re-bloqueo terminan en `/dashboard`.
- **SC-003**: **0 regresiones** sin PIN: la suite del Cambio 2 (resume→Inicio, borrador→preserva, modal vacío→Inicio) permanece verde.
- **SC-004**: **0 falsos positivos**: transiciones `inactive`→`resumed` no disparan re-bloqueo en la suite de ciclo de vida.
- **SC-005**: El **100%** de los escenarios de aceptación de este documento pasan en la suite de integración correspondiente, incluyendo casos con y sin PIN, con y sin grace, y unlock→Inicio.
- **SC-006**: Reanudar estando ya en `/lock`, o múltiples resumes, producen un destino idempotente (0 navegaciones espurias medibles en test).

## Assumptions

- `UnlockState.pinRequired` se cachea al arrancar (`main.dart:37`) y no cambia durante la sesión; el re-bloqueo no relee settings en cada resume. Quitar el PIN en caliente surte efecto en el siguiente cold start.
- La app objetivo es móvil (APK Android vía Obtainium); en Android el paso a segundo plano emite `paused`. `hidden` se considera equivalente en plataformas que lo emiten antes de `paused`.
- La pantalla de bloqueo (`LockScreen`) y su flujo PIN (3 intentos → cooldown 30 s) se reutilizan sin rediseño.
- El borrador es estado en memoria del modal de captura; al navegar a `/lock` se descarta (no persistido), lo que es aceptable bajo SEGURIDAD > borrador.
- El comportamiento debe funcionar **offline** (no introduce dependencias de red).

## Out of Scope

- Activar/mostrar la UI de habilitación de biometría (hoy `biometricEnabled` siempre es `false`; ver plan §2). Este cambio cablea el punto de extensión, no la pantalla de activación.
- Endurecer el almacenamiento del PIN (hoy se guarda en claro en `AppSettings.pinHash`; ver riesgo residual en ADR-009). Cambio de seguridad separado.
- Capturar/oscurecer la miniatura del app-switcher (`FLAG_SECURE` / snapshot privacy). Cambio de plataforma separado.
- Cifrado de datos en reposo (Isar); el bloqueo es una barrera de UI, no de cifrado.
- Cambios en keystore, CI, Obtainium o pipeline de release.
- Rediseño visual de `/lock` o del dashboard.

## Clarifications

Decisiones cerradas en esta especificación y en ADR-009: (a) disparo `paused`→`resumed`, ignorando `inactive`; (b) grace period por defecto **0 s** (inmediato) con constante configurable; (c) **SEGURIDAD > borrador** (con PIN, resume→`/lock`, y tras unlock→Inicio; el borrador no se preserva visible). No se marcan `[NEEDS CLARIFICATION]`.
