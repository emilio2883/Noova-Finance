# Plan técnico — Ajustes agrupados (Cambio 1 de 4)

**Feature**: `005-ajustes-agrupados`
**Spec fuente**: `specs/005-ajustes-agrupados/spec.md`
**Fecha**: 2026-12-03 · **Rama de trabajo**: `main` (no se crea branch; solo artefactos en `specs/005-…/`)
**Estado**: Draft de diseño (no implementado)
**ADR asociado**: `specs/005-ajustes-agrupados/adr/ADR-005-navegacion-ajustes.md`

> Documento de **cómo** construir la reorganización de Ajustes. **No contiene código de producción.**
> La implementación se ejecuta en la tarea posterior (C1-T2, `noova-ui`) siguiendo este plan y el
> ciclo TDD de la constitución. Esta tarea (C1-T1) **no toca `lib/`** ni crea ramas.

---

## 1. Objetivo

Reorganizar la pantalla **Ajustes** (hoy una lista plana de ~20 acciones repartidas en 8 rótulos sin
jerarquía real) en **seis grupos** con navegación de **un solo nivel** (pantalla raíz → subsección del
grupo), de modo que **cada ajuste existente quede accesible en ≤2 toques** **sin perder ninguna
función**, y reservando el grupo **Idioma** para el Cambio 4.

Alcance y out-of-scope se heredan literalmente de `spec.md` (§Alcance, §Out of Scope).

---

## 2. Hallazgos de inspección (estado actual del código)

`graphify` **no está disponible** en el entorno (no está en `PATH`; solo se menciona en `AGENTS.md:25`
como fuente de verdad deseada). El análisis de impacto se hizo por **inspección directa** de `lib/` y
`test/` con `ripgrep`/lectura de archivos. Resultados verificables:

| # | Archivo / zona | Hallazgo relevante (verificado) |
|---|----------------|---------------------------------|
| 1 | `lib/features/settings/settings_screen.dart` (549 líneas) | `SettingsScreen` (`ConsumerWidget`) construye **una única `ListView` plana** con secciones `DATOS · GESTIÓN · APARIENCIA · SEGURIDAD · VOZ · INVERSIONES · ACERCA DE · PELIGRO`. Es el **único** punto a reorganizar. |
| 2 | `settings_screen.dart:455-508` | `_InvestmentsSection` (privada): 2 `SwitchListTile` (mostrar inversiones / recordar cuotas) + `ListTile` a `/investments` (habilitado solo si `investmentsEnabled`). |
| 3 | `settings_screen.dart:510-548` | `_VoiceSection` (privada): `SwitchListTile` "Registro por voz" + `ListTile` "Probar registro por voz" **condicional** a `enabled`. |
| 4 | `settings_screen.dart:386-423` | `_backupStatusCard`: **indicador pasivo** (no accionable) con el último respaldo. |
| 5 | `settings_screen.dart:179-384` | Flujos de acción: `_export` (Excel), `_exportCsv`, `_exportPdf`, `_backup`, `_restore`, `_resetData`. Dependen de providers (`excelExporterProvider`, `csvExporterProvider`, `pdfExporterProvider`, `backupServiceProvider`, `settingsRepoProvider`, `isarProvider`). |
| 6 | `lib/features/settings/widgets/pin_setup.dart` | `PinSetupDialog`: configurar/cambiar/quitar PIN (US8). Se abre con `showDialog` desde el ítem "Seguridad". **No** hay UI de biometría (solo se limpia `biometricEnabled` al quitar PIN). |
| 7 | `lib/features/settings/widgets/reminder_config.dart` | **`ReminderConfig` existe pero NO está montado en ninguna pantalla** (0 usos fuera de su definición). Es un recordatorio diario (US11) **latente**: hoy **no** es una función accesible de Ajustes → **no entra** en el inventario y no se debe "recuperar" en este cambio (ver §11). |
| 8 | `lib/core/router.dart:110-114` | Ruta `/settings` existente, `pageBuilder` → `NoTransitionPage(SettingsScreen())`. Router **plano** (todas las rutas son de primer nivel; no hay `ShellRoute` ni subrutas). |
| 9 | `lib/core/router.dart:36-52` | `redirect` global aplica guardas: lock, onboarding y `!investmentsEnabled` → `/dashboard`. **No se toca.** Las subrutas de Ajustes heredan estas guardas automáticamente (son rutas del mismo `GoRouter`). |
| 10 | `lib/shared/widgets/main_nav_bar.dart:66-72` | La pestaña "Ajustes" se resalta con `location.startsWith('/settings')` y navega con `context.go('/settings')`. **Ya soporta subrutas** `/settings/...` (siguen empezando por `/settings`). |
| 11 | `lib/core/theme_provider.dart` | `themeModeProvider` (`StateNotifier<ThemeMode>`); `setDark(bool)` persiste `themeMode` + `themeChoiceMade`. Es el control de "Modo oscuro". |
| 12 | `lib/data/models/app_settings.dart` | Persisten: `investmentsEnabled`, `navReminderEnabled`, `voiceEntryEnabled`, `reminderEnabled/Hour/Minute` (este último sin UI montada, #7), `themeMode`, `pinHash`, `biometricEnabled`. |
| 13 | `test/` | **No existe** ningún test de la pantalla Ajustes (0 archivos `*settings*`). Patrón de pump existente en `test/integration/notification_startup_test.dart` (pumpea `NoovaApp`, usa `buildRouter()`, `GoRouter.of`) y `test/features/auth/lock_screen_test.dart` (override de `settingsRepoProvider` con un fake). Base para el plan de tests (§8). |
| 14 | `git status` (baseline C1-T1) | Árbol **limpio**, `HEAD = a74266d`. Al terminar C1-T1 solo deben estar **sin trackear** los docs de `specs/005-ajustes-agrupados/`. |

### 2.1 Consecuencia de impacto (resumen)

- El cambio es **acotado a la capa de presentación/navegación**: se reescribe
  `settings_screen.dart` (hub) y se añaden pantallas hijas + rutas. **No** se tocan repositorios,
  modelos, servicios ni la lógica de negocio de ningún ajuste (los callbacks `_export`, `_backup`,
  etc. se **mueven** de sitio, no se reescriben).
- **Riesgo principal**: perder una función al reagrupar → mitigado por el **inventario completo** (§3)
  y la **prueba de navegación** FR-004/FR-015 (§8).
- **Reutilización**: `_InvestmentsSection`, `_VoiceSection`, `PinSetupDialog`, `_backupStatusCard` y
  los handlers existentes se **reubican** (se pueden convertir en secciones/widgets reutilizables),
  evitando duplicar lógica (Art. IV).

---

## 3. Inventario completo actual (Paso 0 — anti-pérdida de features)

Fuente: `lib/features/settings/settings_screen.dart` (HEAD `a74266d`). Se enumeran **todas** las
funciones/ajustes accionables actuales. Convención de conteo de toques: **desde la raíz de Ajustes**
(1 = abrir grupo, 2 = operar ajuste). El **indicador de respaldo** no es accionable (0 toques, pasivo).

| # | Sección actual | Ajuste / Función | Tipo | Acción / Destino actual | Líneas |
|---|---------------|------------------|------|--------------------------|--------|
| 1 | DATOS | Importar Excel | navegación | `context.push('/import')` | 44-50 |
| 2 | DATOS | Exportar a Excel | acción | `_export` (rango → .xlsx) | 51-57 / 179 |
| 3 | DATOS | Exportar CSV | acción | `_exportCsv` | 58-64 / 303 |
| 4 | DATOS | Exportar PDF (reporte) | acción | `_exportPdf` | 65-71 / 316 |
| 5 | DATOS | Respaldar datos | acción | `_backup` (.noova) | 72-78 / 329 |
| 6 | DATOS | Restaurar datos | acción | `_restore` (.noova) | 79-85 / 344 |
| 7 | DATOS | Buscar movimientos | navegación | `context.push('/search')` | 86-92 |
| 8 | DATOS | *(Indicador último respaldo)* | **pasivo** | `_backupStatusCard` | 43 / 386-423 |
| 9 | GESTIÓN | Categorías | navegación | `context.push('/categories')` | 94-100 |
| 10 | GESTIÓN | Presupuestos | navegación | `context.push('/budgets')` | 101-107 |
| 11 | GESTIÓN | Recurrentes | navegación | `context.push('/recurring')` | 108-114 |
| 12 | GESTIÓN | Suscripciones | navegación | `context.push('/subscriptions')` | 115-121 |
| 13 | APARIENCIA | Modo oscuro | interruptor | `themeModeProvider.setDark` | 123-133 |
| 14 | SEGURIDAD | Seguridad (PIN de acceso) | acción (diálogo) | `PinSetupDialog` | 135-144 |
| 15 | VOZ | Registro por voz | interruptor | `voiceEntryEnabled` | 521-535 |
| 16 | VOZ | Probar registro por voz *(cond. a #15)* | acción | `startVoiceEntry` | 536-542 |
| 17 | INVERSIONES | Mostrar Inversiones en Inicio | interruptor | `investmentsEnabled` | 468-481 |
| 18 | INVERSIONES | Recordarme actualizar el valor de las cuotas | interruptor | `navReminderEnabled` | 482-493 |
| 19 | INVERSIONES | Inversiones / Portafolio *(habilitado si #17)* | navegación | `context.push('/investments')` | 494-501 |
| 20 | ACERCA DE | Acerca de Noova Finance | acción (diálogo) | `showAboutDialog` (v1.1) | 150-163 |
| 21 | PELIGRO | Borrar todos los datos | acción destructiva | `_resetData` | 164-172 |

**Total: 20 funciones accionables (#1-7, #9-21) + 1 indicador pasivo (#8).**

> Nota: se listan **#1..21** por número de ítem; la cuenta de "ajustes accionables" es **20**
> (todos salvo el indicador pasivo #8). Este es el universo que la reorganización **debe** conservar
> íntegro (FR-004 / SC-002).

---

## 4. Estructura de grupos propuesta

Seis grupos de primer nivel (hub) → cada uno abre una **pantalla hija** con una **lista plana** de sus
ajustes (switches operados en la propia pantalla hija). Un solo nivel de profundidad garantiza ≤2
toques.

### 4.1 Hub `/settings` (lista agrupada del índice)

`SettingsHubScreen` (reescritura de `SettingsScreen`) muestra 6 filas de grupo (icono + título +
subtítulo + chevron). NO muestra switches inline: la uniformidad del patrón es deliberada (ADR-005).

| Grupo | Icono sugerido | Subtítulo | Ruta hija |
|-------|----------------|-----------|-----------|
| General | `Icons.tune` | Gestión, búsqueda, seguridad y voz | `/settings/general` |
| Apariencia | `Icons.palette_outlined` | Tema de la aplicación | `/settings/apariencia` |
| Inversiones/Portafolio | `Icons.trending_up` | Portafolio y recordatorios de cuotas | `/settings/inversiones` |
| Datos y respaldos | `Icons.backup_outlined` | Importar, exportar, respaldar y restaurar | `/settings/datos` |
| Idioma | `Icons.language` | Idioma de la aplicación | `/settings/idioma` |
| Acerca de | `Icons.info_outline` | Información y versión | `/settings/acerca` |

### 4.2 Contenido de cada pantalla hija (listas planas)

**`/settings/general` — `SettingsGeneralScreen`** (rótulos visuales no accionables entre bloques):

- *Gestión*: Categorías (`/categories`) · Presupuestos (`/budgets`) · Recurrentes (`/recurring`) · Suscripciones (`/subscriptions`)
- *Búsqueda*: Buscar movimientos (`/search`)
- *Voz*: Registro por voz *(switch)* · Probar registro por voz *(condicional)*
- *Seguridad*: Seguridad — PIN *(diálogo)*

**`/settings/apariencia` — `SettingsAppearanceScreen`**:

- Modo oscuro *(switch, `themeModeProvider`)*

**`/settings/inversiones` — `SettingsInvestmentsScreen`**:

- Mostrar Inversiones en Inicio *(switch)*
- Recordarme actualizar el valor de las cuotas *(switch)*
- Inversiones / Portafolio *(navegación a `/investments`, habilitado si #17)*

**`/settings/datos` — `SettingsDataScreen`**:

- *Estado*: indicador del último respaldo (pasivo, reutiliza `_backupStatusCard`)
- *Importar/Exportar*: Importar Excel (`/import`) · Exportar a Excel · Exportar CSV · Exportar PDF (reporte)
- *Copia de seguridad*: Respaldar datos · Restaurar datos
- *Zona de peligro*: Borrar todos los datos *(acción destructiva, con confirmación intacta)*

**`/settings/idioma` — `SettingsLanguageScreen`**:

- Aviso "Próximamente" (sin controles funcionales). Reservado para el Cambio 4.

**`/settings/acerca` — `SettingsAboutScreen`**:

- Acerca de Noova Finance *(diálogo, versión 1.1, offline)*

---

## 5. Decisión de navegación: pantallas hijas vs. expansibles

**Decisión (ADR-005): pantallas hijas (drill-down) de un nivel, una ruta por grupo bajo `/settings`,
con listas planas dentro de cada pantalla hija.** Se descartan los `ExpansionTile` como patrón
principal. Justificación resumida:

1. **Uniformidad (Art. VI)**: todos los grupos se comportan igual → modelo mental único.
2. **Testeabilidad determinista**: cada grupo es una ruta (`/settings/<grupo>`) verificable con
   `GoRouter` en widget tests (assert de `currentConfiguration.uri.path`).
3. **Escalabilidad sin romper la cota**: añadir ajustes a un grupo no crea profundidad anidada; el
   grupo crece en su lista plana. Un `ExpansionTile` dentro de otro produciría 3 toques.
4. **Retorno y deep-link**: el back regresa al hub; la URL refleja el grupo (coherente con go_router).
5. **Costo**: Apariencia (1 switch) pasa de 1 a 2 toques — aceptable dentro de la cota y compensado por
   consistencia.

Detalle completo (alternativas y consecuencias) en `adr/ADR-005-navegacion-ajustes.md`.

**Aritmética de toques (demostración ≤2):**

| Caso | Toque 1 | Toque 2 | Total |
|------|---------|---------|-------|
| Interruptor (p. ej. Modo oscuro) | Abrir grupo Apariencia | Operar el switch | **2** |
| Navegación (p. ej. Categorías) | Abrir grupo General | Tocar "Categorías" → abre `/categories` | **2** |
| Acción (p. ej. Exportar CSV) | Abrir Datos y respaldos | Tocar "Exportar CSV" → dispara flujo | **2** |
| Acción destructiva (Borrar datos) | Abrir Datos y respaldos | Tocar "Borrar todos los datos" → confirmación | **2** |
| Indicador pasivo (último respaldo) | Abrir Datos y respaldos | — (visible) | **0–1** |
| Idioma (reservado) | Abrir grupo Idioma | — (aviso) | **1** |

Ningún ajuste supera 2 toques. La regla de diseño que lo garantiza: **no anidar subsecciones dentro
de las pantallas hijas** (FR-006).

---

## 6. Tabla de mapeo completa (inventario → grupo → ubicación → toques)

| # | Ajuste actual | Tipo | Grupo destino | Ubicación (ruta / subsección) | Nº toques |
|---|---------------|------|---------------|-------------------------------|-----------|
| 1 | Importar Excel | navegación | Datos y respaldos | `/settings/datos` → `/import` | 2 |
| 2 | Exportar a Excel | acción | Datos y respaldos | `/settings/datos` | 2 |
| 3 | Exportar CSV | acción | Datos y respaldos | `/settings/datos` | 2 |
| 4 | Exportar PDF (reporte) | acción | Datos y respaldos | `/settings/datos` | 2 |
| 5 | Respaldar datos | acción | Datos y respaldos | `/settings/datos` | 2 |
| 6 | Restaurar datos | acción | Datos y respaldos | `/settings/datos` | 2 |
| 7 | Buscar movimientos | navegación | **General** | `/settings/general` → `/search` | 2 |
| 8 | *(Indicador último respaldo)* | pasivo | Datos y respaldos | `/settings/datos` (cabecera) | 0 |
| 9 | Categorías | navegación | General | `/settings/general` → `/categories` | 2 |
| 10 | Presupuestos | navegación | General | `/settings/general` → `/budgets` | 2 |
| 11 | Recurrentes | navegación | General | `/settings/general` → `/recurring` | 2 |
| 12 | Suscripciones | navegación | General | `/settings/general` → `/subscriptions` | 2 |
| 13 | Modo oscuro | interruptor | Apariencia | `/settings/apariencia` | 2 |
| 14 | Seguridad (PIN) | acción | General | `/settings/general` (diálogo PIN) | 2 |
| 15 | Registro por voz | interruptor | General | `/settings/general` | 2 |
| 16 | Probar registro por voz | acción (cond.) | General | `/settings/general` (si #15 activo) | 2 |
| 17 | Mostrar Inversiones en Inicio | interruptor | Inversiones/Portafolio | `/settings/inversiones` | 2 |
| 18 | Recordarme actualizar cuotas | interruptor | Inversiones/Portafolio | `/settings/inversiones` | 2 |
| 19 | Inversiones / Portafolio | navegación (cond.) | Inversiones/Portafolio | `/settings/inversiones` → `/investments` | 2 |
| 20 | Acerca de Noova Finance | acción | Acerca de | `/settings/acerca` (diálogo) | 2 |
| 21 | Borrar todos los datos | acción destructiva | Datos y respaldos | `/settings/datos` (zona de peligro) | 2 |
| — | *(Idioma — reservado)* | placeholder | Idioma | `/settings/idioma` (aviso) | 1 |

**Cierre anti-pérdida**: las **20 funciones accionables** (#1-7, #9-21) están mapeadas a un grupo y
quedan en **≤2 toques**; el indicador pasivo (#8) se conserva; el grupo Idioma se reserva. **No hay
ningún ajuste sin grupo.** Conteo por grupo: General = 8 (#7,9-12,14,15,16) · Apariencia = 1 (#13) ·
Inversiones = 3 (#17-19) · Datos = 7 (#1-6,21) · Acerca = 1 (#20) · Idioma = 0 funcional → **20**.

---

## 7. Rutas go_router (diseño)

Se **anidan** las subrutas bajo la ruta `/settings` existente (semántica padre→hijo; el back regresa al
hub). Alternativa aceptable para el implementador: declarar las seis rutas hijas como `GoRoute` de
primer nivel con path `/settings/<grupo>` (mismo resultado observable). Se prefieren **subrutas
anidadas** por claridad del árbol de navegación.

```
GoRoute(
  path: '/settings',
  pageBuilder: (c, s) => NoTransitionPage(child: SettingsHubScreen()),   // hub
  routes: [
    GoRoute(path: 'general',     builder: (c, s) => const SettingsGeneralScreen()),
    GoRoute(path: 'apariencia',  builder: (c, s) => const SettingsAppearanceScreen()),
    GoRoute(path: 'inversiones', builder: (c, s) => const SettingsInvestmentsScreen()),
    GoRoute(path: 'datos',       builder: (c, s) => const SettingsDataScreen()),
    GoRoute(path: 'idioma',      builder: (c, s) => const SettingsLanguageScreen()),
    GoRoute(path: 'acerca',      builder: (c, s) => const SettingsAboutScreen()),
  ],
)
```

- Navegación desde el hub: `context.push('/settings/<grupo>')`.
- Cada pantalla hija: `Scaffold` con `AppBar` (título = nombre del grupo; `leading` back automático
  por el `push`) y `bottomNavigationBar: MainNavBar(location: '/settings')` para mantener la pestaña
  "Ajustes" seleccionada (FR-014; `startsWith('/settings')` ya lo cubre, #10).
- Las guardas del `redirect` global (#9) siguen aplicando sin cambios.
- **Ruta raíz intacta**: `/settings` sigue existiendo con el mismo path (main_nav_bar la usa).

---

## 8. Plan de tests de navegación (widget)

Objetivo: demostrar FR-003 (≤2 toques), FR-001/FR-004 (6 grupos, sin pérdida) y FR-005/FR-013/FR-008
(Idioma, condicionales). Todo con `flutter_test` + `go_router`. **TDD: estos tests se escriben primero
(rojo) y la implementación los pone en verde.**

### 8.1 Infraestructura de test (patrones existentes)

- Pump del árbol real con `buildRouter()` y overrides de Riverpod mínimos (patrón de
  `test/features/auth/lock_screen_test.dart`): `settingsRepoProvider` con un **fake** que devuelve un
  `AppSettings` controlable (`investmentsEnabled`, `voiceEntryEnabled`, etc.), y los providers de
  export/backup solo si algún test los dispara (no en el camino de navegación).
- Helper `_pumpSettings(tester)`: pumpea `ProviderScope(overrides:[...], child: MaterialApp.router(routerConfig: buildRouter()))`, hace `router.go('/settings')` y `pump` estable.
- Helper `_path(router)` = `router.routerDelegate.currentConfiguration.uri.path` (patrón de
  `notification_startup_test.dart`).
- **Keys estables** para localizar sin acoplarse a textos: en el plan se fijan
  `ValueKey('settings_group_<grupo>')` para filas del hub y `ValueKey('settings_item_<ajuste>')` para
  cada ajuste (p. ej. `settings_group_datos`, `settings_item_export_csv`). La implementación debe
  aplicar estas keys.

### 8.2 Casos de prueba

| Test | Qué verifica | Cómo (resumen) |
|------|--------------|----------------|
| N1 · Hub con 6 grupos | FR-001 / SC-003 | Pump hub → `expect` presencia de las 6 filas por key/nombre; exactamente 6. |
| N2 · Grupo abre su hija | FR-002 | Para cada grupo: `tap(groupKey)` → `pump` → `expect(_path == '/settings/<grupo>')`. |
| N3 · ≤2 toques por ajuste (navegación) | FR-003 / SC-001 | Para los ajustes de navegación (#1,7,9,10,11,12,19): desde hub, `tap(grupo)`+`tap(item)` (2 toques) → `expect(_path == destino)`. Si requiriera un 3.er toque, el assert fallaría. |
| N4 · ≤2 toques por interruptor | FR-003 / FR-011 | Para #13,15,17,18: hub→grupo→`tap(item)` → `expect` cambio de valor del switch (fake repo mutado / estado del provider). 2 toques. |
| N5 · Acciones alcanzables en 2 toques | FR-003 | Para acciones (#2-6,14,20,21): hub→grupo→`tap(item)` → `expect` `find.byType(AlertDialog/DateTimeRangePicker…)` o llamada al fake (se puede espiar con un fake de exporter). Verifica que el ítem está a 2 toques. |
| N6 · Sin pérdida de features | FR-004 / SC-002 | Recorrer las 6 hijas y **recolectar** todos los labels/keys; `expect` que el conjunto == los 20 del inventario (§3/§6). Este test es la red anti-pérdida. |
| N7 · Grupo Idioma presente y reservado | FR-005 / SC-004 | `expect` grupo Idioma; abrir → `expect` texto "Próximamente" y **ausencia** de switch/selector funcional. |
| N8 · Condicional voz | FR-013 | Con `voiceEntryEnabled=false`: "Probar registro por voz" ausente/deshabilitado; con `true`: presente/habilitado. |
| N9 · Condicional inversiones | FR-008 | Con `investmentsEnabled=false`: fila "Inversiones/Portafolio" deshabilitada (no navega); con `true`: navega a `/investments`. |
| N10 · Retorno al hub | FR-012 | Dentro de un grupo → back (`tester.pageBack()` / `Navigator.pop`) → `expect(_path == '/settings')`. |
| N11 · Pestaña Ajustes seleccionada | FR-014 | Dentro de una hija → `expect` `MainNavBar` con `location` iniciando `/settings` (o el ítem "Ajustes" marcado). |
| N12 · Indicador de respaldo en Datos | (regresión #8) | En `/settings/datos` → `expect` el indicador del último respaldo visible. |

### 8.3 Matriz de trazabilidad

| Requisito | Test(s) |
|-----------|---------|
| FR-001 / SC-003 | N1 |
| FR-002 | N2 |
| FR-003 / SC-001 | N3, N4, N5 |
| FR-004 / SC-002 | N6 |
| FR-005 / SC-004 | N7 |
| FR-006 | N3/N4 (estructura: si hubiera anidamiento, se necesitaría 3.er toque) |
| FR-008 | N9 |
| FR-009 | N3 (#1-6), N5 (#2-6,21), N12 |
| FR-010 | N2/N6 (General) + N8 |
| FR-011 | N4 |
| FR-012 | N10 |
| FR-013 | N8 |
| FR-014 | N11 |
| FR-015 | Conjunto N1–N12 |

Verificación final (arnés del repo): `dart format` **solo** en archivos tocados · `flutter analyze`
(0 issues) · `flutter test` (suite completa en verde, sin romper los 114 tests actuales).

---

## 9. Archivos a crear / modificar (para la tarea de implementación C1-T2)

> **Ningún archivo de `lib/` se toca en esta tarea de planificación.**

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Modificar** | `lib/features/settings/settings_screen.dart` | Convertir en **hub** con 6 filas de grupo (keys `settings_group_*`). Conservar el helper `_section`/`_item` si sirve. |
| **Nuevo** | `lib/features/settings/screens/settings_general_screen.dart` | Lista plana de General (gestión, búsqueda, voz, PIN). Reutiliza `_VoiceSection`/`PinSetupDialog`. |
| **Nuevo** | `lib/features/settings/screens/settings_appearance_screen.dart` | Switch de modo oscuro (`themeModeProvider`). |
| **Nuevo** | `lib/features/settings/screens/settings_investments_screen.dart` | 2 switches + acceso a portafolio (reutiliza lógica de `_InvestmentsSection`). |
| **Nuevo** | `lib/features/settings/screens/settings_data_screen.dart` | Import/export/backup/restore + indicador + zona de peligro (reutiliza `_export`, `_backup`, etc. y `_backupStatusCard`). |
| **Nuevo** | `lib/features/settings/screens/settings_language_screen.dart` | Placeholder "Próximamente". |
| **Nuevo** | `lib/features/settings/screens/settings_about_screen.dart` | Acerca de (diálogo/versión). |
| **Modificar** | `lib/core/router.dart` | Añadir las 6 subrutas bajo `/settings` (§7). No cambiar ninguna ruta existente ni el `redirect`. |
| **Nuevo** | `test/features/settings/settings_navigation_test.dart` | Tests N1–N12 de §8. |
| *(posible)* | `lib/features/settings/widgets/*` | Extraer secciones reutilizables si reduce duplicación (opcional; respetar Art. IV). |

---

## 10. Constitution Check

| Artículo | Principio | Cómo lo cumple este plan |
|----------|-----------|--------------------------|
| **III — Test-First (NO NEGOCIABLE)** | Test rojo antes de código; TDD red-green-refactor | §8 define los widget tests **antes** de implementar: N1–N12 cubren grupos, ≤2 toques y ausencia de pérdida. La implementación se hace contra esos tests. |
| **IV — Simplicity & YAGNI** | Mínimo viable; sin abstracciones especulativas; máx. 3 pantallas de complejidad/iteración | Un hub + 6 pantallas hijas **delgadas** que **reutilizan** handlers/widgets existentes; no se añade lógica de negocio nueva ni state management nuevo. La jerarquía es de un nivel. Se descarta `ShellRoute` u otras abstracciones. (Las 6 hijas son contenedores de presentación, no "features" nuevas.) |
| **VI — UX Consistency** | Navegación consistente; patrones claros | Patrón único drill-down (ADR-005), retorno al hub, pestaña "Ajustes" seleccionada en subsecciones, cota ≤2 toques garantizada por diseño (no anidar). |
| **V — Data Integrity** | Decimal, nunca float | **No aplica**: no se toca dinero ni cálculos monetarios; solo se reubican accesos. (Se deja constancia para el revisor.) |
| **I/II — Offline/Privacidad** | Todo local | No se añade ninguna dependencia de red; solo reorganización de UI. |

**Complexity Tracking:** sin violaciones. El único punto de fricción potencial (Apariencia con 1
switch pasa a 2 toques) se resuelve a favor de la consistencia y se documenta en ADR-005; no requiere
excepción constitucional (sigue cumpliendo ≤2).

---

## 11. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| Perder una función al reagrupar | Alto (regresión funcional) | Inventario cerrado (§3) + test N6 que compara el conjunto accesible contra los 20 inventariados. |
| Superar 2 toques por anidar subsecciones dentro de una hija | Alto (rompe el objetivo) | Regla de diseño: un solo nivel; test N3/N4 exigen éxito con exactamente 2 toques. |
| Duplicar lógica de los handlers existentes | Medio (mantenibilidad) | **Mover** `_export/_exportCsv/_exportPdf/_backup/_restore/_resetData` y widgets (`_InvestmentsSection`, `_VoiceSection`, `_backupStatusCard`) a las hijas, no reescribirlos. |
| Subrutas que no resaltan la pestaña Ajustes | Medio (UX) | `location.startsWith('/settings')` ya lo cubre (#10); test N11. |
| Condicionales de voz/inversiones rotos al mover | Medio | Tests N8/N9 en ambos estados. |
| `ReminderConfig` latente se "cuele" como feature nueva | Bajo (scope creep) | Se declara **fuera de alcance** (§11.1): no se monta en este cambio. |
| Diferencias de texto/keys en tests frágiles | Bajo | Usar **keys estables** (`settings_group_*`, `settings_item_*`) definidas en §8.1. |

### 11.1 Función latente detectada (no es pérdida de features)

`lib/features/settings/widgets/reminder_config.dart` (`ReminderConfig`, recordatorio diario US11)
**existe pero no está montado** en Ajustes ni en ninguna pantalla (0 usos). Por tanto **no forma parte
del inventario de funciones accesibles** y este cambio **no** lo monta (Art. IV: no añadir features).
Se documenta para que, si el producto quiere exponerlo, se haga en una tarea aparte (ubicación natural
sugerida: grupo **General** o **Datos**, con su propio test).

---

## 12. Definition of Done (para C1-T2)

- [ ] `SettingsHubScreen` muestra exactamente los 6 grupos con keys `settings_group_*`.
- [ ] Seis pantallas hijas bajo `/settings/<grupo>` con listas planas y keys `settings_item_*`.
- [ ] Las **20 funciones accionables** del inventario están presentes y a **≤2 toques**; el indicador
      de respaldo y el grupo Idioma (placeholder) presentes.
- [ ] Condicionales de Voz (#16) e Inversiones (#19) preservados.
- [ ] `router.dart` con las 6 subrutas; `/settings`, `redirect` y rutas existentes intactas.
- [ ] Tests N1–N12 en verde; suite completa en verde (sin romper los 114 actuales).
- [ ] `flutter analyze` 0 issues; `dart format` sin diffs en archivos tocados.
- [ ] Sin cambios de lógica de negocio, sin red, sin tocar keystore/CI/Obtainium.
