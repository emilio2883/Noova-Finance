# Feature Specification: Arranque siempre en Inicio

**Feature Branch**: `004-cambio2-arranque-inicio`

**Created**: 2026-12-03

**Status**: Draft

**Input**: Al reabrir la app, se muestra la última pantalla visitada (p. ej. Metas) en lugar de Inicio. El usuario quiere que la app abra siempre en Inicio, salvo casos acotados (onboarding incompleto y borrador de captura en curso).

## Alcance

Este cambio define **a qué pantalla entra la app** al arrancar en frío y al volver del segundo plano. **No** redefine qué muestra Inicio ni cómo se navega entre pantallas durante el uso normal; solo corrige el punto de entrada.

- "Inicio" = la pantalla de **Dashboard** ya existente (identificada como ruta `/dashboard`). No se crea una pantalla nueva.
- "Cold start" = la app se abre cuando su proceso **no estaba vivo** (arranque desde cero / proceso terminado).
- "Resume" = la app estaba en segundo plano y **vuelve a primer plano sin reinicio** del proceso.
- "Bloqueo activo" = el usuario tiene configurado PIN y/o biometría.
- "Borrador de captura" = un formulario o modal de captura de transacción (ingreso/gasto) abierto con **al menos un dato introducido y no guardado**.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Abrir la app siempre en Inicio (cold start) (Priority: P1)

Como usuario, al abrir la app desde cero quiero caer siempre en Inicio (Dashboard), sin importar en qué pantalla estaba la última vez, para tener un punto de partida predecible.

**Why this priority**: Es el defecto reportado y el núcleo de este cambio. Hoy la app restaura la última pantalla (p. ej. Metas), lo que rompe la expectativa de "abrir en casa". Sin esto, no hay valor entregado.

**Independent Test**: Cerrar la app por completo estando en una pantalla distinta de Inicio (p. ej. Metas), reabrirla y verificar que se muestra Inicio (Dashboard). Repetible para cualquier pantalla de origen.

**Acceptance Scenarios**:

1. **Given** el onboarding está completo, no hay bloqueo activo y la última pantalla visitada fue "Metas", **When** se hace un cold start, **Then** la app se abre en Inicio (Dashboard) y NO en Metas.
2. **Given** el onboarding está completo y no hay bloqueo activo, **When** se hace un cold start desde cualquier pantalla de la app (Ajustes, Quincena, Presupuestos, etc.), **Then** la app se abre siempre en Inicio.
3. **Given** un cold start, **When** se completa el primer render, **Then** no se muestra de forma transitoria ni persistente la última pantalla visitada.

---

### User Story 2 - Volver del segundo plano a Inicio (resume) (Priority: P1)

Como usuario, cuando vuelvo a la app tras haberla dejado en segundo plano, quiero entrar a Inicio, salvo que esté a mitad de capturar algo.

**Why this priority**: El segundo escenario de fuga identificado; deja a la app en un estado consistente cada vez que el usuario regresa a ella.

**Independent Test**: Con la app en segundo plano estando en una pantalla distinta de Inicio y sin borrador abierto, traerla a primer plano y verificar que muestra Inicio.

**Acceptance Scenarios**:

1. **Given** el onboarding está completo, no hay bloqueo activo, no hay borrador de captura abierto y la pantalla visible es "Metas", **When** la app vuelve del segundo plano (resume), **Then** la app navega a Inicio (Dashboard).
2. **Given** la app está en segundo plano en "Quincena" sin borrador abierto y sin bloqueo, **When** se reanuda, **Then** la app navega a Inicio.
3. **Given** la app ya está en Inicio al reanudarse, **When** se reanuda, **Then** permanece en Inicio sin parpadeos ni recargas visibles indebidas.

---

### User Story 3 - No perder un borrador de captura al reanudar (Priority: P1)

Como usuario, si estaba capturando una transacción y salgo un momento de la app, al volver quiero encontrar mi formulario tal como lo dejé, para no perder lo que estaba escribiendo.

**Why this priority**: Excepción explícita acordada. Un cambio de "resume → Inicio" no debe provocar pérdida de datos del usuario; la integridad del borrador es un requisito duro.

**Independent Test**: Abrir el modal de captura de transacción, introducir un monto parcialmente, mandar la app a segundo plano, reanudarla y verificar que el formulario sigue abierto con el mismo contenido.

**Acceptance Scenarios**:

1. **Given** hay un modal de captura de transacción abierto con al menos un dato introducido (borrador) y no guardado, **When** la app vuelve del segundo plano, **Then** el modal permanece abierto en la misma pantalla con todos los datos del borrador intactos y NO se navega a Inicio.
2. **Given** hay un borrador de captura abierto con datos, **When** el usuario reanuda la app y luego guarda o descarta el borrador por su cuenta, **Then** el borrador se resuelve con la acción del usuario (no por el sistema).
3. **Given** hay un modal de captura abierto pero **sin ningún dato introducido** (vacío), **When** la app vuelve del segundo plano, **Then** no se considera borrador y la app navega a Inicio.

