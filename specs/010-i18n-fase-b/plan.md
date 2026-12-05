# Plan técnico — i18n fase (b): resto de pantallas → app 100% ES/EN

**Feature**: `010-i18n-fase-b`
**Spec fuente**: `specs/010-i18n-fase-b/spec.md`
**Fecha**: 2026-12-04 · **Rama de trabajo**: `main` (no se crea branch en FB-T1; solo docs en `specs/010-…/`)
**Estado**: Draft de diseño (no implementado)
**ADR asociado**: `specs/010-i18n-fase-b/adr/ADR-010-formato-por-locale-y-frontera-i18n.md`
**HEAD de referencia**: `da3c6bc` (`git status` limpio al iniciar FB-T1).

> Documento del **cómo**. **No contiene código de producción.** La implementación se ejecuta en las
> tareas posteriores (FB-T2…) siguiendo este plan y TDD (Art. III). Esta tarea (FB-T1) **no toca `lib/`**,
> **no crea rama** y **no** toca keystore/CI/Obtainium.

---

## 1. Objetivo

Cerrar la i18n al **100 % ES/EN** externalizando el **resto** de superficies (~481 strings de interfaz en
36 archivos, 17 grupos) y el texto de usuario de **notificaciones y reporte PDF**, **reutilizando** la
infraestructura del Cambio 4 (`AppLocalizations`, `gen-l10n`, `localeModeProvider`, switch en vivo),
**sin** rehacerla, **sin** romper la fase (a), **sin** RTL y **preservando la exactitud monetaria**
(Art. V). Alcance/edge-cases/out-of-scope se heredan literalmente de `spec.md`.

---

## 2. Hallazgos de inspección (estado verificado, HEAD `da3c6bc`)

> `graphify` no está disponible en el entorno (no está en `PATH`; solo se menciona en `AGENTS.md`). El
> análisis de impacto se hizo por **inspección directa de `lib/` y `test/`** (recorrido completo de
> `lib/features/**` y `lib/shared/**`, más `lib/core`,`lib/data`,`lib/app.dart`). La implementación puede
> re-verificar con `graphify query/affected` si el binario está disponible.

| # | Zona | Hallazgo verificado |
|---|------|---------------------|
| 1 | `lib/app.dart` | `MaterialApp.router` **ya** declara `locale`, `supportedLocales`, `localizationsDelegates` y `onGenerateTitle` (fase a). **No requiere cambios** en fase (b): el idioma efectivo ya llega a todas las rutas. |
| 2 | `lib/core/locale_provider.dart`, `app_locale.dart` | `LocaleModeNotifier`/`localeModeProvider`/`resolveAppLocale` **ya** existen (fase a). Se reutilizan tal cual. |
| 3 | `lib/l10n/app_es.arb`/`app_en.arb` | Catálogos **existentes** (≈95 claves de fase a + `invLot*`). Fase (b) los **extiende**, no los reescribe. `gen-l10n` (`synthetic-package:false`, versionado). |
| 4 | `test/l10n/no_hardcoded_strings_test.dart` | Guardián **actual** limitado a una **lista de 10 archivos** de fase (a). Fase (b) lo **amplía a todo `lib/`** (§9). |
| 5 | `test/l10n/catalog_completeness_test.dart` | Test de **paridad/valores** de catálogo de fase (a). Se **extiende** a las claves nuevas. |
| 6 | `test/l10n/phase_a_render_test.dart`, `auto_test.dart`, `live_switch_test.dart` | Tests de render ES/EN, Auto y switch en vivo de fase (a). Sirven de **molde** para los de fase (b) (§9). |
| 7 | `test/support/l10n.dart` | Helper `wrapL10n(child,{locale})` que inyecta delegates. **Se reutiliza** en los tests nuevos. |
| 8 | `lib/core/utils/money_format.dart` | **`MoneyFormat.format` usa `abs.toDouble()`** con `NumberFormat('#,##0.00','en_US')` (formato fijo en-US). Debe hacerse **locale-aware y sin `double` en dinero** (§5, ADR-010). Utilidad **transversal** (usada en ~todas las pantallas) → archivo *hotspot*. |
| 9 | `lib/core/utils/decimal_utils.dart` | `DecimalUtils.fromBps(int)`/`tryParse` — base para formateo exacto; se reutiliza. |
| 10 | Pantallas y widgets del inventario | Ver §6. Contienen literales en español (Text/labelText/hintText/title/subtitle/tooltip/Semantics/snackbars/diálogos). |
| 11 | `lib/data/seed/default_categories.dart` | Nombres de **categoría semilla** en español → **datos** (no UI). Allowlist (ADR-010). |
| 12 | `lib/data/services/{csv_exporter,excel_exporter,excel_importer}.dart` | Cabeceras CSV y etiquetas Excel ('Total', nombres de hoja) → **formato de intercambio** (no UI). Allowlist. |
| 13 | `lib/data/services/recurring_generator.dart` | `description:'Generado automáticamente (recurrente)'` → **dato persistido** (no UI). Allowlist. |
| 14 | `lib/data/services/{pdf_exporter,notification_service}.dart` | Texto de usuario **fuera de pantalla** (PDF, notificaciones) → **se localiza** recibiendo `AppLocalizations`/`Locale` del llamador (§8). |
| 15 | `lib/data/services/backup_service.dart` | `FormatException('…')` en español → mensajes de **dominio**; la **UI** (`settings_data_screen`) los mapea a texto localizado (§8). No son posición de widget. |
| 16 | `lib/features/voice/voice_parser.dart` | **Léxico NLU en español** (palabras clave para entender comandos) → **no es UI**; no se traduce (limitación conocida, ADR-010). |
| 17 | `lib/features/settings/widgets/reminder_config.dart` | Widget **latente** (0 referencias; no montado) → fuera del inventario activo (spec Edge Cases). |
| 18 | `lib/features/investments/{investment_lot_editor_sheet,investment_lots_section}.dart` | **Ya** usan `AppLocalizations` (`invLot*`) → **excluidos**. |
| 19 | `git status` (baseline FB-T1) | Árbol limpio, `HEAD=da3c6bc`. Al terminar FB-T1 solo deben estar **sin trackear** los docs de `specs/010-…/`. |

