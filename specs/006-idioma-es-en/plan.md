# Plan técnico — Idioma ES/EN (Cambio 4 de 4)

**Feature**: `006-idioma-es-en`
**Spec fuente**: `specs/006-idioma-es-en/spec.md`
**Fecha**: 2026-12-03 · **Rama de trabajo**: `main` (no se crea branch; solo artefactos en `specs/006-…/`)
**Estado**: Draft de diseño (no implementado)
**ADR asociado**: `specs/006-idioma-es-en/adr/ADR-006-i18n-y-switch-de-idioma.md`
**HEAD de referencia**: `05811de` (Cambio 1 mergeado). `git status` limpio al iniciar C4-T1.

> Documento del **cómo**. **No contiene código de producción.** La implementación se ejecuta en la
> tarea posterior (C4-T2, `noova-ui`) siguiendo este plan y el ciclo TDD (Art. III). Esta tarea (C4-T1)
> **no toca `lib/`**, **no crea rama** y **no** toca keystore/CI/Obtainium.

---

## 1. Objetivo

Entregar (a) un **selector de idioma real** en Ajustes (`Auto · Español · English`, **default Español**)
que **aplica en vivo y persiste**, y (b) la **infraestructura i18n** (ARB + `flutter_localizations`/
`intl`) que externaliza los textos de un conjunto **acotado y cerrado** de pantallas CORE (fase a),
dejando el resto para un spec aparte (fase b). Alcance/edge-cases/out-of-scope se heredan literalmente
de `spec.md`.

**Superficies de fase (a)** (10 archivos, definidos en `spec.md` §"Alcance de la fase (a)"):
`main_nav_bar.dart` · `settings_screen.dart` · `settings_language_screen.dart` ·
`dashboard_screen.dart` · `dashboard/widgets/saldo_card.dart` · `dashboard/widgets/utilidad_card.dart` ·
`transaction/quick_add_modal.dart` · `shared/widgets/amount_input.dart` ·
`shared/widgets/category_selector.dart` · `shared/widgets/date_picker_field.dart`.

---

## 2. Hallazgos de inspección (estado actual verificado, HEAD `05811de`)

> `graphify` **no está disponible** en el entorno (no está en `PATH`; solo se menciona en `AGENTS.md`
> como fuente deseada). El análisis de impacto se hizo por **inspección directa** de `lib/` y `test/`.
> La implementación puede re-verificar con `graphify query/affected` si el binario está disponible.

| # | Archivo / zona | Hallazgo relevante (verificado) |
|---|----------------|---------------------------------|
| 1 | `lib/app.dart` | `NoovaApp` (`ConsumerStatefulWidget`, con `WidgetsBindingObserver`) construye **`MaterialApp.router`** y solo `ref.watch(themeModeProvider)`. **No** declara `locale`, `localizationsDelegates` ni `supportedLocales`. Es el **único** punto donde se debe inyectar el locale y los delegates. |
| 2 | `lib/app.dart:11-16` | El comentario documenta dos invariantes que **este cambio debe preservar**: el **`GoRouter` es estable (se construye una vez)** para que cambiar tema no resetee navegación — cambiar idioma tampoco debe resetearlo (el `_router` es `final _router = buildRouter()`, se conserva). Además observa el ciclo de vida (`didChangeAppLifecycleState`). |
| 3 | `lib/core/theme_provider.dart` | Patrón canónico de "preferencia persistida + rebuild": `ThemeModeNotifier extends StateNotifier<ThemeMode>`, `_load()` lee `settingsRepoProvider`→`repo.get()`, `setDark()` persiste y actualiza `state`. **Este es el molde exacto** para el `LocaleModeNotifier`. |
| 4 | `lib/data/models/app_settings.dart` | `@collection` Isar `AppSettings` (id=0). Tiene `themeMode` (String) y `themeChoiceMade` (bool) como precedente de "preferencia String + flag de elección". **No** existe ningún campo de idioma. |
| 5 | `lib/data/models/app_settings.g.dart` | Generado por `build_runner`/`isar_generator`. **Añadir un campo exige regenerarlo** (ver §6). |
| 6 | `lib/data/repositories/settings_repo.dart` | `SettingsRepository.get()` devuelve `AppSettings()` nuevo si no hay registro; `update(s)` hace `put`. Patrón simple, sin migraciones explícitas. |
| 7 | `lib/data/providers.dart:62-65` | `settingsRepoProvider = FutureProvider<SettingsRepository>`. Base para leer/persistir el modo de idioma, igual que `theme_provider`. |
| 8 | `lib/features/settings/screens/settings_language_screen.dart` | **Placeholder del Cambio 1**: `Scaffold` con AppBar "Idioma", icono, "Próximamente" y texto. **No** tiene switches. **Se reemplaza** por el selector real (mantener `MainNavBar(location: '/settings')`). |
| 9 | `lib/features/settings/settings_screen.dart` | **Hub** de 6 grupos (`SettingsItemTile` con titulo+subtítulo). Títulos/subtítulos hardcodeados en español → externalizar. |
| 10 | `lib/shared/widgets/main_nav_bar.dart` | 5 pestañas con `label:` hardcodeado ('Consumo','Presupuestos','Metas','Ajustes') + `_CenterHome` (Semantics 'Inicio' / 'Inicio (mantén para voz)'). Todas LTR. |
| 11 | `lib/features/dashboard/dashboard_screen.dart` (483 l.) | Contiene en el mismo archivo widgets privados con strings: `_GlobalBudgetCard`, `_InsightsSection`, `_InsightCard`, `_GoalsSummary`, `_UpcomingPaymentsCard`, `_InvestmentsCards`. Se externalizan los **textos propios del archivo**; los que provienen de `buildInsights()` (`insights.dart`) quedan en fase (b) (ver §9 borde). |
| 12 | `lib/features/dashboard/widgets/saldo_card.dart` / `utilidad_card.dart` | Tarjetas de texto simple montadas directamente por el Dashboard; externalizar sus labels. |
| 13 | `lib/features/transaction/quick_add_modal.dart` (325 l.) | Modal de captura; múltiples `Text`/`InputDecoration`/`SnackBar` hardcodeados. Compone `AmountInput`, `CategorySelector`, `DatePickerField` (también con literales). |
| 14 | `lib/shared/widgets/{amount_input,category_selector,date_picker_field}.dart` | Widgets compartidos usados por QuickAdd; contienen literales visibles ('Categorías' hint, 'Sin categorías', 'Fecha', hint '0.00', prefijo '$ '). Se externalizan por ser parte de la superficie de captura. **Ojo**: también los usa `voice`/`transaction_detail`; localizarlos no los rompe. |
| 15 | `pubspec.yaml` | Dependencias actuales: `intl: ^0.19.0` (ya presente), `flutter_riverpod`, `go_router`… **No** está `flutter_localizations` (SDK). **No** hay `l10n.yaml` ni `generate: true`. `environment: sdk: ^3.6.2`. |
| 16 | `test/` | Tests existentes relevantes: `widget_test.dart` pumpea `NoovaApp`; `settings_navigation_test.dart` pumpea `MaterialApp.router` **sin delegates**; `quick_add_modal_draft_test.dart` / `_save_and_another_test.dart` pumpean `MaterialApp` **sin delegates**. Tras i18n, un `AppLocalizations.of(context)!` en widgets cubiertos **fallaría** en esos harness → deben incluir delegates (ver §8.4). |
| 17 | `git status` (baseline C4-T1) | Árbol **limpio**, `HEAD = 05811de`. Al terminar C4-T1 solo deben estar **sin trackear** los docs de `specs/006-idioma-es-en/`. |

