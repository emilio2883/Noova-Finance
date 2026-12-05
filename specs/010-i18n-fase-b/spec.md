# Feature Specification: i18n fase (b) — resto de pantallas → app 100% ES/EN

**Feature Branch**: `010-i18n-fase-b`

**Created**: 2026-12-04

**Status**: Draft

**Input**: El **Cambio 4 fase (a)** ya entregó el **selector de idioma real** (Auto · Español · English,
default Español) y la **infraestructura i18n** (`lib/l10n/app_es.arb` / `app_en.arb`, `AppLocalizations`,
`gen-l10n`, `localeModeProvider`, `supportedLocales=[es,en]`) y externalizó **10 superficies CORE**
(ver §"Ya cubierto por fase (a)"). El operador exige el **100 % de la app en ES/EN**: falta el **resto**
de pantallas y textos. Este spec (fase b) fija el **qué** y los **criterios medibles** de ese cierre; el
**cómo** (claves ARB, orden, tests) vive en `plan.md` y las decisiones de arquitectura en
`adr/ADR-010-*.md`.

> Documento **solo de especificación**. Esta tarea (FB-T1) **no toca `lib/`**, **no crea rama** y **no**
> toca keystore/CI/Obtainium. Solo produce docs en `specs/010-i18n-fase-b/`.

## Alcance

Cerrar la internacionalización de la aplicación **al 100 % ES/EN**: **toda** superficie de interfaz que
aún muestra texto en español hardcodeado pasa a obtener su texto del catálogo (`AppLocalizations`),
reutilizando la infraestructura del Cambio 4 **sin rehacerla**. Se incluyen pantallas, hojas modales,
diálogos, snackbars, etiquetas de accesibilidad (`Semantics`), tooltips, y las superficies **fuera de
pantalla** con texto de usuario (notificaciones locales y reporte PDF). **No** se añaden idiomas nuevos,
**no** se introduce RTL, **no** se traduce **contenido del usuario** ni **formatos de intercambio**
(ver §"Frontera de localización").

### Ya cubierto por fase (a) — EXCLUIDO de este cambio

Estas 10 superficies **ya** están externalizadas y verificadas (no se re-tocan salvo regresión):

`lib/shared/widgets/main_nav_bar.dart` · `lib/features/settings/settings_screen.dart` (hub) ·
`lib/features/settings/screens/settings_language_screen.dart` (selector) ·
`lib/features/dashboard/dashboard_screen.dart` · `lib/features/dashboard/widgets/saldo_card.dart` ·
`lib/features/dashboard/widgets/utilidad_card.dart` · `lib/features/transaction/quick_add_modal.dart` ·
`lib/shared/widgets/amount_input.dart` · `lib/shared/widgets/category_selector.dart` ·
`lib/shared/widgets/date_picker_field.dart`.

También **ya** están externalizados (cambios previos, no se re-tocan):
`lib/features/investments/investment_lot_editor_sheet.dart` y `.../investment_lots_section.dart`
(claves `invLot*` ya en el ARB).

## Paso 0 — Inventario (resumen; matriz completa en `plan.md` §6)

Se recorrió `lib/features/**` y `lib/shared/**` (código a HEAD `da3c6bc`) enumerando, **por pantalla y
por archivo**, los strings de interfaz en español pendientes de externalizar. Resultado medido:

- **17 grupos de pantalla / 36 archivos / ≈481 strings de interfaz** (claves ARB estimadas; conteo por
  análisis de fuente, ±unos pocos por interpolación/ternarios — el detalle exacto se fija en T2).
- **Superficies fuera de pantalla** (no son "pantalla" pero muestran texto al usuario): notificaciones
  locales (≈8) y reporte PDF (≈28) → **se localizan**; datos semilla, cabeceras CSV/Excel y descripción
  de transacción auto-generada → **no se traducen** (ver §"Frontera de localización" y ADR-010).

Distribución por feature (subtotales):

| Feature | Archivos | Strings (est.) |
|---|---|---|
| auth / lock | 1 | 2 |
| budgets | 2 | 30 |
| categories | 1 | 21 |
| charts (resto) | 3 | 26 |
| dashboard (resto: insights/comparativas/tarjetas) | 4 | 15 |
| goals | 1 | 37 |
| import | 1 | 14 |
| investments (resto: screen + editor + acciones) | 3 | 80 |
| onboarding | 1 | 14 |
| quincenal (Consumo) | 1 | 28 |
| recurring | 2 | 46 |
| search | 1 | 18 |
| settings (hijas: General/Apariencia/Inversiones/Datos/Acerca + PIN) | 6 | 77 |
| subscriptions | 1 | 15 |
| transaction (detalle/otros) | 2 | 14 |
| voice (UI; sin el léxico del parser) | 2 | 29 |
| shared (resto: greeting, period, fab, error) | 4 | 15 |
| **TOTAL** | **36** | **≈481** |