### 2.1 Consecuencia de impacto

- Cambio **de presentación puro** (strings + formato de presentación) + parametrizar 2 servicios con
  `AppLocalizations`. **No** se toca lógica de negocio, cálculos, ni el esquema de datos.
- **Riesgo principal**: (a) `AppLocalizations.of(context)` en superficies nuevas rompe harnesses de test
  que no inyectan delegates → mitigación §9.3; (b) regresión de formato de dinero al hacerlo
  locale-aware → mitigación §5 + tests exactos; (c) tocar `money_format.dart` afecta **muchas**
  pantallas → se hace **temprano y con tests exhaustivos** (hotspot de un único dueño).
- **Se preserva** el `GoRouter` estable y el switch en vivo (sin cambios en `app.dart`/router).

---

## 3. Reutilización de la infraestructura del Cambio 4 (no rehacer)

| Pieza existente | Uso en fase (b) |
|---|---|
| `AppLocalizations` (`AppLocalizations.of(context)`) | Toda superficie nueva obtiene su texto de aquí. |
| `app_es.arb` / `app_en.arb` + `gen-l10n` | Se **añaden** claves nuevas; `flutter gen-l10n` regenera `app_localizations*.dart` (versionados). |
| `localeModeProvider` + `resolveAppLocale` + `app.dart` | Ya entregan `locale`/delegates a **toda** la app: no se toca. |
| `supportedLocales=[es,en]`, switch en vivo | Sin cambios; fase (b) solo reacciona al mismo `locale`. |
| `wrapL10n()` (`test/support/l10n.dart`) | Se usa en los tests de render nuevos. |
| Formato de dinero/fechas | Se **generaliza** `MoneyFormat` a locale-aware sin `double` (§5) — única utilidad transversal que muda. |

**Regla**: no se crea infraestructura paralela. Si una superficie necesita `AppLocalizations` sin
`BuildContext` (servicios), se **inyecta** como parámetro (§8), no se añade un singleton global.

---

## 4. Estrategia de claves ARB (naming / namespace por feature)

Convención **flat, camelCase, prefijo por feature** (coherente con fase a: `navXxx`, `settingsXxx`,
`quickAddXxx`, `dashXxx`). Un string por clave; las claves **no** se comparten entre features salvo el
bloque **`common*`** (ver abajo).

