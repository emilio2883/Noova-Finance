# ADR-010 — Formato por locale (dinero/fechas) y frontera de localización para i18n fase (b)

- **Estado**: Aceptado
- **Fecha**: 2026-12-04
- **Feature**: `010-i18n-fase-b` (cierre i18n ES/EN, 100 %)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI)
- **Relacionados**: `specs/010-i18n-fase-b/spec.md`, `specs/010-i18n-fase-b/plan.md`, ADR-006 (i18n fase a), Constitución (`Art. III`, `Art. IV`, `Art. V`, `Art. VI`), `AGENTS.md`

---

## 1. Contexto

La **fase (a)** (Cambio 4) dejó la infraestructura i18n (`ARB`/`gen-l10n`/`AppLocalizations`/`localeModeProvider`,
`supportedLocales=[es,en]`, switch en vivo) y externalizó 10 superficies CORE. La **fase (b)** cierra el
**100 % ES/EN**: ≈481 strings de interfaz en 36 archivos (17 grupos), más texto de usuario **fuera de
pantalla** (notificaciones, reporte PDF).

Al planificar el cierre aparecen **cuatro decisiones** que condicionan arquitectura, exactitud y
mantenibilidad y que el spec deja explícitamente al plan/ADR:

1. **Formateo de dinero por locale**: hoy `MoneyFormat.format` usa `NumberFormat('#,##0.00','en_US')` y
   pasa por `.toDouble()`. La app debe formatear **según el idioma** y **sin romper Art. V** (dinero
   exacto, nunca float).
2. **Formateo de fechas/números de UI** por locale (hoy se interpolan `dd/MM/yyyy` hardcodeados).
3. **Frontera de localización**: qué es "traducible" y qué no (datos del usuario, formatos de intercambio,
   marca, léxico de voz), para que "cero strings hardcodeados" sea **medible y correcto**.
4. **Naming de claves ARB / reutilización** y **orden de entrega por feature** (cambio amplio; revisión
   incremental).

Contexto técnico verificado (`plan.md` §2, HEAD `da3c6bc`):
- `app.dart` **ya** inyecta `locale`/delegates/`supportedLocales`/`onGenerateTitle`; no se toca.
- `MoneyFormat.format` (transversal) usa `abs.toDouble()` + formato fijo `en_US`.
- `intl` ya está como dependencia (fase a). `decimal` es la base monetaria (`int amountBps`/`Decimal`,
  `DecimalUtils.fromBps`).
- Existen datos semilla en español (`default_categories.dart`), formatos de intercambio (CSV/Excel) y un
  léxico de voz en español (`voice_parser.dart`) que **no** son interfaz.

---

## 2. Decisión

### D1 — Dinero: formateo por locale **exacto y sin `double`** (Art. V)

`MoneyFormat` se generaliza a locale-aware y **libre de punto flotante para dinero**:

- Entrada `int amountBps` (diezmilésimas) o `Decimal`; el valor se deriva con aritmética **exacta**
  (`Decimal`/entera), **nunca** vía `double`.
- Redondeo a 2 decimales exacto; **parte entera formateada como `int`** (con agrupación de miles del
  `locale` vía `intl`), **fracción de 2 dígitos concatenada** manualmente con el separador decimal del
  `locale`. **No** se llama `NumberFormat.format(double)` sobre el monto.
- Símbolo de moneda (USD/PAB 1:1 → `$`) y separadores por `locale`.
- API: `MoneyFormat.forLocale(Locale).amountBps(int)` / `.amount(Decimal)`; se conserva
  `MoneyFormat.format(Decimal)` como *fallback* `es` mientras migran las llamadas.
- `percent()` (razón, no dinero) puede seguir numérico; `compact()` (gráficas) mantiene aproximación
  **solo display** y se etiqueta como no-monetario.

### D2 — Fechas nativas de UI por locale; **no** formatos de intercambio