> La **matriz completa** (pantalla → archivos → nº strings por archivo) está en `plan.md` §6.

## Glosario

- **String de interfaz**: texto visible o de accesibilidad (título, etiqueta, hint, tooltip, snackbar,
  diálogo, `Semantics`), obtenido del catálogo según el idioma.
- **Superficie**: archivo/pantalla/widget que compone interfaz.
- **Superficie fuera de pantalla**: texto de usuario no ligado a un widget con `BuildContext` directo
  (notificaciones programadas, reporte PDF) que igualmente debe mostrarse en el idioma efectivo.
- **Frontera de localización**: qué se traduce (interfaz) y qué **no** (datos del usuario, formatos de
  intercambio, marca) — fijada en ADR-010.
- **Idioma efectivo**: `Locale('es')` o `Locale('en')` resuelto por la infra del Cambio 4.
- **Clave ARB / namespace**: identificador del texto en los catálogos, con prefijo por feature (p. ej.
  `goalsXxx`, `budgetXxx`, `settingsGeneralXxx`).
- **ICU / placeholder / plural**: marcadores `{name}`, `{count, plural, …}` en el ARB que permiten
  interpolar valores y concordar número/palabra.
- **Guardián ampliado**: test que recorre **todo `lib/`** y falla si aparece texto de interfaz español
  hardcodeado fuera del catálogo (con allowlist de excepciones de la frontera).
- **LTR/RTL**: dirección de escritura; es/en son LTR.

## Frontera de localización (resumen — detalle en ADR-010)

Para que el criterio "cero strings hardcodeados" sea **medible y correcto**, se define qué es
"traducible":

- **SE TRADUCE (interfaz)**: todo string visible/de accesibilidad en `lib/features/**`, `lib/shared/**`,
  y el texto de usuario de **notificaciones** y **reporte PDF**; mensajes de error **mostrados** al
  usuario (mapeados en la capa de UI).
- **NO SE TRADUCE (datos del usuario)**: nombres de categorías semilla (`lib/data/seed/…`), nombres de
  categoría/transacción introducidos por el usuario, y la descripción auto-generada de transacciones
  recurrentes (`recurring_generator.dart`). Traducirlos corrompería el mapeo de importación y mezclaría
  idiomas en el historial de un mismo usuario.
- **NO SE TRADUCE (formato de intercambio)**: cabeceras CSV (`fecha,tipo,categoría,…`), etiquetas
  estructurales del Excel (`Total`, nombres de hoja) y las palabras de detección del importador, para
  preservar el round-trip exportar→importar.
- **NO SE TRADUCE (no-prosa/marca)**: `'Noova'`, rutas (`'/settings/…'`), `ValueKey` (p. ej.
  `'settings_group_general'`), rutas de assets, y todo `*.g.dart` / `lib/l10n/`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Toda la app cambia ES/EN (Priority: P1)

Como usuario que elige **English**, quiero que **todas** las pantallas (no solo las core de la fase a)
se muestren en inglés, y que al volver a **Español** se muestren en español, para usar la app 100 % en mi
idioma.

**Why this priority**: Es el objetivo del cambio. Con la fase (a) solo cambiaban 10 superficies; el
operador exige el 100 %.

**Independent Test**: Con el idioma en `en`, recorrer cada pantalla del inventario (17 grupos) y
comprobar que no queda texto en español; con `es`, que no queda texto en inglés.

**Acceptance Scenarios**:
1. **Given** idioma efectivo `en`, **When** se abre cualquiera de las pantallas del inventario, **Then**
   su texto de interfaz está en inglés (proviene del catálogo).
2. **Given** idioma efectivo `es`, **When** se abre la misma pantalla, **Then** su texto está en español.
3. **Given** se cambia el idioma en vivo, **When** el árbol se reconstruye, **Then** **todas** las
   pantallas del inventario reflejan el nuevo idioma (coherente con la fase a; sin reiniciar).

---