| Feature / zona | Prefijo(ns) | Ejemplos |
|---|---|---|
| auth/lock | `lock*` | `lockEnterPin`, `lockWaitSeconds` (además de `lockBiometric*` ya existentes) |
| budgets | `budget*` | `budgetEditorTitle`, `budgetPeriod`, `budgetSpentOfLimit` |
| categories | `categories*` | `categoriesTitle`, `categoryFormNew`, `categoryDeleteConfirm` |
| charts (resto) | `chart*`, `comparative*` | `chartTitle`, `chartSpendByCategory`, `comparativeTrendVsPrev` |
| dashboard (resto) | `dashInsight*`, `dashCatCard*`, `dashRecent*` | `dashInsightYearProfit`, `dashCatCardAddExpense`, `dashRecentEmpty` |
| goals | `goals*` | `goalsTitle`, `goalsNew`, `goalsContributeNeeded`, `goalsCount` |
| import | `import*` | `importTitle`, `importCompleted`, `importHistory` |
| investments (resto) | `inv*` (los lotes siguen `invLot*`) | `invTitle`, `invPortfolioValue`, `invRegisterDividend`, `invDeleteHolding` |
| onboarding | `onboard*` | `onboardWelcomeTitle`, `onboardStart`, `onboardProfileTitle` |
| quincenal (Consumo) | `quincenal*` | `quincenalTitle`, `quincenalRange`, `quincenalNoData` |
| recurring | `recurring*` | `recurringTitle`, `recurringNew`, `recurringUpcoming` |
| search | `search*` | `searchTitle`, `searchHint`, `searchNoResults` |
| settings hijas | `settingsGeneral*`, `settingsAppearance*`, `settingsInvestments*`, `settingsData*`, `settingsAbout*`, `pin*` | `settingsGeneralTitle`, `settingsDataExportExcel`, `pinNewTitle` |
| subscriptions | `subs*` | `subsTitle`, `subsNew`, `subsTotalMonthly` |
| transaction (detalle/otros) | `txn*` | `txnTitle`, `txnDeleteConfirm`, `txnSaveChanges` |
| voice (UI) | `voice*` | `voiceTitle`, `voiceListening`, `voiceMicDenied` |
| shared (resto) | `profile*`, `period*`, `fab*`, `errorState*`, `emptyState*` | `profileTitle`, `periodPrev`, `fabAddMove`, `errorStateRetry` |
| fuera de pantalla | `notif*`, `pdf*`, `appError*` | `notifBudgetTitle`, `pdfSuggestionsTitle`, `appErrorGeneric` |

### 4.1 Bloque `common*` (reutilización de textos repetidos)

Muchos literales se repiten en decenas de pantallas (`Guardar`, `Cancelar`, `Eliminar`, `Crear`,
`Buscar`, `Aplicar`, `Quitar`, `Cambiar`, `Editar`, `Cerrar`, `Limpiar`, `Volver`, `Sí`/`No`). Se
**consolidan** en un bloque `common*` (`commonSave`, `commonCancel`, `commonDelete`, `commonCreate`,
`commonSearch`, `commonApply`, `commonRemove`, `commonChange`, `commonEdit`, `commonClose`, `commonClear`,
`commonBack`, …) **reutilizado** por todas las features.

- **Efecto**: ≈481 **ocurrencias** se externalizan, pero el **nº de claves distintas** baja a ≈430–460
  (las repeticiones de botones comparten `common*`). Es coherente y reduce mantenimiento/ambigüedad.
- Si un matiz contextual exige otro texto (p. ej. "Guardar cambios" vs "Guardar"), se usa clave propia de
  feature (`txnSaveChanges`), no `commonSave`.

---

## 5. Localización de dinero y fechas — exactitud (Art. V) + locale

> Decisión completa en **ADR-010**. Resumen operativo:

### 5.1 Dinero (Art. V: exacto, **nunca** float)

Problema actual: `MoneyFormat.format` hace `abs.toDouble()` y usa un `NumberFormat` fijo `en_US`.

Diseño: `MoneyFormat` pasa a ser **locale-aware y libre de `double` para dinero**:

- Entrada: `int amountBps` (diezmilésimas) **o** `Decimal` (se deriva de `amountBps` con
  `DecimalUtils.fromBps`, **sin** pasar por `double`).
- Redondeo a 2 decimales con aritmética **exacta** (Decimal `round(scale:2)` o entera sobre bps).
- Se separan **parte entera** y **2 decimales** de forma exacta; la **agrupación de miles** y los
  **separadores** (miles/decimal) se obtienen de `intl` para el `locale` efectivo
  (`NumberFormat.decimalPattern(locale).symbols`), formateando **la parte entera como `int`** (exacta) y
  concatenando la fracción de 2 dígitos. **No** se llama `.format(double)` sobre el monto.
- Símbolo de moneda por locale (USD/PAB 1:1 → `$`), con la misma convención que hoy.
- API propuesta: `MoneyFormat.forLocale(Locale).amountBps(int)` / `.amount(Decimal)`; se conserva
  `MoneyFormat.format(Decimal)` como *fallback* `es` mientras migran las llamadas (deprecación interna).