- Fechas de **interfaz**: `AppDateFormat.of(locale).short(DateTime)` basado en `intl` (`DateFormat`),
  sustituyendo interpolaciones `'${d.day}/${d.month}/${d.year}'`. ES ≈ `dd/MM/yyyy`, EN ≈ `M/d/yyyy`.
- **Excepción**: fechas de **CSV/Excel export** y claves internas → formato **estable** (round-trip), no se
  localizan.

### D3 — Frontera de localización (qué se traduce y qué no)

- **SE TRADUCE (interfaz)**: strings visibles/de accesibilidad en `lib/features/**`, `lib/shared/**`;
  **notificaciones** y **PDF** (texto de usuario); mensajes de error **mostrados** (mapeados en la UI).
- **NO SE TRADUCE (datos del usuario)**: categorías semilla (`data/seed/*`), nombres/descripciones que el
  usuario escribe, descripción auto-generada de recurrentes (`recurring_generator.dart`). Razón: son
  **datos**; traducirlos corrompe el mapeo de importación (`importKey`) y mezcla idiomas en el historial.
- **NO SE TRADUCE (formato de intercambio)**: cabeceras CSV, etiquetas Excel ('Total', hojas), palabras de
  detección del importador. Razón: preservar round-trip exportar→importar.
- **NO SE TRADUCE (no-prosa/marca)**: `'Noova'`, rutas `'/…'`, `ValueKey`, rutas de assets, `*.g.dart`,
  `lib/l10n/`.
- **NO SE TRADUCE (NLU)**: `voice_parser.dart` (léxico de comandos en español). El dictado por voz sigue
  entendiendo español en ambos idiomas de UI (**limitación conocida**, fuera de alcance; requeriría un
  cambio de NLU).

> El "cero strings hardcodeados" (FR-002/SC-002) se mide con un **guardián por posición de texto + prosa**
> sobre todo `lib/` con esta **allowlist**; así el criterio es verificable sin falsos positivos por datos.

### D4 — Naming ARB (flat con prefijo por feature) + bloque `common*`

- Claves **flat camelCase** con prefijo por feature (`budget*`, `goals*`, `inv*`, `settingsData*`, …),
  coherente con fase a.
- Los textos de acción repetidos (`Guardar`, `Cancelar`, `Eliminar`, `Crear`, `Buscar`, `Aplicar`,
  `Quitar`, `Cambiar`, `Editar`, `Cerrar`, `Limpiar`, `Volver`) se **consolidan** en `common*` y se
  reutilizan. Reduce el nº de claves distintas y unifica UX; variantes contextuales usan clave propia.

### D5 — Orden de entrega por feature (incremental, anti-regresión)

0) **Cimientos transversales** (`MoneyFormat`/`AppDateFormat` + `common*` + harness) primero y con tests.
1) settings hijas + onboarding + import + subscriptions + search + auth/lock.
2) categories + budgets + charts + dashboard(resto) + goals + recurring + transaction(detalle) + shared(resto).
3) investments(resto) + quincenal + voice(UI).
4) fuera de pantalla (notificaciones + PDF; mapeo de errores de backup).
5) cierre: guardián ampliado + paridad + suite verde.

Justificación: lo transversal afecta a muchas pantallas → primero y con tests; las features grandes al
final para revisión concentrada; las fuera de pantalla por su acoplamiento por inyección.

---

## 3. Alternativas consideradas

### 3.1 Dinero: exacto double-free (elegida) vs. mantener `.toDouble()` locale-aware

| Criterio | Exacto double-free (elegida) | `.toDouble()` + NumberFormat(locale) |
|---|---|---|
| Art. V (nunca float) | **Cumple**: formatea desde `int`/`Decimal` | **Riesgo**: introduce `double` en presentación de dinero |
| Exactitud | Exacta por construcción (entero + fracción) | Depende de representabilidad; frágil en montos grandes |
| Complejidad | Media (agrupación manual de la parte entera) | Baja |
| Testabilidad | Tabla de exactitud determinista | Requiere confiar en redondeo de `double` |