### 2.1 Consecuencia de impacto

- Cambio **acotado a presentación + un nuevo campo de modelo**. No se tocan cálculos monetarios (Art.
  V), repositorios de dominio ni la lógica de negocio. `intl` ya está disponible.
- **Riesgo principal**: (a) romper el arranque/harness al introducir `AppLocalizations.of(context)` sin
  delegates en tests; (b) romper la compatibilidad de `AppSettings` al añadir el campo. Mitigaciones en
  §6 y §8.4.
- **Invariante a preservar** (#2): el `GoRouter` sigue siendo **estable** (`final _router = buildRouter()`
  se mantiene). Cambiar de idioma solo reconstruye `MaterialApp` con nuevo `locale`; **no** recrea el
  router ni resetea navegación (igual que el tema).

---

## 3. Arquitectura de locale (resolver puro + storage + provider + wiring)

Se replica el diseño de `theme_provider` para mantener consistencia (Art. VI) y testeabilidad (Art. III).

### 3.1 Modelo de dominio: `AppLocaleMode` (enum puro)

Nuevo archivo `lib/core/app_locale.dart` (puro, sin Flutter widgets):

```dart
enum AppLocaleMode { system, es, en }
```

- Serialización estable a/desde `String` para `AppSettings`:
  `'system' | 'es' | 'en'` (mismo estilo que `themeMode` `'dark'|'light'`).
- `AppLocaleMode.fromStorage(String?)` → `'en'`→`en`, `'system'`→`system`, **cualquier otro/`null`→`es`**
  (default Español seguro; cubre preferencia corrupta).

### 3.2 Resolver puro (testeable sin widgets)

```dart
// lib/core/app_locale.dart
Locale resolveAppLocale(AppLocaleMode mode, Locale systemLocale) {
  switch (mode) {
    case AppLocaleMode.es: return const Locale('es');
    case AppLocaleMode.en: return const Locale('en');
    case AppLocaleMode.system:
      final code = systemLocale.languageCode;       // 'es', 'en', 'fr'…
      return (code == 'en') ? const Locale('en')
           : (code == 'es') ? const Locale('es')
           : const Locale('es');                     // fallback español
  }
}
```

Regla: **resolución por `languageCode`** (ignora región: `en-US`→en, `es-MX`→es, `fr`→es). Es una
función pura → test unitario directo (SC-003).

### 3.3 Provider reactivo

Nuevo `lib/core/locale_provider.dart`, molde de `theme_provider.dart`:

- `LocaleModeNotifier extends StateNotifier<AppLocaleMode>`; estado inicial **`AppLocaleMode.es`**
  (default Español, **no** system) para evitar parpadeo a inglés cuando el sistema está en inglés.
  `_load()` lee `AppSettings.localeMode` (fromStorage) y ajusta el estado.
- `setMode(AppLocaleMode m)` persiste en `AppSettings` y actualiza `state`.
- `localeModeProvider = StateNotifierProvider<LocaleModeNotifier, AppLocaleMode>`.
- **Idioma efectivo**: se calcula en el `build` de `NoovaApp` combinando `localeModeProvider` con el
  locale del sistema (`View.of(context).platformDispatcher.locale`), mediante `resolveAppLocale(...)`.
  Para que **Auto** reaccione a cambios del sistema, `_NoovaAppState` ya es `WidgetsBindingObserver`:
  añadir `didChangeLocales(List<Locale>? locales)` → `setState(() {})` (rebuild barato; re-resuelve el
  locale). (Alternativa equivalente: un `Provider<Locale>` que lea `localeModeProvider`; el cálculo en
  `build` es suficiente y evita dependencias extra.)

> **Decisión live-switch** (ADR-006): el cambio se aplica **en vivo** porque el `MaterialApp` ya se
> reconstruye al cambiar `themeModeProvider`; añadir `ref.watch(localeModeProvider)` produce el mismo
> efecto para el idioma. **Persistencia** garantiza corrección tras reinicio de todos modos.

### 3.4 Wiring de `MaterialApp.router` (`lib/app.dart`)

En `_NoovaAppState.build`:

```dart
final mode = ref.watch(themeModeProvider);
final localeMode = ref.watch(localeModeProvider);
final system = View.of(context).platformDispatcher.locale; // o WidgetsBinding.instance.platformDispatcher.locale
final locale = resolveAppLocale(localeMode, system);
return MaterialApp.router(
  onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
  debugShowCheckedModeBanner: false,
  theme: NoovaTheme.lightTheme,
  darkTheme: NoovaTheme.darkTheme,
  themeMode: mode,
  locale: locale,                                            // <- idioma efectivo
  supportedLocales: AppLocalizations.supportedLocales,        // [es, en]
  localizationsDelegates: AppLocalizations.localizationsDelegates, // Material/Cupertino/Widgets + App
  routerConfig: _router,                                      // router estable, SIN recrear
);
```

- `title:` estático se sustituye por `onGenerateTitle` (título de app localizable); si se prefiere,
  mantener `title: 'Noova Finance'` (nombre de marca) — es aceptable por ser marca, pero
  `onGenerateTitle` es lo correcto para accesibilidad.
- **No** se recrea `_router`. Las guardas del `redirect` (`router.dart:42-58`) y las rutas se mantienen
  intactas.
- **Sin RTL**: `supportedLocales` solo `[es, en]`; no se añade lógica de dirección. (Opcionalmente
  `localeResolutionCallback` no es necesario: `supportedLocales` + `locale` explícito bastan.)

---

## 4. Estructura de i18n (ARB + `gen-l10n`)

Adoptamos **ARB + `flutter_localizations`/`intl`** (decisión en ADR-006; descartado `easy_localization`).

### 4.1 Dependencias (`pubspec.yaml`)

```yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.0        # ya presente; alinear a la versión que exija el SDK de Flutter instalado

flutter:
  generate: true       # habilita gen-l10n en build
```

> **Nota de alineación**: `flutter_localizations` (SDK) fija la versión de `intl` compatible con la
> versión de Flutter instalada. Si el SDK exige `intl` 0.20.x, **subir** `intl` en consecuencia (es un
> ajuste de dependencias, no lógica). T2 debe ejecutar `flutter pub get` y verificar que resuelve.

### 4.2 `l10n.yaml` (raíz del repo)

```yaml
arb-dir: lib/l10n
template-arb-file: app_es.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations
nullable-getter: false        # forzar no-null (uso `AppLocalizations.of(ctx)!`)
synthetic-package: false       # generar en lib/l10n/ (visible, versionable)
```

### 4.3 Árbol generado

```
lib/l10n/
├── app_es.arb                 # plantilla (español) + metadatos de placeholders
├── app_en.arb                 # traducción (inglés)
├── app_localizations.dart     # generado por gen-l10n (NO editar a mano)
├── app_localizations_es.dart  # generado
└── app_localizations_en.dart  # generado
```

- `supportedLocales` = `[Locale('es'), Locale('en')]` (orden: es primero como default de plantilla).
- Generación: `flutter gen-l10n` (o implícita en `flutter run/build` con `generate: true`). Los
  archivos generados **se versionan** (synthetic-package: false) para CI determinista y para que los
  tests no dependan de un paso de build previo.

### 4.4 Convención de claves (flat, con prefijo por superficie)

`navXxx` · `settingsHubXxx` · `langXxx` · `dashXxx` · `saldoXxx` · `utilidadXxx` · `quickAddXxx` ·
`amountXxx` · `categoryXxx` · `dateXxx`. Placeholders ICU (`{count}`, `{name}`, `{value}`) donde aplique.

---

## 5. Inventario de strings de fase (a) → claves ARB