### User Story 2 - Cero strings de interfaz hardcodeados en `lib/` (Priority: P1)

Como equipo/mantenedor, quiero que **ningún** archivo de `lib/` contenga texto de interfaz en español
**hardcodeado** (fuera del catálogo), verificado por un **guardián ampliado**, para garantizar el 100 %
y evitar regresiones futuras.

**Why this priority**: Sin un guardián que cubra **todo** `lib/` (no solo 10 archivos), el "100 %" no es
verificable ni sostenible.

**Independent Test**: Ejecutar el test guardián ampliado; debe reportar **0 violaciones** (con la
allowlist de la frontera) y cubrir todos los `.dart` de `lib/` salvo `l10n/` y `*.g.dart`.

**Acceptance Scenarios**:
1. **Given** el guardián ampliado, **When** se ejecuta, **Then** escanea **todo `lib/`** (excepto
   `lib/l10n/` y `*.g.dart`) y falla ante cualquier literal de interfaz español fuera del catálogo.
2. **Given** un archivo de interfaz cualquiera, **When** se inspecciona, **Then** su texto proviene de
   `AppLocalizations` (no hay literales de prosa).
3. **Given** un literal de la allowlist (dato semilla, cabecera CSV, marca, `ValueKey`, ruta), **When**
   pasa por el guardián, **Then** **no** produce falso positivo.

---

### User Story 3 - Plurales e interpolación correctos (Priority: P2)

Como usuario, quiero que los textos con números y nombres se muestren de forma natural en cada idioma
(p. ej. "1 meta" / "2 metas", "{n} movimientos"), para que no aparezcan frases rotas.

**Why this priority**: El inventario tiene muchos textos con conteos/valores; una interpolación mal hecha
produce texto incoherente ("2 meta").

**Independent Test**: Tests de catálogo que verifican plurales (singular/otro) e interpolación de
`{count}`/`{name}`/`{value}` en ES y EN.

**Acceptance Scenarios**:
1. **Given** un texto con conteo, **When** el valor es 1 vs. N, **Then** se usa la forma correcta en cada
   idioma (ICU plural).
2. **Given** un texto con nombre/monto/porcentaje, **When** se renderiza, **Then** el valor se interpola
   en la posición y con el formato correctos del idioma.

---

### User Story 4 - No romper la fase (a) ni la infraestructura (Priority: P1)

Como equipo, quiero que el cierre de la fase (b) **reutilice** la infraestructura del Cambio 4 y **no**
rompa las 10 superficies ya localizadas ni el switch en vivo, para no regresar lo entregado.

**Why this priority**: Una regresión en fase (a) o en el arranque (delegates/locale) rompería toda la app.

**Independent Test**: La suite de l10n de fase (a) y los tests existentes siguen verdes; el switch
Auto/Español/English sigue funcionando en vivo.

**Acceptance Scenarios**:
1. **Given** la infraestructura existente (`AppLocalizations`, `localeModeProvider`, `app.dart`),
   **When** se añade fase (b), **Then** se reutiliza sin duplicar ni reemplazar.
2. **Given** el switch de idioma, **When** se cambia, **Then** las superficies de fase (a) **y** las
   nuevas de fase (b) cambian juntas, sin regresión.

---

### User Story 5 - Dinero y fechas: exactitud (Art. V) y locale (Priority: P1)

Como usuario, quiero que los **montos** se muestren formateados según mi idioma (separadores de miles y
decimales) **sin perder exactitud**, y las **fechas** en el orden correcto del idioma, para leer cifras
sin ambigüedad.

**Why this priority**: La Constitución (Art. V) prohíbe `double`/float en dinero. Formatear por locale
**no** puede introducir punto flotante ni alterar el valor exacto.

**Independent Test**: Tests de formato que comparan la salida de `MoneyFormat`/fecha por locale contra
valores exactos derivados de `Decimal`/`int amountBps`, verificando que **no** se usa `double` en dinero.

**Acceptance Scenarios**:
1. **Given** un monto en `int amountBps`/`Decimal`, **When** se formatea para `es`/`en`, **Then** el
   valor numérico es **idéntico y exacto** (solo cambian separadores/símbolo), sin conversión a `double`.
2. **Given** una fecha, **When** se muestra en `es`/`en`, **Then** respeta el orden/format del locale
   (p. ej. `dd/MM/yyyy` vs `MM/dd/yyyy` o formato medio), sin cambiar el instante.

---