**Decisión**: exacto double-free. El costo de complejidad es acotado y elimina el `.toDouble()` monetario
actual, alineándose con Art. V. (Nota: el `.toDouble()` actual se usa para *presentación* de un valor ya
redondeado a 2 decimales; aun así se retira para no dejar ninguna vía float en dinero.)

### 3.2 Frontera: traducir "todo `lib/`" (rechazada) vs. frontera por categoría (elegida)

Traducir literalmente "todo `lib/`" obligaría a traducir **datos semilla** (rompe `importKey`),
**cabeceras CSV/Excel** (rompe round-trip) y el **léxico de voz** (rompe el NLU). **Decisión**: frontera por
categoría (D3) + allowlist en el guardián. Es la lectura **correcta** de "cero strings hardcodeados": cero
**interfaz** hardcodeada, permitiendo datos/formatos/marca por diseño.

### 3.3 Claves: una por ocurrencia (rechazada) vs. `common*` + prefijo por feature (elegida)

Una clave por ocurrencia explota el catálogo (`Guardar`×N) y dificulta mantener consistencia. **Decisión**:
`common*` para acciones repetidas + prefijo por feature para el resto.

### 3.4 Servicios con texto de usuario: singleton global (rechazada) vs. inyección por parámetro (elegida)

Un `AppLocalizations` global acopla servicios de dominio a Flutter y complica tests. **Decisión**: inyectar
`AppLocalizations`/`Locale` como **parámetro** desde el llamador de UI; tests con `lookupAppLocalizations`.
Mantiene servicios sin `BuildContext` (Art. IV/VI).

### 3.5 Orden: big-bang (rechazada) vs. incremental por feature (elegida)

Un único diff de ~500 strings es inrevisable y propenso a regresiones cruzadas. **Decisión**: entrega
incremental por feature (D5), con cimientos primero.

---

## 4. Consecuencias

### Positivas
- **100 % ES/EN verificable** con guardián ampliado + paridad de catálogo + render por pantalla.
- **Dinero exacto** garantizado por construcción (double-free) y testeado (Art. V).
- **Fechas/números** coherentes con el idioma sin romper exportaciones.
- **Mantenibilidad**: `common*` reduce duplicación; prefijo por feature ordena el catálogo.
- **Reutiliza** toda la infraestructura de fase (a); no duplica.
- **Revisión incremental** por feature → menor riesgo y PRs pequeños.

### Negativas / costos
- Se **modifica** `MoneyFormat` (transversal, *hotspot*) → requiere tests exhaustivos y única propiedad.
- Se **parametrizan** `notification_service`/`pdf_exporter` con `AppLocalizations` → cambio de firma acotado
  en sus llamadores.
- El guardián **por prosa** puede necesitar ajustes finos de allowlist para evitar falsos positivos.
- El **dictado por voz** sigue en español aunque la UI esté en inglés (limitación documentada).

### Neutrales
- Archivos generados (`app_localizations*.dart`) siguen versionándose (como en fase a).

---

## 5. Trazabilidad

- Requisitos: `spec.md` FR-001…FR-011, SC-001…SC-007.
- Implementación: `plan.md` §3–§10 (mapa de inventario §6; tests §9).
- Decisiones: este ADR (D1 dinero, D2 fechas, D3 frontera, D4 naming/`common*`, D5 orden).
- Constitución: `plan.md` §11 (Art. III/IV/V/VI).

---

## 6. Notas de alcance

- **Sin RTL**: `supportedLocales=[es,en]` (ambos LTR).
- **Sin idiomas nuevos**: solo español e inglés.
- **Art. V**: este cambio **no** toca cálculos ni el esquema; solo presentación y formato; el dinero sigue
  exacto (`int amountBps`/`Decimal`).
- **Datos/formato/léxico** fuera de la localización (D3), documentado como decisión, no como deuda.