- `compact()` y `percent()`: `percent` es una **razón** (no dinero); puede seguir numérico, pero si es
  trivial se migra a Decimal. `compact` (charts) puede mantener aproximación **solo** para display de
  gráfico, etiquetado como no-monetario.

**Test de exactitud (SC-005)**: para una tabla de montos (incl. negativos, cero, millones, fronteras de
redondeo) comprobar que `amountBps → formateado → parseado` reproduce **exactamente** el `Decimal`
original, y que el valor **no** cambia entre `es`/`en` salvo separadores/símbolo.

### 5.2 Fechas / números de UI

- Fechas de **interfaz**: formatear con `intl` según locale efectivo (`DateFormat.yMd(locale)` o el patrón
  corto equivalente), sustituyendo los `'${d.day}/${d.month}/${d.year}'` hardcodeados. ES ≈ `dd/MM/yyyy`,
  EN ≈ `M/d/yyyy`.
- **Excepciones (no localizar)**: fechas en **CSV/Excel export** (formato estable para round-trip) y
  claves de fecha internas. Se allowlistan.
- Helper propuesto: `AppDateFormat.of(locale).short(DateTime)`.

---

## 6. Mapa completo del inventario (pantalla → archivos → nº strings)

> Conteo medido por análisis de fuente a HEAD `da3c6bc`. **≈** indica margen de ±pocas unidades por
> interpolación/ternarios (el exacto se fija en T2). Se **excluyen** las 10 superficies de fase (a) y los
> 2 archivos `invLot*` ya localizados.

### 6.1 auth / lock — 1 archivo · 2
| Archivo | Strings | Notas |
|---|---|---|
| `lib/features/auth/lock_screen.dart` | 2 | `Ingresa tu PIN` + `Espera {n} s` (ternario; plural/placeholder). Los `lockBiometric*` ya están. |

### 6.2 budgets — 2 archivos · 30
| Archivo | Strings |
|---|---|
| `lib/features/budgets/budgets_screen.dart` | 25 |
| `lib/features/budgets/budget_editor_sheet.dart` | 5 |

### 6.3 categories — 1 archivo · 21
| Archivo | Strings |
|---|---|
| `lib/features/categories/categories_screen.dart` | 21 |

### 6.4 charts (resto) — 3 archivos · 26
| Archivo | Strings |
|---|---|
| `lib/features/charts/charts_screen.dart` | 14 |
| `lib/features/charts/comparatives_card.dart` | 9 |
| `lib/features/charts/comparatives.dart` | 3 |

### 6.5 dashboard (resto: insights/comparativas/tarjetas) — 4 archivos · 15
| Archivo | Strings |
|---|---|
| `lib/features/dashboard/insights.dart` | 7 |
| `lib/features/dashboard/widgets/category_dashboard_card.dart` | 5 |
| `lib/features/dashboard/widgets/recent_transactions.dart` | 2 |
| `lib/features/dashboard/providers/dashboard_provider.dart` | 1 (fallback `Categoría`) |

### 6.6 goals — 1 archivo · 37
| Archivo | Strings |
|---|---|
| `lib/features/goals/goals_screen.dart` | 37 |

### 6.7 import — 1 archivo · 14
| Archivo | Strings |
|---|---|
| `lib/features/import/import_screen.dart` | 14 |

### 6.8 investments (resto: screen + editor + acciones) — 3 archivos · 80
| Archivo | Strings |
|---|---|
| `lib/features/investments/investments_screen.dart` | 45 |
| `lib/features/investments/investment_editor_sheet.dart` | 21 |
| `lib/features/investments/investment_actions.dart` | 14 |

### 6.9 onboarding — 1 archivo · 14
| Archivo | Strings |
|---|---|
| `lib/features/onboarding/onboarding_screen.dart` | 14 |

### 6.10 quincenal (Consumo) — 1 archivo · 28
| Archivo | Strings |
|---|---|
| `lib/features/quincenal/quincenal_screen.dart` | 28 |

### 6.11 recurring — 2 archivos · 46
| Archivo | Strings |
|---|---|
| `lib/features/recurring/recurring_editor_sheet.dart` | 25 |
| `lib/features/recurring/recurring_screen.dart` | 21 |

### 6.12 search — 1 archivo · 18
| Archivo | Strings |
|---|---|
| `lib/features/search/search_screen.dart` | 18 |