> Esta tabla es el **contrato** entre spec y tests de cobertura (SC-007). Cada string visible de cada
> archivo cubierto debe mapear a una clave. Los valores ES/EN exactos los fija T2 en los ARB; aquí se
> fija la **clave** y el **sentido**.

### 5.1 `main_nav_bar.dart`
| Clave | ES (plantilla) | EN |
|-------|----------------|----|
| `navConsumo` | Consumo | Spending |
| `navPresupuestos` | Presupuestos | Budgets |
| `navInicio` | Inicio | Home |
| `navInicioLongPressHint` | Inicio (mantén para voz) | Home (hold for voice) |
| `navMetas` | Metas | Goals |
| `navAjustes` | Ajustes | Settings |

### 5.2 `settings_screen.dart` (hub)
| Clave | ES | EN |
|-------|----|----|
| `settingsTitle` | Ajustes | Settings |
| `settingsGroupGeneral` / `settingsGroupGeneralSub` | General / Gestión, búsqueda, seguridad y voz | General / Management, search, security & voice |
| `settingsGroupApariencia` / `...Sub` | Apariencia / Tema de la aplicación | Appearance / App theme |
| `settingsGroupInversiones` / `...Sub` | Inversiones/Portafolio / Portafolio y recordatorios de cuotas | Investments/Portfolio / Portfolio & installment reminders |
| `settingsGroupDatos` / `...Sub` | Datos y respaldos / Importar, exportar, respaldar y restaurar | Data & backups / Import, export, back up & restore |
| `settingsGroupIdioma` / `...Sub` | Idioma / Idioma de la aplicación | Language / App language |
| `settingsGroupAcerca` / `...Sub` | Acerca de / Información y versión | About / Info & version |

### 5.3 `settings_language_screen.dart` (selector — reemplaza placeholder)
| Clave | ES | EN | Notas |
|-------|----|----|-------|
| `langTitle` | Idioma | Language | AppBar |
| `langDescription` | Elige el idioma de la aplicación. | Choose the app language. | Texto superior |
| `langModeSystem` | Auto (seguir el sistema) | Auto (follow system) | Opción 1 |
| `langModeSpanish` | Español | Español | **endónimo** (igual en ambos) |
| `langModeEnglish` | English | English | **endónimo** (igual en ambos) |
| `langHelper` | Con «Auto» la app usa el idioma del sistema; si no es español ni inglés, usa español. | With "Auto" the app follows the system language; if it isn't Spanish or English, it uses Spanish. | Ayuda |

> Los **endónimos** (`Español`, `English`) tienen el mismo valor en ambos ARB: se declaran como claves
> para que el test guardián no los marque como hardcode, pero no cambian de idioma (convención).

### 5.4 `dashboard_screen.dart` (textos propios del archivo)
| Clave | ES | EN |
|-------|----|----|
| `dashViewAnalysisTooltip` | Ver análisis | View analysis |
| `dashLoadError` | No pudimos cargar tu dashboard. | We couldn't load your dashboard. |
| `dashSectionComparativas` | COMPARATIVOS | COMPARISONS |
| `dashSectionInsights` | INSIGHTS | INSIGHTS |
| `dashSectionUpcoming` | PRÓXIMOS PAGOS (7 DÍAS) | UPCOMING PAYMENTS (7 DAYS) |
| `dashGlobalBudget` | Presupuesto global | Global budget |
| `dashGlobalBudgetUsed` | {pct}% del presupuesto usado | {pct}% of budget used |
| `dashBudgetAlert` | {name}: {percent}% (límite {threshold}%) | {name}: {percent}% (limit {threshold}%) |
| `dashGoalsTitle` | Metas de ahorro | Savings goals |
| `dashGoalsCount` | {count} metas | {count} goals |
| `dashGoalsOf` | {saved} de {target} | {saved} of {target} |
| `dashGoalExceeded` | {name}: meta superada ({pct}%) | {name}: goal exceeded ({pct}%) |
| `dashGoalReached` | {name}: meta alcanzada (100%) | {name}: goal reached (100%) |
| `dashGoalAlmost` | {name}: {pct}% (¡casi!) | {name}: {pct}% (almost!) |
| `dashGoalProgress` | {name}: {pct}% | {name}: {pct}% |
| `dashInvestments` | Inversiones | Investments |
| `dashInvestmentValue` | Valor {value} | Value {value} |
| `dashInvestmentToday` | Hoy {value} | Today {value} |
| `dashNetWorth` | Patrimonio neto | Net worth |
| `dashCashInvestments` | Efectivo {cash} · Inversiones {inv} | Cash {cash} · Investments {inv} |

### 5.5 `dashboard/widgets/saldo_card.dart` y `utilidad_card.dart`
| Clave | ES | EN |
|-------|----|----|
| `saldoDisponible` | DISPONIBLE PARA GASTAR | AVAILABLE TO SPEND |
| `saldoTotal` | Saldo total: {value} | Total balance: {value} |
| `saldoPending` | Comprometido esta quincena: {value} | Committed this fortnight: {value} |
| `utilidadIngresos` | Ingresos | Income |
| `utilidadGastos` | Gastos | Expenses |
| `utilidadUtilidad` | Utilidad | Profit |
| `utilidadAhorro` | Incluye ahorro en metas: {value} | Includes savings in goals: {value} |

