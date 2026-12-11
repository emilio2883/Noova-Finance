# Plan de implementación: UX Quincenal

**Branch**: `014-ux-quincenal` · **Riesgo**: P3 · **Estrategia**: TDD (rojo→verde)

## Archivos a tocar

| Archivo | Cambio |
|---|---|
| `lib/core/utils/date_utils.dart` | `monthAbbr(DateTime, {languageCode})`; `quincenaLabel(date, {languageCode='es'})` delega en `monthAbbr`. |
| `lib/features/quincenal/quincenal_screen.dart` | Skeleton de carga; `EmptyState` en movimientos con CTA; `tabularFigures` en textos de dinero; eliminar `_monthNames` local y localizar la etiqueta de mes. |
| `test/core/utils/date_utils_test.dart` | Casos EN/ES para `monthAbbr` y `quincenaLabel`. |
| `test/features/quincenal/quincenal_screen_test.dart` | **Nuevo**: EmptyState + CTA; tabular en stats. |

## Decisiones de diseño

1. **EmptyState**: sólo la **lista de movimientos** (la de mayor valor: "lista
   vacía sin pista") pasa al `EmptyState` compartido con ícono
   `receipt_long_outlined`, título `l10n.quincenalNoMovements`, y CTA
   `l10n.commonAdd` que llama a `_openAdd`. Las tarjetas internas de desglose
   ("Sin datos en el periodo") se dejan compactas: un bloque de ícono grande
   dentro de una tarjeta de sección se vería desproporcionado (evita rediseño).
2. **Tabulares**: se agrega `fontFeatures: const [FontFeature.tabularFigures()]`
   a los `TextStyle` de dinero en `_stat`, `_CategoryBreakdown`, `_GroupedExpenses`
   (header e hijos), `_CompareCard`, `_MovementsSection._tile` y `_dayNet`.
   `FontFeature` lo exporta `package:flutter/material.dart` (sin import extra).
3. **Skeleton**: widget privado `_QuincenalSkeleton` con 3 bloques redondeados
   (cabecera, tarjeta de stats, filas) usando `surfaceContainerHighest`; sin
   texto (cero riesgo l10n). Se muestra mientras `connectionState == waiting`.
4. **Mes localizado**: `monthAbbr` con arreglos ES/EN (mismo enfoque determinista
   de `AppDateFormat`: sin inicializar datos de locale de `intl`). `quincenaLabel`
   gana parámetro opcional `languageCode` (default `'es'` → compatibilidad). El
   call-site del screen pasa `Localizations.localeOf(context).languageCode`.

## Estrategia de pruebas (TDD)

1. **RED**: escribir primero los tests de `date_utils` (EN/ES) y el widget test
   (EmptyState + tabular) → fallan contra el código actual.
2. **GREEN**: implementar utilidades y cambios de UI hasta que pasen.
3. **Harness de widget**: `ProviderScope` con `categoryRepoProvider` y
   `transactionRepoProvider` sobrescritos por fakes (`implements` + `getAll()`),
   `wrapL10n(..., theme: NoovaTheme.lightTheme)`, viewport alto
   (`physicalSize: Size(1200, 5000)`) para que el `ListView` construya la sección
   de movimientos.

## Gates de verificación

- `flutter analyze` → `No issues found!`
- `flutter test test/core/utils/date_utils_test.dart test/features/quincenal/quincenal_screen_test.dart`
- `flutter test test/l10n/no_hardcoded_strings_test.dart` (guardián l10n)
- (opcional) guardián de render l10n si toca superficies es/en.

## No-objetivos / salvaguardas

- No tocar CI, firma ni el pipeline de release.
- No cambiar firmas públicas usadas por otras pantallas (sólo se AÑADE un
  parámetro opcional a `quincenaLabel`).
- Merge a `main` dispara release → se confirma con el usuario antes de fusionar.
