# Feature Specification: Idioma ES/EN — selector real + infraestructura i18n (Cambio 4 de 4)

**Feature Branch**: `006-idioma-es-en`

**Created**: 2026-12-03

**Status**: Draft

**Input**: Tras el **Cambio 1** la pantalla **Ajustes** ya tiene un grupo **Idioma** (ruta
`/settings/idioma`) que hoy es solo un aviso de *"Próximamente"*. Este cambio entrega (a) el **switch
de idioma real** —**Auto (seguir el sistema) · Español · English**, con **default Español**— que
**aplica y persiste**, y (b) la **infraestructura i18n real** (ARB + `flutter_localizations`/`intl`)
externalizando los strings de un **conjunto acotado de pantallas CORE**. El resto de las pantallas se
externaliza en un **spec aparte (fase b)**.

> Este documento es **solo especificación** (el *qué* y el *porqué*). No contiene decisiones técnicas
> de implementación (stack, archivos, wiring) — eso vive en `plan.md` y en `adr/ADR-006-*.md`. Esta
> tarea (C4-T1) **no toca `lib/`**, **no crea rama** y **no** toca keystore/CI/Obtainium.

## Alcance

Este cambio **introduce el cambio de idioma de la aplicación** de forma real y **prepara la capa de
internacionalización** sobre un subconjunto **explícitamente acotado** de la interfaz. Lo hace en dos
fases, y **solo la fase (a) forma parte de este cambio**:

- **Fase (a) — en este cambio**: infraestructura i18n (catálogos es/en) + el **selector de idioma** en
  Ajustes + la **externalización de strings** de un conjunto CORE de pantallas (ver §"Alcance de la
  fase (a)").
- **Fase (b) — fuera de este cambio (spec aparte)**: externalización del **resto** de pantallas y
  textos (ver §"Fase (b) — pendiente").

**No** se añaden idiomas distintos de Español/English. **No** se implementa RTL (es/en son LTR). **No**
se cambia ninguna lógica de negocio, cálculo monetario ni persistencia existente salvo el **nuevo
campo de preferencia de idioma** en `AppSettings` (aditivo y compatible).

### Glosario

- **Modo de idioma**: la preferencia persistida del usuario; uno de **Auto**, **Español** o **English**.
- **Auto (seguir el sistema)**: el idioma efectivo se deriva del idioma del sistema operativo; si el
  sistema no está en un idioma soportado, se usa **Español** como respaldo.
- **Idioma efectivo (locale efectivo)**: el `Locale` con el que la app pinta su interfaz en un momento
  dado (`es` o `en`), resultado de resolver el modo de idioma contra el idioma del sistema.
- **Idioma del sistema**: el/los locale(s) que expone el sistema operativo (`PlatformDispatcher.locale`).
- **Pantalla cubierta (fase a)**: cada archivo/pantalla enumerado en §"Alcance de la fase (a)" cuyos
  textos visibles deben provenir del catálogo de traducciones, sin literales hardcodeados.
- **String externalizado**: texto visible que se obtiene del catálogo (ARB) según el idioma, en lugar
  de estar escrito literalmente en el código.
- **Catálogo/ARB**: archivo de traducciones por idioma (`app_es.arb`, `app_en.arb`).
- **LTR / RTL**: dirección de escritura (izquierda→derecha / derecha→izquierda). Español e inglés son
  LTR.

## Alcance de la fase (a) — pantallas cubiertas (DEFINICIÓN PRECISA)

La fase (a) cubre **exactamente** los siguientes archivos/pantallas. **Ningún otro archivo** de la app
se externaliza en este cambio. Esta lista es **cerrada** y es la referencia para el criterio
"sin strings hardcodeados" (FR-007 / SC-005):

| # | Pantalla / superficie | Archivo | Qué se externaliza |
|---|-----------------------|---------|--------------------|
| 1 | **Barra de navegación inferior** | `lib/shared/widgets/main_nav_bar.dart` | Etiquetas de las 5 pestañas (Consumo · Presupuestos · Inicio · Metas · Ajustes) y sus etiquetas de accesibilidad (Semantics). |
| 2 | **Ajustes — hub** | `lib/features/settings/settings_screen.dart` | Título "Ajustes"; los **6 títulos** de grupo y sus **6 subtítulos** (General · Apariencia · Inversiones/Portafolio · Datos y respaldos · Idioma · Acerca de). |
| 3 | **Ajustes — Idioma** | `lib/features/settings/screens/settings_language_screen.dart` | Título "Idioma"; texto explicativo; las 3 opciones del selector (Auto/Español/English); texto de ayuda. Sustituye el placeholder "Próximamente" del Cambio 1. |
| 4 | **Dashboard (Inicio)** | `lib/features/dashboard/dashboard_screen.dart` | Textos de la pantalla y de sus tarjetas/secciones propias (tooltip "Ver análisis"; cabeceras de sección COMPARATIVOS / INSIGHTS / PRÓXIMOS PAGOS; "Presupuesto global" y "% del presupuesto usado"; mensajes de alerta de presupuesto; "Metas de ahorro" y sus mensajes; "Inversiones", "Valor…", "Hoy…", "Patrimonio neto", "Efectivo… · Inversiones…"; texto de error de carga). |
| 5 | **Dashboard — tarjeta de saldo** | `lib/features/dashboard/widgets/saldo_card.dart` | "DISPONIBLE PARA GASTAR", "Saldo total: …", "Comprometido esta quincena: …". |
| 6 | **Dashboard — tarjeta de utilidad** | `lib/features/dashboard/widgets/utilidad_card.dart` | "Ingresos", "Gastos", "Utilidad", "Incluye ahorro en metas: …". |
| 7 | **Captura rápida (QuickAdd)** | `lib/features/transaction/quick_add_modal.dart` | "Gasto"/"Ingreso"; "Descripción (opcional)" y su hint; "Recurrente (cada mes)" + subtítulo; "Guardar y otro" + subtítulo; "Guardar"; banner "Dijiste: …"; snackbar "Guardado. Registra el siguiente." |
| 8 | **Input de monto** (usado por QuickAdd) | `lib/shared/widgets/amount_input.dart` | Textos visibles del campo de monto (hint/placeholder y prefijo de moneda) que hoy son literales. |
| 9 | **Selector de categoría** (usado por QuickAdd) | `lib/shared/widgets/category_selector.dart` | "Categorías" (hint), "Sin categorías", mensaje de error. |
| 10 | **Campo de fecha** (usado por QuickAdd) | `lib/shared/widgets/date_picker_field.dart` | Etiqueta "Fecha". |

**Infra i18n (fase a, no es "pantalla" pero es parte del cambio)**: catálogos ARB es/en, configuración
de generación, `supportedLocales`/`localizationsDelegates` en la raíz `MaterialApp`, el provider de
idioma y el campo de persistencia en `AppSettings`. Detalle técnico en `plan.md`.

> **Nota de transparencia (frontera de fase a/b en el Dashboard):** las **tarjetas de insight**
> (`lib/features/dashboard/insights.dart`), el widget de **comparativos**, el **saludo de perfil**
> ("Hola, …"), el **FAB**, y las tarjetas de categoría/histórico **NO** entran en la fase (a): su texto
> permanecerá en español hasta la fase (b). Esto es **deliberado** para mantener la fase (a) acotada y
> verificable; se documenta como borde conocido en §"Edge Cases".

## Fase (b) — pendiente (fuera de este cambio)

Todo lo **no** enumerado en la fase (a) queda **pendiente** y se entregará en un **spec aparte**
(fase b). Inventario no exhaustivo de lo pendiente:

- **Resto de pantallas de Ajustes**: General, Apariencia, Inversiones/Portafolio, Datos y respaldos,
  Acerca de (sus rótulos, switches, diálogos, snackbars).
- **Resto de features**: Onboarding, Bloqueo/autenticación, Consumo/Quincenal, Presupuestos, Metas,
  Charts/Análisis, Categorías, Buscar, Recurrentes, Suscripciones, Importar, Inversiones/Portafolio,
  Detalle de transacción, Voz.
- **Resto de widgets del Dashboard**: `insights.dart` (textos de insight), `comparatives_card.dart`,
  `profile_greeting.dart` ("Hola, …"), `noova_fab.dart` (etiqueta de accesibilidad), tarjetas de
  categoría e histórico, `period_selector.dart`, `noova_logo.dart`.
- **Todos los diálogos/snackbars/`Semantics`** de archivos no enumerados en la fase (a).
- Posible widget latente `reminder_config.dart` (no montado) — si el producto lo expone, se localiza en
  fase (b).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Elegir el idioma y que se aplique (Priority: P1)

Como usuario, quiero **elegir entre Auto, Español y English** en el grupo **Idioma** de Ajustes y que
la aplicación **cambie de idioma** de inmediato, para usar la app en el idioma que prefiero.

**Why this priority**: Es el corazón del cambio. Sin un selector funcional y aplicado, no hay cambio de
idioma; el placeholder actual no entrega ningún valor.

**Independent Test**: Abrir `/settings/idioma`, elegir **English** y comprobar que la interfaz (barra de
navegación, hub de Ajustes, Dashboard, captura rápida) pasa a inglés **sin reiniciar**; elegir
**Español** y comprobar que vuelve a español.

**Acceptance Scenarios**:

1. **Given** el grupo Idioma abierto, **When** se muestra, **Then** ofrece **exactamente tres**
   opciones: **Auto (seguir el sistema)**, **Español**, **English**.
2. **Given** el usuario elige **English**, **When** la selección se aplica, **Then** las pantallas de
   fase (a) muestran sus textos en inglés **en vivo** (sin reiniciar la app).
3. **Given** el usuario elige **Español**, **When** la selección se aplica, **Then** las pantallas de
   fase (a) muestran sus textos en español **en vivo**.
4. **Given** el usuario elige **Auto**, **When** el sistema está en inglés, **Then** la app se muestra
   en inglés; **cuando** el sistema está en español, **Then** se muestra en español; **cuando** el
   sistema está en un idioma no soportado, **Then** se muestra en español.
5. **Given** el usuario eligió un idioma, **When** cierra y vuelve a abrir la app, **Then** el idioma
   elegido sigue aplicado (persistencia).

---

### User Story 2 - Default Español (no Auto) para todos (Priority: P1)

Como usuario (nuevo o existente), quiero que la aplicación **arranque en Español por defecto** —
incluso si el sistema está en otro idioma— hasta que yo elija otra cosa, para que el comportamiento
inicial sea predecible y coherente con el resto de la app.

**Why this priority**: El operador exige explícitamente **default = Español, no Auto**. Un default
"Auto" haría que la app apareciera en inglés a usuarios con sistema en inglés sin que lo pidieran,
contradiciendo el requisito.

**Independent Test**: En una instalación limpia (o sin elección previa) con el sistema en inglés,
abrir la app y comprobar que la interfaz aparece en **Español** y que el selector muestra **Español**
seleccionado (no Auto).

**Acceptance Scenarios**:

1. **Given** una instalación nueva sin preferencia guardada, **When** la app arranca, **Then** el
   **idioma efectivo es Español** y el selector refleja **Español** como opción activa.
2. **Given** un usuario existente que nunca eligió idioma (preferencia ausente), **When** actualiza a
   esta versión, **Then** la app sigue en **Español** (no migra a Auto) y no se pierde ningún dato.
3. **Given** el sistema operativo está en inglés y el usuario **nunca** eligió idioma, **When** la app
   arranca, **Then** la interfaz se muestra en **Español** (default), no en inglés.

---

### User Story 3 - Infra i18n real: pantallas CORE sin strings hardcodeados (Priority: P1)

Como equipo/mantenedor, quiero que las pantallas de la fase (a) obtengan sus textos de un catálogo de
traducciones (es/en), para poder cambiar de idioma de forma fiable y añadir más pantallas después sin
reescribir todo.

**Why this priority**: "i18n REAL" es requisito explícito. Sin catálogo y sin externalización, cambiar
el locale no cambia los textos. Es la base para la fase (b).

**Independent Test**: Ejecutar la app en `es` y en `en` y verificar que las pantallas de fase (a)
muestran textos distintos y correctos; ejecutar el test guardián que confirma que no quedan literales
hardcodeados en los archivos de la fase (a).

**Acceptance Scenarios**:

1. **Given** el catálogo de traducciones cargado, **When** el idioma efectivo es `es`, **Then** las
   pantallas de fase (a) muestran los textos en **español** provenientes del catálogo.
2. **Given** el catálogo cargado, **When** el idioma efectivo es `en`, **Then** las mismas pantallas
   muestran los textos en **inglés** provenientes del catálogo.
3. **Given** cualquiera de los archivos de la fase (a), **When** se inspecciona su código, **Then** no
   contiene textos visibles literales hardcodeados (todos provienen del catálogo), verificado por el
   test guardián (SC-005). Excepción admitida: **endónimos** de idioma ("Español", "English") y textos
   no visibles/no traducibles (p. ej. formato numérico).
4. **Given** se cambia el modo de idioma, **When** el árbol se reconstruye, **Then** **todas** las
   pantallas de fase (a) reflejan el nuevo idioma de forma consistente (sin quedar textos en el idioma
   anterior).

---

### User Story 4 - Persistencia robusta y sin pérdida de datos (Priority: P2)

Como usuario, quiero que mi elección de idioma **se guarde** y que actualizar la app **no borre ni
corrompa** mis datos, para no reconfigurar todo ni perder mi historial.

**Why this priority**: Tocar el modelo de `AppSettings` (Isar) sin cuidado puede romper la persistencia
existente. La compatibilidad hacia atrás es condición dura.

**Independent Test**: Elegir English, reiniciar la app → sigue English; con una base de datos previa
(sin el campo de idioma), abrir la app → no se pierde ningún dato y el idioma es Español.

**Acceptance Scenarios**:

1. **Given** el usuario elige un idioma, **When** se reinicia la app, **Then** el idioma persiste.
2. **Given** una base de datos de una versión anterior (sin el campo de idioma), **When** la nueva
   versión la abre, **Then** **no se pierde ningún dato** y el idioma efectivo es **Español**
   (migración aditiva, sin borrado).
3. **Given** un valor de preferencia de idioma corrupto o desconocido en disco, **When** la app lo lee,
   **Then** lo trata como **Español** (respaldo seguro) sin fallar.

---

### User Story 5 - Auto respeta el sistema con respaldo español (Priority: P2)

Como usuario que eligió **Auto**, quiero que la app siga el idioma de **mi sistema** cuando sea
soportado (es/en) y que use **español** en cualquier otro caso, para que la experiencia encaje con mi
teléfono sin quedar nunca en un idioma roto.

**Why this priority**: "Auto" es una de las tres opciones exigidas; su semántica (sistema + fallback)
debe quedar fijada y verificable.

**Independent Test**: Con **Auto** y sistema en `en` → app en inglés; con sistema en `es` → español; con
sistema en `fr`/`pt`/`de` → español (fallback).

**Acceptance Scenarios**:

1. **Given** modo Auto y sistema en un idioma soportado (es/en), **When** la app resuelve el idioma,
   **Then** usa ese idioma.
2. **Given** modo Auto y sistema en un idioma **no** soportado, **When** la app resuelve el idioma,
   **Then** usa **Español**.
3. **Given** modo Auto y el usuario cambia el idioma del sistema mientras la app está en segundo plano,
   **When** la app vuelve a primer plano, **Then** el idioma efectivo refleja el nuevo idioma del
   sistema (o el respaldo español).

---

### User Story 6 - Sin RTL (solo es/en LTR) (Priority: P3)

Como equipo, quiero que la app solo declare idiomas **LTR** (español e inglés), para no introducir
complejidad de diseño bidireccional que este cambio no necesita.

**Why this priority**: Delimita el alcance y evita regresiones de layout; es una restricción, no una
funcionalidad nueva.

**Independent Test**: Verificar que `supportedLocales` contiene solo `es` y `en` y que en ambos idiomas
la dirección de layout es LTR.

**Acceptance Scenarios**:

1. **Given** la app configurada, **When** se consultan los idiomas soportados, **Then** son
   **exactamente** español e inglés.
2. **Given** cualquiera de los dos idiomas activo, **When** se pinta la UI, **Then** la dirección de
   texto/layout es **LTR** (no hay inversión RTL).

---

### Edge Cases

- **Sistema en idioma no soportado con Auto** (p. ej. `fr`, `pt`, `de`) → idioma efectivo **español**
  (respaldo), sin error.
- **Variantes regionales** del sistema (`es-MX`, `en-US`, `es-419`) → se resuelve por **código de
  idioma** (`es`/`en`), no por región.
- **Cambio de idioma con un diálogo/modal abierto** (p. ej. QuickAdd o un `AlertDialog`) → la
  reconstrucción del árbol respeta el nuevo idioma y **no** rompe el diálogo abierto.
- **Preferencia corrupta/desconocida** en disco (p. ej. cadena vacía o valor no esperado) → se trata
  como **Español**.
- **Base de datos previa sin el campo de idioma** → migración **aditiva**; sin pérdida de datos; idioma
  = Español.
- **Frontera fase a/b en el Dashboard** (borde conocido): tras elegir English, las tarjetas de
  *insight*, *comparativos* y el *saludo de perfil* seguirán en español hasta la fase (b). El resto de
  la superficie del Dashboard (tarjetas de saldo/utilidad, cabeceras, navegación) sí cambia. Se
  documenta para que la revisión no lo trate como regresión de este cambio.
- **Endónimos**: los nombres de idioma ("Español", "English") se muestran igual en ambos idiomas (no se
  traducen a "Spanish"/"Spanish"), por convención de selectores de idioma.
- **Formato de moneda/fechas**: la app ya usa utilidades de formato propias (Decimal exacto, Art. V);
  este cambio **no** altera cálculos ni formato monetario; solo textos de interfaz.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El grupo **Idioma** (`/settings/idioma`) MUST ofrecer **exactamente tres** opciones:
  **Auto (seguir el sistema)**, **Español** y **English**, y MUST reemplazar el placeholder
  "Próximamente" del Cambio 1 por un **selector funcional**.
- **FR-002**: El **default** del modo de idioma MUST ser **Español** (nunca Auto) para instalaciones
  nuevas y para usuarios existentes sin preferencia previa.
- **FR-003**: La selección de idioma MUST **aplicarse en vivo** (sin reiniciar la app) y MUST
  **persistir** entre ejecuciones.
- **FR-004**: La opción **Auto** MUST resolver el idioma efectivo desde el **idioma del sistema**,
  usando **Español** como respaldo cuando el idioma del sistema no sea español ni inglés.
- **FR-005**: El cambio MUST implementar **i18n real** con **catálogos ARB** y
  `flutter_localizations`/`intl`, declarando `supportedLocales = [es, en]` y los
  `localizationsDelegates` correspondientes en la raíz de la aplicación.
- **FR-006**: El cambio MUST declarar **solo idiomas LTR** (es/en) y **no** introducir comportamiento
  RTL.
- **FR-007**: El cambio MUST **externalizar todos los textos visibles** de las pantallas de la fase
  (a) enumeradas en §"Alcance de la fase (a)", dejándolas **sin strings hardcodeados** (salvo endónimos
  y textos no traducibles), verificado por un test guardián.
- **FR-008**: La preferencia de idioma MUST persistirse en `AppSettings` (Isar); si se añade un campo
  al modelo, MUST regenerarse el `.g.dart`, la migración MUST ser **aditiva** (compatible, sin pérdida
  de datos) y el valor por defecto MUST ser **Español**.
- **FR-009**: El **idioma efectivo** MUST ser reactivo: al cambiar el modo de idioma (o el idioma del
  sistema en Auto), la raíz `MaterialApp` MUST reconstruirse con el nuevo `locale`.
- **FR-010**: El cambio MUST incluir pruebas automatizadas que cubran: carga en **es** y en **en**;
  **default Español**; **Auto = sistema** (incl. respaldo); **persistencia tras reinicio**; y la
  **ausencia de strings hardcodeados** en las pantallas de fase (a).
- **FR-011**: El cambio MUST funcionar **100% offline**; no introduce dependencias de red ni de
  servicios remotos para el idioma.
- **FR-012**: El **resto** de pantallas no enumeradas en la fase (a) MUST quedar **fuera** de este
  cambio (fase b, spec aparte); este cambio no las externaliza.

### Key Entities

- **Preferencia de idioma (modo)**: valor persistido del usuario: `Auto` | `Español` | `English`.
  Por defecto `Español`. Almacenado en `AppSettings`.
- **Idioma efectivo (Locale)**: `es` o `en`, resultado de resolver el modo contra el idioma del
  sistema. Es lo que consume la raíz `MaterialApp`.
- **Idioma del sistema**: locale del sistema operativo (por código de idioma).
- **Catálogo de traducciones (ARB es/en)**: conjunto de pares clave→texto por idioma que alimenta la
  UI de la fase (a).
- **Pantalla cubierta (fase a)**: cada archivo enumerado en §"Alcance de la fase (a)".

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Cambiar entre **Español** y **English** cambia los textos de las pantallas de fase (a)
  **en vivo**, verificado por test (una pantalla muestra texto ES y luego EN sin reiniciar).
- **SC-002**: El idioma **por defecto es Español**: una instalación sin preferencia arranca en español
  y el selector muestra Español (no Auto), verificado por test.
- **SC-003**: **Auto = sistema**: con Auto y sistema `en`→inglés, `es`→español, otro→español,
  verificado por test de la función de resolución.
- **SC-004**: **Persistencia tras reinicio**: el idioma elegido sobrevive a una re-creación de la app,
  verificado por test con repositorio simulado/base temporal.
- **SC-005**: **Cero (0) strings hardcodeados** en los archivos de la fase (a) (salvo endónimos/textos
  no traducibles), verificado por el **test guardián**; el 100% de los textos de esas pantallas proviene
  del catálogo.
- **SC-006**: **Cero regresiones**: la suite de pruebas existente sigue en verde y `flutter analyze`
  reporta 0 issues.
- **SC-007**: Cobertura de i18n de la fase (a) = **100%** de las 10 superficies enumeradas renderizadas
  desde ARB en ambos idiomas (verificado por tests de carga es/en por pantalla).

## Assumptions

- **Default Español aunque el sistema esté en inglés**: se interpreta el requisito "default = Español
  (no Auto)" de forma estricta; el usuario debe elegir **Auto** explícitamente para seguir el sistema.
- **Endónimos**: los nombres de idioma se muestran como endónimos ("Español", "English") sin traducir,
  por convención de UI de idiomas.
- **Resolución por código de idioma**: se resuelve por `languageCode` (`es`/`en`), ignorando la región.
- **El idioma del sistema puede cambiar en caliente**; en modo Auto se refleja al reconstruir /
  volver a primer plano.
- **La app ya es offline-first** (Constitución Art. I/II); el idioma no requiere red.
- **La selección de tecnología i18n concreta** (ARB + `intl` vs. alternativas) y el mecanismo
  en-vivo-vs-reinicio se fijan en `plan.md` y `adr/ADR-006-*.md`, no en este spec.
- **La fase (a) es acotada a propósito**; el borde de Dashboard (insights/comparativos/saludo) queda en
  fase (b) y así se documenta.

## Out of Scope

- **Fase (b)**: externalización del **resto** de pantallas y textos (ver §"Fase (b) — pendiente"). Es un
  **spec aparte**.
- Añadir idiomas distintos de **Español/English**.
- Soporte **RTL** o idiomas RTL.
- Cambiar la lógica de negocio, los cálculos monetarios (Decimal exacto, Art. V) o el formato
  monetario existente.
- Cambiar el tema/colores/diseño más allá de los textos del selector de idioma.
- Traducir **contenido del usuario** (nombres de categorías, descripciones de transacciones, etc.) o
  **datos importados**.
- Localización de formatos regionales avanzados (moneda/fecha por región) más allá de lo que la app ya
  hace con sus utilidades.
- Tocar `lib/` en esta tarea de planificación (C4-T1). No crear rama. No tocar keystore/CI/Obtainium.

## Clarifications

No hay ambigüedades bloqueantes: las tres opciones, el **default Español**, la semántica de **Auto**
(sistema + respaldo es), la **persistencia en `AppSettings`** y el **alcance acotado de la fase (a)**
quedan fijados arriba. Las decisiones técnicas (elección ARB/intl, switch en vivo vs. reinicio,
representación del campo) se resuelven y justifican en `plan.md` y `adr/ADR-006-*.md`. No se marcan
`[NEEDS CLARIFICATION]`.