### 6.13 settings (hijas + PIN) — 6 archivos · 77
| Archivo | Strings |
|---|---|
| `lib/features/settings/screens/settings_data_screen.dart` | 33 |
| `lib/features/settings/screens/settings_general_screen.dart` | 18 |
| `lib/features/settings/widgets/pin_setup.dart` | 12 |
| `lib/features/settings/screens/settings_investments_screen.dart` | 7 |
| `lib/features/settings/screens/settings_about_screen.dart` | 4 |
| `lib/features/settings/screens/settings_appearance_screen.dart` | 3 |

### 6.14 subscriptions — 1 archivo · 15
| Archivo | Strings |
|---|---|
| `lib/features/subscriptions/subscriptions_screen.dart` | 15 |

### 6.15 transaction (detalle/otros) — 2 archivos · 14
| Archivo | Strings |
|---|---|
| `lib/features/transaction/transaction_detail_screen.dart` | 11 |
| `lib/features/transaction/providers/transaction_provider.dart` | 3 (alertas de presupuesto) |

### 6.16 voice (UI) — 2 archivos · 29
| Archivo | Strings | Notas |
|---|---|---|
| `lib/features/voice/voice_create.dart` | 19 | Hojas de creación rápida disparadas por voz. |
| `lib/features/voice/voice_entry_sheet.dart` | 10 | UI de captura por voz. |
| *(excluido)* `voice_parser.dart` | 0 | Léxico NLU (no UI). |

### 6.17 shared (resto) — 4 archivos · 15
| Archivo | Strings |
|---|---|
| `lib/shared/widgets/profile_greeting.dart` | 8 |
| `lib/shared/widgets/period_selector.dart` | 4 |
| `lib/shared/ui/error_state.dart` | 2 |
| `lib/shared/widgets/noova_fab.dart` | 1 |

### 6.18 TOTAL

**17 grupos · 36 archivos · ≈481 strings de interfaz** (claves distintas ≈430–460 tras consolidar
`common*`).

### 6.19 Excluidos explícitos del inventario
- Fase (a): las 10 superficies (§spec) + `settings/settings_screen.dart`, `settings/screens/settings_language_screen.dart`.
- Ya localizados: `investment_lot_editor_sheet.dart`, `investment_lots_section.dart`.
- No-UI / no montado: `voice_parser.dart` (NLU), `settings/widgets/reminder_config.dart` (latente),
  `shared/ui/empty_state.dart`/`loading_state.dart`/`settings/widgets/settings_tiles.dart` (genéricos: reciben
  texto por parámetro; los **callers** se externalizan), `noova_logo.dart` (marca/assets).

---

## 7. Orden de implementación por feature (incremental, anti-regresión)

Se entrega **por feature**, cada una como cambio revisable/mergeable por separado (ramas/PR `P2`, salvo
que la revisión indique P1 por dinero). Regla: **primero lo transversal y de bajo riesgo**, luego las
pantallas grandes, luego las superficies fuera de pantalla.

**Fase 0 — cimientos (transversal, 1 PR):**
1. `MoneyFormat`/`AppDateFormat` locale-aware (double-free) + tests de exactitud (Art. V). ★ *Hotspot*.
2. Bloque `common*` en ARB + helper `wrapL10n` reutilizado; ampliar guardián/paridad a esqueleto.
3. Harness de tests actualizado (delegates) donde falte.

**Fase 1 — bajo riesgo / hojas pequeñas:** settings hijas (General/Apariencia/Inversiones/Acerca) +
`pin_setup`, `onboarding`, `import`, `subscriptions`, `search`, `auth/lock`.

**Fase 2 — pantallas medianas:** `categories`, `budgets`, `charts (resto)` + `dashboard (resto)`,
`goals`, `recurring`, `transaction (detalle)`, `shared (resto: greeting/period/fab/error)`.

**Fase 3 — pantallas grandes / mayor superficie:** `investments (resto)`, `quincenal`, `voice (UI)`.

**Fase 4 — superficies fuera de pantalla:** `notification_service` + `pdf_exporter` (inyección de
`AppLocalizations`); mapeo de errores de `backup_service` en UI.

**Fase 5 — cierre:** guardián ampliado a **todo `lib/`** en verde + paridad de catálogo 100 % + suite
completa verde + `flutter analyze` 0. Actualización de ADR/changelog por el orquestador.

> Justificación del orden: `money_format`/`common*` afectan a muchas pantallas → primero y con tests; las
> features grandes al final para que su PR sea el más revisado; las fuera de pantalla al final por su
> acoplamiento por inyección.

---

## 8. Superficies fuera de pantalla (localizar sin acoplar a widgets)