### 5.6 `quick_add_modal.dart`
| Clave | ES | EN |
|-------|----|----|
| `quickAddBanner` | Dijiste: "{text}" | You said: "{text}" |
| `quickAddExpense` | Gasto | Expense |
| `quickAddIncome` | Ingreso | Income |
| `quickAddDescLabel` | Descripción (opcional) | Description (optional) |
| `quickAddDescHint` | Ej. Supermercado, farmacia… | e.g. Grocery, pharmacy… |
| `quickAddRecurring` | Recurrente (cada mes) | Recurring (monthly) |
| `quickAddRecurringSub` | Se generará automáticamente cada mes | It will be generated automatically each month |
| `quickAddSaveAndAnother` | Guardar y otro | Save & another |
| `quickAddSaveAndAnotherSub` | Mantén la ventana abierta para seguir registrando | Keep the window open to keep registering |
| `quickAddSave` | Guardar | Save |
| `quickAddSavedNext` | Guardado. Registra el siguiente. | Saved. Register the next one. |

### 5.7 Widgets compartidos de captura
| Archivo | Clave | ES | EN |
|---------|-------|----|----|
| `amount_input.dart` | `amountHint` | 0.00 | 0.00 (formato, no traducible) + prefijo moneda `$ ` (no traducible) |
| `category_selector.dart` | `categoryHint` / `categoryEmpty` / `categoryError` | Categorías / Sin categorías / Error: {e} | Categories / No categories / Error: {e} |
| `date_picker_field.dart` | `dateLabel` | Fecha | Date |

> `amount_input` no contiene palabras traducibles (hint `0.00` y prefijo `$ ` son formato). Se deja
> const (no ARB) y se documenta como excepción "texto no traducible" en el test guardián (whitelist).

---

## 6. Persistencia: `AppSettings` + regen `.g.dart` + migración

### 6.1 Campo nuevo (aditivo)

`lib/data/models/app_settings.dart`:

```dart
/// Modo de idioma persistido: 'es' | 'en' | 'system'. Default 'es' (Español).
/// Auto (seguir el sistema) solo si el usuario lo elige explícitamente.
String localeMode;
```

- Constructor con default `this.localeMode = 'es'` (default **Español**, FR-002).
- **Coherencia de estilo**: igual que `themeMode` (String). No se usa enum Isar (evita mapeos).

### 6.2 Regeneración

`flutter pub run build_runner build --delete-conflicting-outputs` (o `dart run build_runner build`)
→ regenera `lib/data/models/app_settings.g.dart` con el nuevo `localeMode`.

### 6.3 Migración / compatibilidad Isar

- **Isar soporta cambios aditivos de esquema**: añadir una propiedad nueva **no** destruye datos
  existentes. Los registros antiguos, al leerse, exponen el **valor por defecto** de la propiedad
  (`'es'`) definido en el modelo generado → comportamiento = Español (compatible, FR-008).
- **No** se requiere `migration` destructiva, ni `clear()`, ni bump de versión de esquema con borrado.
  Se documenta como **migración aditiva**. (Si en la práctica `get()` devolviera un `AppSettings()`
  nuevo porque no hay registro, el default `'es'` también aplica.)
- **Verificación T2**: test que crea un `AppSettings` sin tocar `localeMode` y comprueba `== 'es'`; y
  test que carga una preferencia `'en'`, la persiste y la relee (persistencia).
- **`resetData`** (Ajustes→Datos): hoy resetea perfil/prefs. **Decisión**: `localeMode` **no** se
  resetea a la ligera salvo que el reset total lo incluya por coherencia "como nueva"; por defecto el
  reset de datos **no** debe cambiar el idioma elegido (evitar sorpresa). T2: si toca `_resetData`
  (archivo `settings_data_screen.dart`, **fase b**, no en alcance), se deja igual. **No** se modifica
  en este cambio.

### 6.4 Provider de lectura

`LocaleModeNotifier._load()`:

```dart
final repo = await _ref.read(settingsRepoProvider.future);
final s = await repo.get();
state = AppLocaleMode.fromStorage(s.localeMode);   // null/desconocido -> es
```

`setMode(m)`:

```dart
state = m;
final s = await repo.get();
s.localeMode = m.toStorage();
await repo.update(s);
```

---

## 7. Wiring en `main.dart` (contexto, sin cambios de lógica)

`main.dart` ya inicializa Isar, `SettingsRepository`, `AppFlags` y `runApp(ProviderScope(NoovaApp()))`.
**No** necesita cambios para el idioma: el `LocaleModeNotifier` lee `AppSettings` vía
`settingsRepoProvider` de forma perezosa, igual que el tema. (Opcional: pre-cargar el modo en `main` para
evitar un frame en español→preferido; no es necesario, el patrón del tema ya difiere la carga y es
aceptable.)

---

## 8. Plan de tests (TDD: rojo → verde)

Todos con `flutter_test`. **TDD estricto (Art. III): escribir tests primero.**

