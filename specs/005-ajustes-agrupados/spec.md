# Feature Specification: Ajustes agrupados (Cambio 1 de 4)

**Feature Branch**: `005-ajustes-agrupados`

**Created**: 2026-12-03

**Status**: Draft

**Input**: La pantalla **Ajustes** es hoy una lista plana y larga (DATOS · GESTIÓN · APARIENCIA · SEGURIDAD · VOZ · INVERSIONES · ACERCA DE · PELIGRO) en la que los ajustes de distinta naturaleza se mezclan sin jerarquía. El usuario quiere una **lista agrupada tipo iOS/Material**, con grupos claros y subsecciones, de modo que **toda función siga disponible pero se encuentre en ≤2 toques**, y con un grupo **Idioma** reservado para un cambio posterior.

## Alcance

Este cambio **reorganiza la presentación y la navegación** de la pantalla Ajustes en seis grupos
(**General · Apariencia · Inversiones/Portafolio · Datos y respaldos · Idioma · Acerca de**). **No**
crea funciones nuevas, **no** elimina ninguna función existente y **no** cambia el comportamiento de
los ajustes: los mismos interruptores, acciones y destinos siguen existiendo y haciendo lo mismo,
solo que reagrupados y accesibles en una jerarquía de un nivel.

- **"Ajuste" o "función"**: cada elemento accionable hoy presente en Ajustes (un interruptor, una
  acción como exportar/respaldar o un acceso a otra pantalla como Categorías o Buscar).
- **"Grupo"**: una de las seis secciones de primer nivel del nuevo Ajustes.
- **"Subsección"**: el contenido de un grupo (pantalla hija o contenido desplegable).
- **"≤2 toques"**: medición **desde la pantalla raíz de Ajustes** ya abierta — 1.º toque = abrir el
  grupo, 2.º toque = operar/abrir el ajuste dentro del grupo. Entrar a Ajustes desde la barra
  inferior no cuenta dentro de estos 2 toques (es el punto de partida).
- **"Idioma"**: grupo reservado; en este cambio puede mostrar un aviso de "Próximamente" a la espera
  del cambio que introduce el selector de idioma real.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Encontrar y usar cualquier ajuste en ≤2 toques (Priority: P1)

Como usuario, desde la pantalla Ajustes quiero llegar a cualquier ajuste existente en **como máximo
dos toques**, para no tener que recorrer una lista larga ni adivinar dónde está cada cosa.

**Why this priority**: Es el objetivo central del cambio. Sin una cota medible de toques, la
reorganización no entrega el valor de "encuentro rápido". Sin esto no hay mejora perceptible.

**Independent Test**: Abrir Ajustes y, para cada uno de los ajustes inventariados, comprobar que se
llega a él (o se opera) con 1 toque al grupo + 1 toque al ajuste.

**Acceptance Scenarios**:

1. **Given** la pantalla Ajustes abierta, **When** el usuario toca un grupo, **Then** ve el contenido
   de ese grupo (subsección) con sus ajustes.
2. **Given** el usuario está dentro de la subsección de un grupo, **When** toca un ajuste, **Then**
   la función se ejecuta o se abre su destino (interruptor que cambia, acción que se dispara o
   pantalla que se abre) — es decir, 2 toques en total desde la raíz de Ajustes.
3. **Given** cualquier ajuste del inventario actual, **When** se cuenta la ruta desde la raíz de
   Ajustes, **Then** el número de toques es siempre ≤2 (0 toques solo para información pasiva visible
   al abrir el grupo, p. ej. un indicador de estado).

---

### User Story 2 - Entender la organización por grupos (Priority: P1)

Como usuario, quiero que los ajustes estén agrupados por temas reconocibles, para saber de antemano
dónde buscar cada cosa.

**Why this priority**: La agrupación es lo que hace la pantalla comprensible. Sin jerarquía clara, la
cota de toques no sirve porque el usuario no sabría qué grupo abrir.