| Archivo | Texto | Strings (est.) | Decisión |
|---|---|---|---|
| `lib/data/services/notification_service.dart` | Títulos/cuerpos de notificaciones locales | ≈8 | **Localizar**: recibir `AppLocalizations` (o `Locale`) al programar; claves `notif*`. Reprogramar al cambiar idioma si el flujo lo permite. |
| `lib/data/services/pdf_exporter.dart` | Prosa del reporte (resumen, sugerencias, labels de tabla) | ≈28 | **Localizar**: `buildReport(..., AppLocalizations l10n)`; claves `pdf*`; **montos con `MoneyFormat` exacto por locale**. |
| `lib/core/router.dart` (`LockGate` error) | `Error: $e` | 1 | **Localizar**: `appErrorGeneric` (+ detalle opcional). |
| `lib/data/services/backup_service.dart` | `FormatException('…')` | 2 | **No** es UI: la UI (`settings_data_screen`) **mapea** a mensaje localizado; el servicio puede conservar mensajes técnicos (no posición de widget). |
| `lib/data/services/{csv_exporter,excel_exporter,excel_importer}.dart` | Cabeceras CSV, 'Total', nombres de hoja, palabras de detección | — | **No localizar** (formato de intercambio). Allowlist. |
| `lib/data/seed/default_categories.dart` | Nombres de categoría semilla | ≈30 | **No localizar** (datos). Allowlist. |
| `lib/data/services/recurring_generator.dart` | `'Generado automáticamente (recurrente)'` | 1 | **No localizar** (dato persistido). Allowlist. |
| `lib/features/voice/voice_parser.dart` | Léxico de comandos español | — | **No localizar** (NLU). Allowlist. |

**Patrón de inyección** (evita singleton global y mantiene testeabilidad): los servicios que producen
texto de usuario reciben `AppLocalizations l10n` (o `Locale locale`) **como parámetro** desde su llamador
de UI (que sí tiene `context`). En tests se inyecta `lookupAppLocalizations(Locale('es'|'en'))` →
determinista. Esto mantiene los servicios de dominio libres de `BuildContext` (Art. IV/VI).

---

## 9. Plan de tests (TDD: rojo → verde)

Todos con `flutter_test`, deterministas y **offline**.

### 9.1 Catálogo — paridad y valores (`test/l10n/catalog_completeness_test.dart` — extender)
- Extender el test existente a **todas las claves nuevas**: por feature, `es.Xxx` y `en.Xxx` no vacíos;
  para claves con placeholder, verificar el formateo con valores de ejemplo; para plurales, verificar
  `=0/=1/other` en ambos idiomas. **SC-003**.
- Test de **paridad de conjuntos de claves**: `keys(es) == keys(en)` (evita claves huérfanas). Puede
  implementarse leyendo ambos `app_*.arb` como JSON en el test.

### 9.2 Render ES/EN por pantalla (`test/l10n/phase_b_render_test.dart` — nuevo)
Molde de `phase_a_render_test.dart` + `wrapL10n`. Por **cada** grupo/pantalla del inventario (o
representativa con harness mínimo y fakes de repos ya usados en fase a):
- Pumpear en `Locale('es')` → assert presencia de textos ES clave (p. ej. goals 'Metas de ahorro',
  'Nueva meta'; budgets 'Presupuestos'; import 'Importar Excel'; settings General 'General').
- Pumpear en `Locale('en')` → assert textos EN ('Savings goals', 'Budgets', 'Import Excel', …).
- Assert que el conjunto de `Text` renderizado **cambia** entre idiomas (no queda ES en EN). **SC-001**.
- Cobertura: 17 grupos; las pantallas que requieran datos se montan con los fakes de la suite existente.

### 9.3 Switch en vivo extendido (`test/l10n/live_switch_test.dart` — extender)
- Tras cambiar `localeModeProvider` a `en`, verificar que **una pantalla de fase (b)** (además de la nav
  de fase a) pasa a inglés **sin reiniciar**. **SC-004**.
- **Actualizar harnesses**: cualquier test que pumpee pantallas de fase (b) debe envolver con
  `wrapL10n`/inyectar `localizationsDelegates`. Revisar `test/features/**` (p. ej. navegación de
  Ajustes, tests de budgets/goals/import/investments/voice) y añadir delegates donde falten (§2.1 a).