### 8.1 Unit — resolver y serialización (`test/core/app_locale_test.dart`)
| Test | Verifica |
|------|----------|
| `resolveAppLocale(es, *)` → `es` | modo Español fijo |
| `resolveAppLocale(en, *)` → `en` | modo English fijo |
| `resolveAppLocale(system, Locale('en'))` → `en` | Auto sigue sistema EN |
| `resolveAppLocale(system, Locale('es'))` → `es` | Auto sigue sistema ES |
| `resolveAppLocale(system, Locale('fr'))` → `es` | Auto fallback ES (**SC-003**) |
| `resolveAppLocale(system, Locale('en','US'))` → `en` / `es-419`→`es` | resolución por languageCode |
| `AppLocaleMode.fromStorage(null/'garbage')` → `es`; `'en'`→en; `'system'`→system | default seguro (**SC-002/US4**), serialización (**U3 edge**) |
| `toStorage()` round-trip | persistencia coherente |

### 8.2 Unit — default del modelo (`test/data/app_settings_locale_test.dart`)
- `AppSettings().localeMode == 'es'` (**SC-002**).
- (si aplica) leer `'en'`, `update`, re-`get` → `'en'` (persistencia con repo fake o Isar temporal).

### 8.3 Widget — carga es/en por pantalla cubierta (`test/l10n/phase_a_load_test.dart`)
Para **cada** superficie de fase (a) (o representativa con un harness mínimo):
- Pumpear en `Locale('es')` → assert presencia de los textos ES clave (p. ej. nav 'Consumo',
  'Ajustes'; hub 'Ajustes'; saldo 'DISPONIBLE PARA GASTAR'; quickadd 'Guardar').
- Pumpear en `Locale('en')` → assert presencia de los textos EN clave ('Spending','Settings',
  'AVAILABLE TO SPEND','Save'). → **SC-001 / SC-007**.
- Assert que el set de `Text` renderizado cambia entre idiomas (no queda el ES cuando es EN).

### 8.4 Widget — switch en vivo y Auto, y actualización de harness
- **Switch en vivo** (`test/l10n/live_switch_test.dart`): pumpear `NoovaApp` (o un shell con nav) con
  `localeModeProvider` override; cambiar el estado a `en`; `pump`; assert que la nav muestra 'Spending'/
  'Settings' **sin reiniciar**; volver a `es` → 'Consumo'/'Ajustes'. (**SC-001 / US1**)
- **Auto** (`test/l10n/auto_test.dart`): con `tester.binding.platformDispatcher.localeTestValue =
  const Locale('en')` y modo `system` → app en EN; con `fr` → ES. Limpiar con `clearLocaleTestValue()`.
  (**SC-003 / US5**)
- **Actualizar harnesses existentes** (obligatorio para no romper la suite): inyectar
  `localizationsDelegates: AppLocalizations.localizationsDelegates` y `supportedLocales:
  AppLocalizations.supportedLocales` (y `locale`) en:
  - `test/widget_test.dart` (pumpea `NoovaApp` → ya los tendrá por `app.dart`; verificar).
  - `test/features/settings/settings_navigation_test.dart` (`MaterialApp.router` sin delegates → añadir).
  - `test/features/transaction/quick_add_modal_draft_test.dart` y `..._save_and_another_test.dart`
    (`MaterialApp` sin delegates → añadir).
  - Cualquier otro harness que pumpee pantallas de fase (a).
  - **Recomendado**: create `test/support/l10n.dart` con un helper `wrapL10n(Widget, {Locale?})` para
    centralizar delegates y evitar repetir. (No rompe tests que no tocan pantallas cubiertas.)

### 8.5 Guardián — "sin strings hardcodeados" (`test/l10n/no_hardcoded_strings_test.dart`)
Test determinista que **lee el código fuente** de cada archivo de la fase (a) (`File('lib/…').readAsStringSync()`,
cwd = raíz del paquete bajo `flutter test`) y verifica:
- No hay literales de texto visibles pasados a constructores de texto (`Text('…')`, `Text("…")`,
  `labelText: '…'`, `hintText: '…'`, `title: '…'`, `subtitle: '…'`, `label: '…'`, `tooltip: '…'`,
  `helpText: '…'`) **que parezcan prosa en español** (p. ej. coincidencia con palabras/acentos) salvo:
  - **whitelist** explícita: endónimos `'Español'`, `'English'`; y textos no traducibles ya declarados
    (`'0.00'`, prefijo `'$ '`); símbolos/formatos.
- Alternativa complementaria (render-based, robusta): en `Locale('en')`, capturar todos los `Text.data`
  de cada pantalla y **afirmar ausencia** de un conjunto de *centinelas* españoles conocidos
  (p. ej. 'Consumo','Ajustes','Guardar','Gasto','Ingreso','Disponible','Presupuesto global','Fecha',
  'Categorías','Sin categorías','Próximos pagos','Metas de ahorro'). Si aparece un centinela en EN,
  hay un hardcode. (**SC-005**)
- Se documentan en `plan`/test las excepciones permitidas para que el guardián no dé falsos positivos.

