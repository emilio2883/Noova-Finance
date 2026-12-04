# ADR-006 — i18n con ARB/`gen-l10n` y switch de idioma en vivo

- **Estado**: Aceptado
- **Fecha**: 2026-12-03
- **Feature**: `006-idioma-es-en` (Cambio 4 de 4)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI)
- **Relacionados**: `specs/006-idioma-es-en/spec.md`, `specs/006-idioma-es-en/plan.md`, Constitución (`Art. III`, `Art. IV`, `Art. V`, `Art. VI`), ADR-005 (navegación Ajustes)

---

## 1. Contexto

El Cambio 4 introduce el **selector de idioma real** (Auto · Español · English, **default Español**) en
el grupo **Idioma** de Ajustes (dejado como placeholder "Próximamente" en el Cambio 1) y la
**infraestructura i18n** que externaliza los textos de un conjunto **acotado** de pantallas CORE
(fase a). El resto se difiere a la fase (b).

El requisito del operador deja **dos decisiones abiertas** que condicionan arquitectura, dependencias,
testeabilidad y UX, y que por tanto se fijan aquí (no en el spec):

1. **Tecnología i18n**: **ARB + `flutter_localizations`/`intl`** (recomendado por el operador) **o**
   `easy_localization`.
2. **Mecanismo de aplicación**: **cambio en vivo** (sin reiniciar) **vs.** cambio tras reinicio.

Contexto técnico verificado (`plan.md` §2, HEAD `05811de`):
- `lib/app.dart` construye **un único `MaterialApp.router`** con un **`GoRouter` estable**
  (`final _router = buildRouter()`); hoy solo reacciona a `themeModeProvider`. No declara `locale`,
  `supportedLocales` ni `localizationsDelegates`.
- `lib/core/theme_provider.dart` ya implementa el patrón **"preferencia persistida + `StateNotifier` +
  rebuild"** (tema). Es el molde reutilizable para el idioma.
- `pubspec.yaml` ya tiene `intl: ^0.19.0`; **no** tiene `flutter_localizations` (SDK) ni `l10n.yaml`.
- `AppSettings` (Isar) persiste preferencias como `String` (`themeMode` 'dark'|'light'), sin campo de
  idioma.

---

## 2. Decisión

### D1 — Tecnología i18n: **ARB + `flutter_localizations`/`intl` (`gen-l10n`)**

Se adopta el mecanismo **oficial de Flutter**: catálogos **ARB** (`app_es.arb`, `app_en.arb`) +
`flutter_localizations` (SDK) + `intl`, generando `AppLocalizations` con `flutter gen-l10n`
(`synthetic-package: false`, archivos versionados), y exponiendo `supportedLocales = [es, en]` y
`localizationsDelegates` en la raíz `MaterialApp`.

### D2 — Aplicación: **cambio en vivo** (sin reiniciar)

El idioma se aplica en vivo. El `LocaleModeNotifier` (molde de `ThemeModeNotifier`) notifica el cambio →
`NoovaApp.build` hace `ref.watch(localeModeProvider)` → reconstruye `MaterialApp` con el nuevo
`locale`. El **`GoRouter` se mantiene estable** (no se recrea), por lo que cambiar idioma **no** resetea
la navegación (mismo invariante que el tema). La **persistencia** en `AppSettings` garantiza corrección
tras reinicio de todos modos.

### D3 — Persistencia: `String localeMode` en `AppSettings`, **default `'es'`** (no Auto), migración aditiva

Nuevo campo `String localeMode` con valores `'es' | 'en' | 'system'`, **default `'es'`** (Español).
Regeneración de `.g.dart` (build_runner). Cambio de esquema **aditivo** de Isar (sin borrado). Los
registros previos leen el default `'es'` → comportamiento actual preservado.

### D4 — Semántica de **Auto**: idioma del sistema con **respaldo español**, por `languageCode`

`resolveAppLocale(AppLocaleMode.system, systemLocale)` usa `languageCode`: `en`→en, `es`→es,
cualquier otro (o variante de región no cubierta por el código)→**es**. Función **pura** (test unitario).

### D5 — Endónimos en el selector

Las opciones de idioma muestran **endónimos** ("Español", "English") idénticos en ambos catálogos
(convención de selectores de idioma); "Auto (seguir el sistema)" sí se traduce ("Auto (follow system)").

---

## 3. Alternativas consideradas

### 3.1 ARB/`gen-l10n` (elegida) vs. `easy_localization`