### User Story 6 - Sin RTL (solo es/en LTR) (Priority: P3)

Como equipo, quiero mantener solo idiomas LTR, para no introducir complejidad bidireccional.

**Independent Test**: `supportedLocales == [es, en]`; ambos LTR.

**Acceptance Scenarios**:
1. **Given** la app, **When** se consultan idiomas soportados, **Then** son exactamente español e inglés.
2. **Given** cualquier idioma activo, **When** se pinta, **Then** la dirección es LTR.

---

### Edge Cases

- **Vocabulario del parser de voz**: `voice_parser.dart` contiene un **léxico de comandos en español**
  (palabras clave de NLP), **no** es texto de interfaz. Fase (b) **no** lo traduce: el **dictado por voz
  sigue entendiendo español** en ambos idiomas de UI. Se documenta como **limitación conocida** (fuera de
  alcance; requeriría un cambio de NLU aparte). La **UI** de voz sí se externaliza.
- **Widget latente `reminder_config.dart`**: existe pero **no está montado** en ninguna ruta (verificado:
  0 referencias). No forma parte del inventario activo; si el producto lo expone en el futuro, se
  localiza entonces. Se deja constancia para no contarlo como faltante.
- **Datos semilla de categorías**: los nombres (`Ingresos`, `Casa`, `Alimentos`, …) son **datos**, no UI;
  se mantienen estables (no se traducen) para no romper el mapeo de importación (`importKey`).
- **Historial con idioma mixto**: un usuario que cambia de idioma verá su **historial** (descripciones y
  nombres que él escribió) en el idioma en que los escribió; solo la **interfaz** cambia. Es esperado.
- **Exportaciones**: CSV/Excel conservan cabeceras/etiquetas estables (no dependen del idioma de UI). El
  **reporte PDF** sí se genera en el idioma efectivo.
- **Notificaciones ya programadas**: al cambiar de idioma, las notificaciones **nuevas** usan el idioma
  efectivo; las **ya programadas** conservan el idioma con el que se programaron (se reprograman al
  cambiar el idioma si el plan lo permite; ver ADR-010).
- **Interpolación con ternarios** (p. ej. `'${cond ? "Automático" : "Manual"}'`): cada rama textual se
  externaliza como clave propia; el guardián debe detectar literales dentro de ternarios.
- **Variantes regionales** (`es-MX`, `en-US`): se resuelve por `languageCode`, como en fase (a).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El cambio MUST externalizar al catálogo **todos** los strings de interfaz españoles del
  inventario (17 grupos / 36 archivos / ≈481), de modo que cada superficie del inventario renderice su
  texto desde `AppLocalizations` en `es` y `en`.
- **FR-002**: El cambio MUST dejar **cero** strings de interfaz españoles hardcodeados en `lib/`,
  verificado por un **guardián ampliado** que recorre **todo `lib/`** (excluyendo `lib/l10n/` y
  `*.g.dart`), con la **allowlist** de la frontera de localización (datos semilla, formatos de
  intercambio, marca, `ValueKey`, rutas, léxico del parser).
- **FR-003**: El cambio MUST usar **plurales ICU** donde el texto dependa de un conteo y **placeholders**
  (`{name}`, `{value}`, `{count}`, `{pct}`) donde haya interpolación, de forma correcta en ambos idiomas.
- **FR-004**: El cambio MUST **reutilizar** la infraestructura del Cambio 4 (`AppLocalizations`,
  `gen-l10n`, `localeModeProvider`, `supportedLocales=[es,en]`, switch en vivo) **sin** duplicarla ni
  reemplazarla, y **sin romper** las 10 superficies de fase (a) ni los tests existentes de l10n.
- **FR-005**: El cambio MUST mantener **solo idiomas LTR** (es/en) y **no** introducir RTL.
- **FR-006**: El cambio MUST preservar la exactitud monetaria (Art. V): el dinero sigue como
  `int amountBps`/`Decimal`; el **formateo por locale** MUST NOT convertir a `double` ni alterar el valor;
  solo cambia la presentación (separadores/símbolo). Las fechas de UI se muestran según el locale.
- **FR-007**: El cambio MUST localizar el texto de usuario de las **superficies fuera de pantalla**:
  notificaciones locales y reporte PDF, en el idioma efectivo (recibiendo `AppLocalizations`/`Locale` del
  llamador), sin acoplar servicios de dominio al árbol de widgets.