> Decisión de implementación del guardián: T2 puede elegir (a) scan de fuente **o** (b) render-based por
> centinelas. Se exige **al menos una** de las dos; recomendado implementar (b) (más robusta ante
> refactors de formato) y, si es fácil, (a) como refuerzo. (SC-005 se cumple con cualquiera.)

### 8.6 Matriz de trazabilidad
| Requisito | Test(s) |
|-----------|---------|
| FR-001 (3 opciones) | §8.3 language screen (presencia de las 3 opciones por clave) |
| FR-002 / SC-002 (default ES) | §8.1, §8.2 |
| FR-003 / SC-001 (en vivo + persiste) | §8.4 live switch, §8.2 persistencia |
| FR-004 / SC-003 (Auto) | §8.1, §8.4 auto |
| FR-005 (i18n real, delegates) | §8.3, §8.4 (delegates) |
| FR-006 (LTR) | `supportedLocales == [es,en]` (assert en §8.1/§8.4); no hay RTL |
| FR-007 / SC-005 (sin hardcode) | §8.5 |
| FR-008 (persistencia/regen/migración) | §8.2 + build_runner en DoD |
| FR-009 (reactivo) | §8.4 live switch |
| FR-010 (tests) | §8.1–8.5 |
| FR-011 (offline) | no deps de red (revisión) |
| SC-006 (sin regresiones) | `flutter test` completo verde |

### 8.7 Arnés de verificación (obligatorio, de C4-T2)
`dart format` **solo archivos tocados** · `flutter analyze` (0 issues) · `flutter test` (suite completa
en verde, sin romper los **128** tests actuales). **No** formatear el repo completo.

---

## 9. Archivos a crear / modificar (para C4-T2)

> **Ningún archivo de `lib/` se toca en esta tarea de planificación.**

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Nuevo** | `l10n.yaml` | Config de `gen-l10n` (§4.2). |
| **Nuevo** | `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb` | Catálogos ES/EN (§5). |
| **Nuevo (gen)** | `lib/l10n/app_localizations*.dart` | Salida de `flutter gen-l10n` (versionada). |
| **Nuevo** | `lib/core/app_locale.dart` | `AppLocaleMode`, `resolveAppLocale`, (de)serialización. |
| **Nuevo** | `lib/core/locale_provider.dart` | `LocaleModeNotifier`, `localeModeProvider`. |
| **Modificar** | `pubspec.yaml` | `flutter_localizations` (SDK), `flutter: generate: true`, alinear `intl`. |
| **Modificar** | `lib/data/models/app_settings.dart` | Campo `String localeMode = 'es'`. |
| **Regen** | `lib/data/models/app_settings.g.dart` | `build_runner` tras el campo. |
| **Modificar** | `lib/app.dart` | `locale`, `supportedLocales`, `localizationsDelegates`, `onGenerateTitle`; `didChangeLocales`. |
| **Modificar** | `lib/shared/widgets/main_nav_bar.dart` | Strings → `AppLocalizations`. |
| **Modificar** | `lib/features/settings/settings_screen.dart` | Títulos/subtítulos hub → l10n. |
| **Modificar** | `lib/features/settings/screens/settings_language_screen.dart` | Reemplazar placeholder por selector (3 opciones) wireado a `localeModeProvider`. |
| **Modificar** | `lib/features/dashboard/dashboard_screen.dart` | Strings propios → l10n. |
| **Modificar** | `lib/features/dashboard/widgets/saldo_card.dart`, `utilidad_card.dart` | Strings → l10n. |
| **Modificar** | `lib/features/transaction/quick_add_modal.dart` | Strings → l10n. |
| **Modificar** | `lib/shared/widgets/category_selector.dart`, `date_picker_field.dart` | Strings → l10n (amount_input: solo excepción documentada de formato). |
| **Nuevo** | `test/core/app_locale_test.dart` | §8.1 |
| **Nuevo** | `test/data/app_settings_locale_test.dart` | §8.2 |
| **Nuevo** | `test/l10n/phase_a_load_test.dart` | §8.3 |
| **Nuevo** | `test/l10n/live_switch_test.dart`, `test/l10n/auto_test.dart` | §8.4 |
| **Nuevo** | `test/l10n/no_hardcoded_strings_test.dart` | §8.5 |
| **Nuevo (opcional)** | `test/support/l10n.dart` | helper de delegates para harness. |
| **Modificar** | `test/widget_test.dart`, `test/features/settings/settings_navigation_test.dart`, `test/features/transaction/quick_add_modal_*_test.dart` | añadir delegates/supportedLocales (§8.4). |

---

## 10. Constitution Check