---

### User Story 4 - Desbloqueo con PIN/biometría lleva a Inicio (Priority: P2)

Como usuario con PIN/biometría configurado, al abrir o reanudar la app quiero ver el bloqueo y, al desbloquear, entrar a Inicio.

**Why this priority**: Preserva la seguridad existente y la integra con el nuevo punto de entrada. Depende de que el arranque en Inicio ya funcione.

**Independent Test**: Con bloqueo activo, cerrar/abrir la app (o reanudar) y verificar que aparece la pantalla de bloqueo; al autenticarse, se muestra Inicio.

**Acceptance Scenarios**:

1. **Given** el onboarding está completo, hay bloqueo activo y la app hace cold start, **When** el usuario desbloquea correctamente, **Then** la app muestra Inicio (Dashboard).
2. **Given** hay bloqueo activo y la app vuelve del segundo plano (sin borrador abierto), **When** el usuario desbloquea correctamente, **Then** la app muestra Inicio.
3. **Given** se muestra la pantalla de bloqueo, **When** el usuario introduce credenciales incorrectas o cancela, **Then** la app permanece bloqueada y NO muestra Inicio ni ninguna otra pantalla de la app.
4. **Given** ya está visible la pantalla de bloqueo, **When** la app se reanuda, **Then** no se dispara ninguna navegación; tras desbloqueo lleva a Inicio.

---

### User Story 5 - Onboarding incompleto va a Onboarding (Priority: P2)

Como usuario nuevo que aún no completó la configuración inicial, al abrir la app quiero ser llevado a Onboarding hasta terminarlo, no a Inicio.

**Why this priority**: Evita que un usuario sin configuración aterrice en un Inicio vacío o inconsistente. Tiene precedencia sobre las demás reglas.

**Independent Test**: Con una instalación sin onboarding completado, abrir la app y verificar que aparece Onboarding; completarlo y verificar que luego abre en Inicio.

**Acceptance Scenarios**:

1. **Given** el onboarding NO está completo, **When** se hace un cold start, **Then** la app muestra Onboarding y NO Inicio.
2. **Given** el onboarding NO está completo y la app vuelve del segundo plano, **When** se reanuda, **Then** la app permanece en Onboarding y NO navega a Inicio.
3. **Given** el onboarding NO está completo, **When** el usuario completa Onboarding, **Then** a partir de ese momento y en arranques posteriores la app abre en Inicio.

---

### User Story 6 - Abrir desde una notificación/recordatorio (Priority: P3)

Como usuario, al tocar una notificación o recordatorio que abre la app, quiero que la app entre a Inicio (en v1 no hay navegación profunda a pantallas concretas).

**Why this priority**: Cierra un camino de entrada más para garantizar "siempre Inicio". Bajo impacto y sin soporte de deep-links en v1.

**Independent Test**: Con la app cerrada, tocar una notificación/recordatorio que la abra y verificar que se muestra Inicio (tras bloqueo si aplica).

**Acceptance Scenarios**:

1. **Given** el onboarding está completo y no hay bloqueo activo, **When** el usuario abre la app tocando una notificación/recordatorio, **Then** la app muestra Inicio (Dashboard).
2. **Given** hay bloqueo activo, **When** el usuario abre la app desde una notificación, **Then** primero se muestra el bloqueo y, tras desbloquear, se muestra Inicio.
3. **Given** una notificación/recordatorio que incluye un destino o enlace a una pantalla concreta, **When** el usuario la toca en v1, **Then** el destino se ignora y la app entra a Inicio.

---

### Edge Cases