- **FR-008**: El cambio MUST **no** traducir datos del usuario (categorías semilla, nombres/descripciones
  del usuario, descripción auto-generada de recurrentes) ni formatos de intercambio (CSV/Excel), por
  coherencia de datos y round-trip (frontera de localización, ADR-010).
- **FR-009**: El cambio MUST añadir pruebas de **render ES/EN por pantalla** del inventario, un test de
  **paridad de catálogo** (100 % de claves es↔en) y el **guardián ampliado**, todos deterministas y
  offline.
- **FR-010**: El cambio MUST funcionar **100 % offline**; sin dependencias de red para el idioma.
- **FR-011**: El cambio MUST entregarse **por feature** (incremental), de modo que cada grupo pueda
  revisarse/mergearse por separado sin regresiones cruzadas (ver `plan.md` §7).

### Key Entities

- **Clave ARB**: par `clave → texto` por idioma, con prefijo de feature; incluye metadatos de
  placeholders/plurales.
- **Catálogo (`app_es.arb` / `app_en.arb`)**: fuente única de textos; se **extiende** (no se reescribe).
- **Superficie del inventario**: cada archivo enumerado en `plan.md` §6.
- **Allowlist de frontera**: conjunto explícito de literales/archivos no traducibles (ADR-010).
- **Superficie fuera de pantalla**: notificaciones, reporte PDF, error del `LockGate`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: **100 %** de los grupos del inventario (17) renderizan su texto desde el catálogo en `es`
  y en `en`, verificado por tests de render por pantalla.
- **SC-002**: **0 (cero)** strings de interfaz españoles hardcodeados en `lib/` (guardián ampliado,
  excluyendo la allowlist de la frontera), verificado por el test guardián.
- **SC-003**: **100 %** de paridad de claves es↔en (mismo conjunto de claves, con plurales completos),
  verificado por el test de paridad de catálogo.
- **SC-004**: **Cambio en vivo coherente**: al cambiar idioma, las superficies de fase (a) **y** las de
  fase (b) se actualizan juntas, verificado por test de switch en vivo extendido.
- **SC-005**: **Exactitud monetaria**: los montos formateados por locale son **exactamente iguales** al
  valor en `int amountBps`/`Decimal` (comparación exacta), y el código de formateo **no** usa `double`
  para dinero (verificado por test + revisión).
- **SC-006**: **Cero regresiones**: la suite existente (incl. l10n de fase a) sigue **verde** y
  `flutter analyze` reporta **0 issues**.
- **SC-007**: **Superficies fuera de pantalla** (notificaciones + PDF) generan su texto en el idioma
  efectivo, verificado por test de unidad con catálogo `es`/`en` inyectado.

## Assumptions

- La infraestructura del Cambio 4 (ARB/`gen-l10n`/delegates/provider) está **estable** y se reutiliza;
  fase (b) solo **extiende** catálogos y reemplaza literales por claves.
- El **conteo de ≈481** es una estimación medida por análisis de fuente; el número exacto por archivo se
  fija en T2 (puede variar en pocas unidades por interpolaciones/ternarios).
- El **léxico del parser de voz** es lógica/NLU, no interfaz; su traducción está **fuera de alcance**
  (limitación conocida).
- Los **datos semilla/formato** no se traducen (ADR-010).
- El **default Español** y el switch Auto/Español/English de fase (a) se conservan sin cambios.

## Out of Scope

- Añadir idiomas distintos de Español/English; soporte RTL.
- Traducir **contenido del usuario** ni **datos semilla** ni **formatos de intercambio** (CSV/Excel).
- Cambiar lógica de negocio, cálculos monetarios (Decimal exacto, Art. V) o el esquema de datos.
- Traducir el **léxico del parser de voz** (dictado sigue en español).
- Montar/rediseñar el widget **latente** `reminder_config.dart`.
- Tocar `lib/` en esta tarea de planificación (FB-T1). No crear rama. No tocar keystore/CI/Obtainium.

## Clarifications

No hay ambigüedades bloqueantes para la fase (b): el alcance (resto de pantallas + superficies fuera de
pantalla), la frontera de localización (qué se traduce y qué no), la reutilización de la infra del Cambio
4, la exigencia de dinero exacto (Art. V) y la ausencia de RTL quedan fijados. Las decisiones técnicas de
formateo por locale, frontera y orden de features se documentan en `plan.md` y `adr/ADR-010-*.md`. No se
marcan `[NEEDS CLARIFICATION]`.