| Artículo | Principio | Cómo lo cumple este plan |
|----------|-----------|--------------------------|
| **III — Test-First (NO NEGOCIABLE)** | Test rojo antes de código; TDD | §8 define primero unit (resolver/serialización), widget de carga es/en, live-switch, Auto y guardián; la implementación se hace contra esos tests. |
| **IV — Simplicity & YAGNI** | Mínimo viable; sin abstracciones especulativas; trazar a user story | i18n estándar de Flutter (ARB/`gen-l10n`) sin frameworks extra; **un** enum + **un** provider + **una** función pura (espejo de `theme_provider`). Fase (a) **acotada** a 10 archivos; el resto explícitamente diferido (fase b) — no se sobre-ingeniería ni se externaliza todo de golpe. |
| **VI — UX Consistency** | Patrones consistentes, sin sorpresas | Reutiliza el patrón exacto de tema (persistencia+provider+rebuild). Selector con 3 opciones claras y **default Español** predecible. Cambio en vivo coherente con el cambio de tema. Endónimos en el selector (convención). |
| **V — Data Integrity** | Decimal exacto, nunca float; saldos reconcilian | **No aplica al cálculo**: no se toca dinero, tasas ni saldos; solo **strings de UI** y un campo de preferencia. Se deja constancia explícita (no se introduce `double`; `intl` se usa solo para textos/formatos de presentación, no para dinero — el dinero sigue con `money_format`/Decimal). |
| **I/II — Offline/Privacidad** | Todo local; sin red | `flutter_localizations`/`intl`/ARB son **locales**, sin red. Sin analytics. Se preserva offline-first. |

**Complexity Tracking:** sin violaciones. No se requiere excepción. La única desviación aparente
(parcialidad del Dashboard a fase b) se justifica por acotamiento explícito del operador y se documenta
como borde de alcance, no como excepción constitucional.

---

## 11. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| Tests existentes rompen por `AppLocalizations.of(ctx)!` sin delegates | Alto (suite roja) | §8.4: añadir delegates a harnesses (`settings_navigation`, `quick_add_*`, `widget_test`) y helper `test/support/l10n.dart`. |
| `AppSettings` incompatible al añadir campo | Alto (pérdida de datos) | Migración **aditiva** Isar; default `'es'`; regen `.g.dart`; test de persistencia/migración (§6, §8.2). |
| `intl` vs versión de `flutter_localizations` | Medio (build rojo) | Alinear `intl` a lo que exija el SDK; `flutter pub get` en T2 (§4.1). |
| Cambio de idioma resetea navegación | Medio (UX) | `_router` sigue `final` (estable); cambiar locale solo reconstruye `MaterialApp` con `routerConfig` igual (§3.4, §2.1). |
| Strings "hardcodeados" residuales (falsos verdes) | Medio (objetivo) | Test guardián §8.5 (scan/centinelas) + revisión en C4-T3; tabla de claves §5 como contrato. |
| Borde Dashboard (insights/comparativos/saludo en ES al cambiar a EN) | Bajo (UX percibida) | Documentado como fase (b) (§1 nota, spec Edge Cases); no cuenta como regresión de este cambio. |
| Endónimos marcados como hardcode | Bajo (falso positivo) | Declarados como claves constantes en ARB + whitelist del guardián (§5.3). |
| `didChangeLocales` no dispara en tests | Bajo | Tests de Auto usan `localeTestValue` + re-pump explícito; el cálculo en `build` re-resuelve. |

---

## 12. Definition of Done (para C4-T2)

- [ ] Dependencias i18n en `pubspec.yaml` (`flutter_localizations`, `intl` alineado, `generate: true`);
      `l10n.yaml` creado; `flutter gen-l10n` genera `AppLocalizations` con `supportedLocales == [es,en]`.
- [ ] `AppSettings.localeMode` (default `'es'`) + `.g.dart` regenerado; migración aditiva verificada.
- [ ] `AppLocaleMode` + `resolveAppLocale` + `LocaleModeNotifier` + `localeModeProvider` implementados.
- [ ] `app.dart` inyecta `locale`, `supportedLocales`, `localizationsDelegates`, `onGenerateTitle`;
      router **estable**; `didChangeLocales` para Auto.
- [ ] Selector en `/settings/idioma`: **Auto · Español · English**, default Español, aplica en vivo y
      persiste.
- [ ] Las **10 superficies de fase (a)** externalizadas; guardián `no_hardcoded` en verde (SC-005).
- [ ] Tests §8.1–§8.5 en verde; harnesses existentes actualizados; **suite completa 128+ verde** sin
      regresiones.
- [ ] `flutter analyze` 0 issues; `dart format` sin diffs en archivos tocados.
- [ ] Sin cambios de lógica de negocio/monetaria; sin red; **sin tocar keystore/CI/Obtainium**; **sin
      commit** (lo hace C4-T3).
- [ ] `git status` al terminar C4-T2: solo artefactos de `specs/006-…/` sin trackear + cambios de `lib/`
      esperados (los commitea C4-T3).

---

## 13. Fase (b) — pendiente (fuera de este cambio)

Igual que `spec.md` §"Fase (b)". Recordatorio para el spec aparte: externalizar General/Apariencia/
Inversiones/Datos/Acerca; quincenal, presupuestos, metas, charts, categorías, buscar, recurrentes,
suscripciones, import, inversiones, detalle de transacción, voz, onboarding, lock; widgets del
Dashboard (`insights.dart`, `comparatives_card.dart`, `profile_greeting.dart`, `noova_fab.dart`,
tarjetas de categoría/histórico, `period_selector.dart`, `noova_logo.dart`); y todos los diálogos/
snackbars/`Semantics` de archivos no cubiertos en fase (a).