**Independent Test**: Abrir Ajustes y verificar que aparecen exactamente seis grupos con nombres
claros y que el contenido de cada grupo es temático y coherente.

**Acceptance Scenarios**:

1. **Given** la pantalla Ajustes, **When** se muestra, **Then** presenta exactamente los seis grupos:
   **General**, **Apariencia**, **Inversiones/Portafolio**, **Datos y respaldos**, **Idioma** y
   **Acerca de**.
2. **Given** el grupo **Datos y respaldos**, **When** se abre, **Then** contiene las acciones de
   importar/exportar (Excel, CSV, PDF), respaldar, restaurar, el estado del último respaldo y la
   acción destructiva de borrar todos los datos (separada visualmente como zona de peligro).
3. **Given** el grupo **Apariencia**, **When** se abre, **Then** contiene el control de modo oscuro.
4. **Given** el grupo **Inversiones/Portafolio**, **When** se abre, **Then** contiene "Mostrar
   Inversiones en Inicio", "Recordarme actualizar el valor de las cuotas" y el acceso al portafolio
   de inversiones.
5. **Given** el grupo **General**, **When** se abre, **Then** contiene la gestión (Categorías,
   Presupuestos, Recurrentes, Suscripciones), Buscar movimientos, Seguridad (PIN) y Voz.

---

### User Story 3 - No perder ninguna función existente (Priority: P1)

Como usuario, quiero que todos los ajustes que hoy uso sigan estando disponibles, para que la
reorganización no me quite ninguna capacidad.

**Why this priority**: Evitar regresiones es condición dura. Una reorganización que "esconde" o
elimina funciones es un fallo grave, aunque la pantalla se vea mejor.

**Independent Test**: Contrastar el inventario de funciones actuales (20 ajustes accionables) contra
las disponibles en el nuevo Ajustes; cada una debe seguir accesible con el mismo efecto.

**Acceptance Scenarios**:

1. **Given** el inventario actual de Ajustes (detallado en el plan de este cambio), **When** se
   compara con el nuevo Ajustes, **Then** el 100% de los ajustes del inventario sigue presente y
   accesible, sin excepción.