- **Cold start con onboarding completo y bloqueo activo**: se muestra bloqueo; tras desbloqueo, Inicio (no la última pantalla).
- **Resume con borrador abierto y bloqueo activo a la vez**: primero se exige el desbloqueo (seguridad); tras desbloquear, se regresa al borrador intacto, no a Inicio. La excepción de borrador rige el destino final; el bloqueo es un paso previo obligatorio.
- **Resume estando el bloqueo visible**: no se dispara navegación; al desbloquear se va a Inicio (o al borrador, si lo hubiera).
- **Modal de captura abierto pero vacío** (sin datos): no cuenta como borrador → resume lleva a Inicio.
- **Borrador abierto pero ya guardado/descartado justo antes de reanudar**: no hay borrador pendiente → se aplica la regla normal (Inicio).
- **Onboarding incompleto y bloqueo configurado simultáneamente**: prevalece Onboarding; no se entra a Inicio ni se exige desbloqueo de la app principal.
- **Reanudar cuando ya se está en Inicio**: permanece en Inicio sin recarga visible.
- **Múltiples resumes seguidos**: el comportamiento es idempotente; el resultado es siempre Inicio (o el borrador si existe en ese momento).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: En un cold start con onboarding completo y sin bloqueo activo, el sistema MUST abrir en Inicio (Dashboard).
- **FR-002**: Inicio MUST corresponder a la pantalla de Dashboard existente (ruta `/dashboard`); NO se crea una pantalla nueva.
- **FR-003**: El sistema MUST NOT restaurar ni mostrar la última pantalla visitada tras un cold start.
- **FR-004**: En un cold start con onboarding incompleto, el sistema MUST mostrar Onboarding, no Inicio.
- **FR-005**: En un cold start con bloqueo activo, el sistema MUST mostrar el bloqueo y, tras un desbloqueo exitoso, llevar a Inicio.
- **FR-006**: Al volver del segundo plano (resume) con onboarding completo, sin bloqueo y sin borrador, el sistema MUST navegar a Inicio.
- **FR-007**: Al reanudar con un borrador de captura abierto con datos, el sistema MUST preservar la pantalla y el contenido del borrador y MUST NOT navegar a Inicio.
- **FR-008**: Un modal de captura abierto pero sin datos introducidos MUST NOT considerarse borrador; en ese caso aplica la regla normal (Inicio).
- **FR-009**: Al reanudar con bloqueo activo, el sistema MUST mostrar el bloqueo antes de cualquier navegación; tras desbloqueo exitoso MUST ir a Inicio, salvo que exista un borrador abierto, en cuyo caso MUST regresar al borrador intacto.
- **FR-010**: Al reanudar con onboarding incompleto, el sistema MUST permanecer en Onboarding.
- **FR-011**: Al abrir la app desde una notificación o recordatorio, el sistema MUST forzar Inicio (respetando los pasos de onboarding y bloqueo previos).
- **FR-012**: En v1, el sistema MUST ignorar cualquier destino/enlace profundo incluido en una notificación y entrar a Inicio.
- **FR-013**: La excepción de borrador MUST aplicarse únicamente a reanudaciones con la app viva (resume); en cold start no hay borrador vivo y aplica Inicio.
- **FR-014**: Las reglas de entrada MUST ser deterministas e idempotentes: repetir el mismo arranque/resume produce el mismo destino.

### Key Entities

- **Destino de entrada**: pantalla a mostrar tras evaluar arranque/reanudación. Valores: `Inicio`, `Onboarding`, `Bloqueo` (estado intermedio) y `BorradorDeCaptura` (excepción de resume).
- **Estado de borrador de captura**: indica si existe un formulario/modal de captura abierto con datos sin guardar en el momento del resume.
- **Estado de sesión del usuario**: onboarding completado / pendiente, y bloqueo configurado / no configurado.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: En el 100% de los casos de cold start con onboarding completo y sin bloqueo, la app abre en Inicio (verificado por pruebas automatizadas de cada pantalla de origen: Metas, Quincena, Ajustes, Presupuestos, etc.).
- **SC-002**: Cero (0) casos en los que reabrir la app muestre una pantalla distinta de Inicio bajo las condiciones de FR-001 (medido en la suite de pruebas de arranque).
- **SC-003**: En el 100% de los reanudaciones con borrador abierto con datos, el contenido del borrador se conserva íntegro (0 pérdidas de datos del borrador en la suite de pruebas).
- **SC-004**: El 100% de los escenarios de aceptación de este documento pasan en la suite de pruebas de integración correspondiente.
- **SC-005**: Después del lanzamiento, las quejas de "la app abre en la pantalla equivocada" quedan en 0 durante las 2 primeras semanas de uso.

## Assumptions

- El usuario ya cuenta con un único punto de "Inicio" estable (Dashboard), y este cambio no altera su contenido ni sus funcionalidades.
- El onboarding antecede a la configuración de PIN/biometría; por tanto, un onboarding incompleto no coexiste con bloqueo ya establecido en la app principal.
- "Borrador" se define operacionalmente como la existencia de al menos un dato introducido y no guardado en un formulario/modal de captura; un modal vacío no es borrador.
- Se mantiene la seguridad existente: cuando hay bloqueo configurado, este se exige siempre en cold start y resume, con independencia de la excepción de borrador.
- v1 no soporta deep-links ni navegación profunda desde notificaciones; el destino de una notificación es siempre Inicio.
- El comportamiento debe funcionar completamente offline (no introduce dependencias de red).

## Out of Scope

- Navegación profunda (deep-links) a pantallas concretas desde notificaciones/recordatorios.
- Cambios en el contenido o diseño de Inicio/Dashboard.
- Restauración selectiva de estado de navegación entre procesos.
- Persistencia de borradores a través de un cold start real (proceso muerto): en ese caso el borrador no sobrevive y aplica Inicio.

## Clarifications

No hay ambigüedades pendientes: todas las decisiones fueron cerradas en el grill previo y están reflejadas como requisitos arriba. No se marcan `[NEEDS CLARIFICATION]`.