### 9.4 Guardián ampliado — "cero strings de interfaz hardcodeados en `lib/`"
(`test/l10n/no_hardcoded_strings_test.dart` — reescribir el alcance)
- **Alcance**: iterar **todo** `lib/**/*.dart` **excepto** `lib/l10n/**` y `*.g.dart`.
- **Detección**: por archivo, quitar comentarios; localizar literales en **posiciones de texto**
  (`Text('…')`, `labelText|hintText|helperText|errorText|prefixText|suffixText|tooltip|title|subtitle|label|semanticLabel: '…'`,
  `Semantics(label: '…')`) **y** literales posicionales pasados a widgets/helpers de texto conocidos; marcar
  como violación si `looksLikeVisibleProse` (contiene letras y no es interpolación pura `'${…}'`, ni ruta
  `'/…'`, ni identificador `ValueKey`, ni asset, ni marca).
- **Allowlist** (ADR-010): archivos de datos/formato (`data/seed/default_categories.dart`,
  `data/services/{csv_exporter,excel_exporter,excel_importer}.dart`, `data/services/recurring_generator.dart`,
  `features/voice/voice_parser.dart`) y tokens no traducibles (`'Noova'`, `'0.00'`, prefijo `'$ '`).
- Falla con lista de `archivo:línea:literal`. **SC-002**.
- Complemento recomendado (render-based centinela): en `en`, capturar `Text.data` por pantalla y afirmar
  ausencia de centinelas españoles conocidos.

### 9.5 Formato de dinero/fechas (nuevo `test/l10n/money_date_locale_test.dart`)
- Exactitud: `amountBps → MoneyFormat.forLocale(...).amountBps → Decimal` **exacto** en tabla de montos
  (0, negativo, millones, redondeo .xx5, fronteras). **SC-005**.
- Locale: mismo monto en `es`/`en` cambia **solo** separadores/símbolo; el valor es idéntico.
- Fechas: `Date('2026-12-04')` en `es`/`en` produce el orden esperado; export/CSV mantiene formato estable.

### 9.6 Fuera de pantalla (nuevo `test/l10n/off_screen_l10n_test.dart`)
- `PdfExporter.buildReport(..., lookupAppLocalizations(Locale('en')))` contiene textos EN y montos
  exactos; con `es`, ES. **SC-007**.
- `NotificationService` genera título/cuerpo en el idioma del catálogo inyectado.

### 9.7 Matriz de trazabilidad
| Requisito | Test(s) |
|---|---|
| FR-001 / SC-001 (100 % pantallas) | §9.2 render por pantalla |
| FR-002 / SC-002 (cero hardcode) | §9.4 guardián ampliado |
| FR-003 / SC-003 (plurales/paridad) | §9.1 catálogo |
| FR-004 (reutilizar, no romper a) | §9.3 + suite l10n fase a verde |
| FR-005 (sin RTL) | `supportedLocales==[es,en]` (assert) |
| FR-006 / SC-005 (dinero exacto) | §9.5 |
| FR-007 / SC-007 (fuera de pantalla) | §9.6 |
| FR-008 (no traducir datos/formato) | allowlist §9.4 + revisión |
| FR-009 (tests) | §9.1–9.6 |
| FR-010 (offline) | no deps de red (revisión) |
| SC-006 (sin regresiones) | `flutter test` completo + `flutter analyze` 0 |

### 9.8 Arnés de verificación (por tarea de implementación)
`dart format` **solo archivos tocados** · `flutter analyze` (0 issues) · `flutter test` (suite completa
verde; sin romper los tests actuales de fase a). **No** formatear el repo completo.

---

## 10. Archivos a crear / modificar (por feature — para T2+)

> **Ningún archivo de `lib/` se toca en FB-T1.**

| Fase | Tipo | Ruta(s) |
|---|---|---|
| 0 | Modificar | `lib/core/utils/money_format.dart` (locale-aware, double-free), `lib/core/utils/app_date_format.dart` (nuevo) |
| 0 | Nuevo/Mod | `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb` (bloque `common*` + claves por feature), `app_localizations*.dart` (regen) |
| 0 | Modificar | `test/l10n/no_hardcoded_strings_test.dart` (alcance `lib/`), `test/l10n/catalog_completeness_test.dart` |
| 1 | Modificar | settings hijas (6 archivos), `onboarding`, `import`, `subscriptions`, `search`, `auth/lock` |
| 2 | Modificar | `categories`, `budgets`(2), `charts`(3), `dashboard/widgets/*` + `insights` + provider, `goals`, `recurring`(2), `transaction/transaction_detail_screen`, `shared/widgets/{profile_greeting,period_selector,noova_fab}`, `shared/ui/error_state` |
| 3 | Modificar | `investments`(3), `quincenal`, `voice/{voice_create,voice_entry_sheet}` |
| 4 | Modificar | `data/services/{notification_service,pdf_exporter}.dart`, `core/router.dart`, `settings/screens/settings_data_screen.dart` (mapeo errores) |
| — | Nuevo | `test/l10n/{phase_b_render_test,money_date_locale_test,off_screen_l10n_test}.dart` |
| — | Modificar | `test/features/**` harness (delegates) |