| Criterio | ARB + `flutter_localizations`/`intl` (elegida) | `easy_localization` |
|----------|-----------------------------------------------|---------------------|
| Soporte | **Oficial** de Flutter, mantenido con el SDK | Paquete de terceros |
| Dependencias | Solo SDK + `intl` (ya presente) | Dependencia adicional + assets JSON en runtime |
| Type-safety | **Genera** clase `AppLocalizations` tipada (claves como getters) | Acceso por string (`'key'.tr()`), errores en runtime |
| Integración Material/Cupertino | Nativos (`localizationsDelegates`) | Requiere wiring propio |
| ICU (plurales/género/fechas) | **Sí** (intl) | Parcial |
| Testabilidad | Determinista; delegates en harness | Depende de carga de assets |
| Curva/overhead | Bajo; estándar del ecosistema | Medio; otro sistema que aprender |

**Decisión**: ARB/`gen-l10n`. Alineado con el "recomendado" del operador, con la Constitución (Art. IV:
sin dependencias/abstracciones innecesarias) y con minimizar riesgo de mantenimiento.

### 3.2 Cambio en vivo (elegida) vs. cambio tras reinicio

| Criterio | En vivo (elegida) | Tras reinicio |
|----------|-------------------|---------------|
| UX | Inmediato; el usuario ve el efecto | Debe cerrar/abrir la app |
| Complejidad | Baja: el `MaterialApp` **ya** se reconstruye por el tema | Similar wiring, pero requiere forzar reinicio (peor UX) |
| Consistencia | Coherente con el cambio de tema (mismo patrón) | Inconsistente con tema |
| Riesgo | Rebuild de árbol (barato; router estable) | Evita algún rebuild, pero peor UX |

**Decisión**: en vivo. La persistencia cubre además la corrección tras reinicio; no hay razón para
peor UX.

### 3.3 Representación del campo: `String` (elegida) vs. `enum` Isar / `int`

- **Elegida `String`**: coherente con `themeMode` ('dark'|'light'); legible en DB; sin acoplar el modelo
  a un enum de Dart; serialización trivial + saneamiento a `'es'` en valores desconocidos.
- Descartado `enum`/`int`: añade mapeos y fragilidad ante renombrados; no aporta sobre la validación en
  el resolvedor.

### 3.4 Default **Español** (elegida) vs. Auto por defecto

El operador fija explícitamente **default = Español (no Auto)**. Auto haría que usuarios con sistema en
inglés vieran la app en inglés sin pedirlo. **Decisión**: default `'es'`; Auto solo si se elige.

---

## 4. Consecuencias

### Positivas
- i18n **oficial, tipado y determinista**; base sólida para la fase (b) sin reescrituras.
- Cambio de idioma **en vivo** coherente con el tema; **sin resetear navegación** (router estable).
- Persistencia **compatible** (migración aditiva, default Español) → cero pérdida de datos.
- Resolvedor **puro** → tests unitarios rápidos y robustos (Art. III).

### Negativas / costos
- **Actualizar harnesses de test** existentes (`settings_navigation_test`, `quick_add_*_test`,
  `widget_test`) para incluir delegates → trabajo adicional acotado y cubierto en el plan (§8.4).
- **Alineación de `intl`** con la versión de Flutter instalada (ajuste de dependencias, no lógica).
- **Rebuild** del árbol al cambiar idioma (barato; mitigado por router estable).
- **Borde de fase (a/b)**: en el Dashboard, las tarjetas de insight/comparativos y el saludo de perfil
  siguen en español hasta la fase (b). Es un borde **deliberado** por acotamiento; se documenta para no
  confundirlo con regresión.

### Neutrales
- Se versionan los archivos generados (`synthetic-package: false`) para CI determinista.

---

## 5. Trazabilidad

- Requisitos: `spec.md` FR-001…FR-012, SC-001…SC-007.
- Implementación: `plan.md` §3–§9.
- Tests: `plan.md` §8 (resolver, default, carga es/en, live-switch, Auto, guardián no-hardcode).
- Constitución: `plan.md` §10 (Art. III/IV/V/VI).

---

## 6. Notas de alcance

- **Sin RTL**: `supportedLocales = [es, en]` (ambos LTR); no se añade lógica de dirección.
- **Sin otros idiomas**: solo español e inglés.
- **Art. V**: este cambio **no** toca cálculo monetario; `intl` se usa solo para textos de presentación
  (el dinero sigue con las utilidades Decimal existentes).
- **Fase (b)**: resto de pantallas y textos → spec aparte; ver `plan.md` §13.