2. **Given** un interruptor (p. ej. "Modo oscuro", "Registro por voz", "Mostrar Inversiones en
   Inicio"), **When** el usuario lo cambia, **Then** su efecto y persistencia son los mismos que hoy.
3. **Given** un acceso a otra pantalla (Categorías, Presupuestos, Recurrentes, Suscripciones, Buscar,
   Inversiones, Importar), **When** el usuario lo toca, **Then** se abre la misma pantalla que hoy.
4. **Given** una acción (exportar, respaldar, restaurar, borrar datos, configurar PIN, acerca de),
   **When** el usuario la ejecuta, **Then** se comporta igual que hoy.

---

### User Story 4 - Grupo Idioma presente y reservado (Priority: P2)

Como usuario, quiero ver un lugar dedicado a "Idioma" en Ajustes, para saber que la app contempla el
cambio de idioma (aunque su control llegue en un cambio posterior).

**Why this priority**: Prepara la estructura para el cambio que introducirá el selector de idioma,
sin prometer una función que aún no existe. No bloquea el resto.

**Independent Test**: Abrir Ajustes, comprobar que existe el grupo Idioma y que, al abrirlo, muestra
un aviso claro de "Próximamente" sin romper nada.

**Acceptance Scenarios**:

1. **Given** la pantalla Ajustes, **When** se muestra, **Then** existe un grupo **Idioma**.
2. **Given** el grupo **Idioma**, **When** se abre, **Then** muestra un aviso de "Próximamente" (o
   equivalente) que indica que el selector de idioma llegará más adelante, sin ofrecer controles
   falsos.

---

### User Story 5 - Navegación consistente con retorno predecible (Priority: P2)

Como usuario, quiero que al entrar a un grupo pueda volver fácilmente al listado de Ajustes y que la
pestaña "Ajustes" siga marcada, para no perderme.

**Why this priority**: Una jerarquía sin retorno claro frustra al usuario. La consistencia con la
navegación existente es parte de la calidad de la experiencia.

**Independent Test**: Entrar a un grupo, pulsar "volver" y verificar que se regresa al listado de
Ajustes; comprobar que la pestaña "Ajustes" permanece seleccionada dentro de las subsecciones.

**Acceptance Scenarios**:

1. **Given** el usuario está dentro de la subsección de un grupo, **When** pulsa volver, **Then**
   regresa al listado raíz de Ajustes.
2. **Given** el usuario está dentro de una subsección de Ajustes, **When** observa la barra de
   navegación inferior, **Then** la pestaña "Ajustes" aparece seleccionada.

---

### Edge Cases

- **Grupo con un solo ajuste** (Apariencia → Modo oscuro): debe seguir cumpliendo ≤2 toques (abrir
  grupo + operar el interruptor).
- **Ajuste condicionado**: "Probar registro por voz" solo debe aparecer/habilitarse cuando "Registro
  por voz" está activo; "Inversiones/Portafolio" solo navega cuando "Mostrar Inversiones en Inicio"
  está activo — igual que hoy.
- **Acción destructiva** (Borrar todos los datos): debe permanecer accesible pero visualmente
  separada (zona de peligro) dentro de Datos y respaldos, con su confirmación intacta.
- **Indicador pasivo de respaldo**: el estado del último respaldo no es un ajuste accionable; basta
  con verlo al abrir Datos y respaldos (0 toques adicionales).
- **Idioma sin funcionalidad**: el grupo existe pero no debe presentar controles que no hagan nada;
  solo el aviso de "Próximamente".
- **Ajustes añadidos a futuro** (dentro de un grupo ya existente): no deben romper la cota de ≤2
  toques; el patrón de un solo nivel por grupo debe mantenerse.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La pantalla Ajustes MUST presentar exactamente seis grupos de primer nivel: **General**,
  **Apariencia**, **Inversiones/Portafolio**, **Datos y respaldos**, **Idioma** y **Acerca de**.
- **FR-002**: Cada grupo MUST ser accionable y abrir su contenido (subsección o despliegue).
- **FR-003**: Toda función/ajuste del inventario actual MUST alcanzarse en ≤2 toques desde la raíz de
  Ajustes (1 toque al grupo + 1 toque al ajuste).
- **FR-004**: Ningún ajuste del inventario actual MUST eliminarse ni quedar inaccesible ("sin pérdida
  de features"); las 20 funciones accionables inventariadas MUST seguir disponibles.
- **FR-005**: El grupo **Idioma** MUST estar presente; en este cambio puede mostrar un aviso de
  "Próximamente" a la espera del selector de idioma real.
- **FR-006**: La jerarquía dentro de cada grupo MUST ser de un solo nivel: ningún ajuste MUST requerir
  abrir una subsección anidada adicional (para garantizar ≤2 toques).
- **FR-007**: El grupo **Apariencia** MUST contener el control de modo oscuro existente.
- **FR-008**: El grupo **Inversiones/Portafolio** MUST contener "Mostrar Inversiones en Inicio",
  "Recordarme actualizar el valor de las cuotas" y el acceso al portafolio; este último MUST seguir
  condicionado a que "Mostrar Inversiones en Inicio" esté activo.
- **FR-009**: El grupo **Datos y respaldos** MUST contener importar Excel, exportar Excel, exportar
  CSV, exportar PDF, respaldar datos, restaurar datos, el indicador del último respaldo y la acción de
  borrar todos los datos (esta última separada como zona de peligro).
- **FR-010**: El grupo **General** MUST contener Categorías, Presupuestos, Recurrentes, Suscripciones,
  Buscar movimientos, Seguridad (PIN) y Voz (interruptor de registro por voz + prueba).
- **FR-011**: El estado y efecto de los interruptores MUST ser los mismos que hoy (sin regresión
  funcional): modo oscuro, registro por voz, mostrar inversiones en inicio y recordatorio de cuotas.
- **FR-012**: La navegación de retorno desde cualquier subsección MUST regresar al listado raíz de
  Ajustes.
- **FR-013**: "Probar registro por voz" MUST mostrarse/habilitarse solo cuando "Registro por voz" esté
  activo (igual que hoy).
- **FR-014**: La barra de navegación inferior MUST seguir mostrando "Ajustes" seleccionado dentro de
  las subsecciones de Ajustes.
- **FR-015**: MUST existir una **prueba de navegación automatizada** que verifique: presencia de los
  seis grupos, accesibilidad ≤2 toques de cada ajuste inventariado y ausencia de pérdida de features.

### Key Entities

- **Grupo de ajustes**: una de las seis secciones de primer nivel (nombre e ítems que contiene).
- **Ajuste/función**: elemento accionable individual (interruptor, acción o acceso a otra pantalla).
- **Subsección**: contenido de un grupo (pantalla hija o despliegue) donde residen sus ajustes.
- **Profundidad de navegación**: número de toques desde la raíz de Ajustes hasta un ajuste (cota ≤2).
- **Inventario de ajustes**: la lista de las 20 funciones accionables actuales que deben preservarse
  (se detalla en el plan de este cambio).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100% de los ajustes inventariados (20 funciones accionables) es accesible desde la
  raíz de Ajustes en ≤2 toques, verificado por la prueba de navegación automatizada.
- **SC-002**: Cero (0) ajustes perdidos: el conjunto de ajustes accesibles del nuevo Ajustes contiene
  íntegramente el inventario actual.
- **SC-003**: La pantalla Ajustes muestra exactamente 6 grupos con los nombres especificados en
  FR-001 (verificado por prueba automatizada).
- **SC-004**: El grupo **Idioma** existe y muestra el aviso de "Próximamente" (verificado por prueba).
- **SC-005**: La prueba de navegación automatizada pasa para los seis grupos y para cada ajuste del
  inventario.
- **SC-006**: Cero regresiones: los interruptores y accesos existentes mantienen su comportamiento y
  la suite de pruebas existente del proyecto sigue en verde.

## Assumptions

- La medición de "≤2 toques" parte de la **pantalla raíz de Ajustes** ya abierta (entrar a Ajustes
  desde la barra inferior no se cuenta dentro de los 2 toques).
- El grupo **General** absorbe los ajustes que no encajan temáticamente en los otros cinco grupos
  (gestión, búsqueda, seguridad y voz), organizados internamente con rótulos visuales no accionables
  que no añaden toques.
- La acción destructiva "Borrar todos los datos" se ubica en **Datos y respaldos** como zona de
  peligro por ser una operación sobre datos.
- "Buscar movimientos" es una navegación/utilitario y se ubica en **General** (no es una operación de
  respaldo/exportación).
- El grupo **Idioma** existe como estructura reservada; su control real se entrega en un cambio
  posterior y este cambio no debe ofrecer un selector funcional prematuro.
- El comportamiento debe funcionar completamente offline (no introduce dependencias de red).

## Out of Scope

- Introducir el selector de idioma funcional (solo se reserva el grupo; el interruptor real llega en
  el Cambio 4).
- Añadir, eliminar o modificar la lógica de negocio de cualquier ajuste existente.
- Cambiar el tema, los colores o el diseño visual más allá de la agrupación y jerarquía pedidas.
- Montar funciones latentes que hoy no están expuestas en Ajustes (p. ej. el recordatorio diario que
  existe como componente pero no está en pantalla); si se desea, es un cambio aparte.
- Cambios en la barra de navegación inferior más allá de mantener "Ajustes" seleccionado.

## Clarifications

No hay ambigüedades pendientes: el conjunto de grupos, la cota de toques, la conservación de funciones
y el carácter reservado del grupo Idioma quedan fijados en los requisitos anteriores. No se marcan
`[NEEDS CLARIFICATION]`.