---

## 11. Constitution Check

| Artículo | Principio | Cumplimiento |
|---|---|---|
| **III — Test-First** | TDD no negociable | §9 define catálogo, render, guardián, dinero/fecha y fuera de pantalla **antes** de implementar; cada feature se desarrolla contra sus tests. |
| **IV — Simplicity/YAGNI** | Mínimo, sin abstracciones especulativas | Solo se añaden claves ARB + `common*`; una generalización puntual de `MoneyFormat`/`AppDateFormat`; inyección de `l10n` por parámetro (sin singleton global). Nada de nuevas dependencias. |
| **V — Dinero exacto (nunca float)** | `int amountBps`/`Decimal`; nunca `double` | §5.1: formateo **double-free**, locale-aware; redondeo Decimal/entero; tests de exactitud (SC-005). Se **retira** el `.toDouble()` de dinero del `MoneyFormat` actual. |
| **VI — UX Consistency** | Patrones consistentes | Reutiliza `AppLocalizations`/switch en vivo/patrón de catálogo de fase a; `common*` unifica textos de acción; formateo de dinero/fechas uniforme por locale. |
| **I/II — Offline/Privacidad** | Todo local, sin red | ARB/`intl`/`gen-l10n` son locales; sin analytics ni red. Se preserva offline-first. |

**Complexity Tracking**: sin violaciones nuevas. La única desviación aparente —no traducir datos
semilla/formato/léxico de voz— se justifica por la **frontera de localización** (ADR-010) y se documenta
como decisión de diseño, no como excepción constitucional.

---

## 12. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|---|---|---|
| Tocar `money_format.dart` afecta muchas pantallas | Alto (montos) | Se hace **primero**, con tabla de exactitud y revisión dedicada; fallback `es` mientras migra. ★hotspot. |
| `AppLocalizations.of(context)` sin delegates rompe harnesses de test | Alto (suite roja) | §9.3: envolver con `wrapL10n`; revisar `test/features/**`. |
| Literales en ternarios/argumentos de helpers no detectados por guardián | Medio (falsos verdes) | Guardián por **posición + prosa** con allowlist; complemento render-centinela; revisión en fase 5. |
| Duplicación masiva de claves (`Guardar`×N) | Medio (mantenimiento) | Bloque `common*` consolidado (§4.1). |
| Regresión de fase (a) o del switch | Alto | No se toca `app.dart`; suite l10n de fase a debe seguir verde; §9.3. |
| Servicios (PDF/notif) acoplados a `BuildContext` | Medio (testabilidad) | Inyección de `AppLocalizations`/`Locale` por parámetro; tests con catálogo inyectado. |
| Datos semilla/formato marcados como "faltante" | Bajo (falso positivo) | Allowlist explícita (ADR-010). |

---

## 13. Definition of Done (por tarea de implementación de fase b)

- [ ] Claves ARB nuevas en `app_es.arb`/`app_en.arb` (con placeholders/plurales), `gen-l10n` regenerado;
      paridad `es↔en` 100 % (§9.1).
- [ ] `MoneyFormat`/`AppDateFormat` locale-aware y **double-free**; tests de exactitud en verde (Art. V).
- [ ] Cada grupo del inventario renderiza su texto desde el catálogo en `es`/`en` (§9.2).
- [ ] Guardián **ampliado a todo `lib/`** en verde con la allowlist de la frontera (§9.4).
- [ ] Superficies fuera de pantalla (notif + PDF) localizadas vía inyección (§9.6).
- [ ] Datos semilla/formato/léxico de voz **no** traducidos (allowlist verificada).
- [ ] Sin cambios de lógica de negocio; `flutter analyze` 0 issues; `dart format` sin diffs en tocados;
      suite completa verde (incl. fase a).
- [ ] Sin RTL (`supportedLocales==[es,en]`); sin red; **sin tocar keystore/CI/Obtainium**.

---

## 14. Trazabilidad (spec ↔ plan ↔ ADR)

- Requisitos: `spec.md` FR-001…FR-011, SC-001…SC-007.
- Implementación: `plan.md` §3–§10.
- Decisiones: `adr/ADR-010-formato-por-locale-y-frontera-i18n.md` (D1 dinero exacto, D2 fechas/formatos,
  D3 frontera de localización, D4 naming/`common*`, D5 orden de features).
