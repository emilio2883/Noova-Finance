# Feature Specification: UX de vistas restantes (Search, Recurring, Metas, Captura)

**Feature Branch**: `016-ux-vistas-restantes` · **Risk**: P3 (presentación + tests) · **Created**: 2026-12-11

## Contexto
Continuación del estándar PR #1 aplicado a Quincenal (#3) y Charts (#14). Se
cubren las vistas restantes: **Search**, **Recurring**, **Metas (Goals)** y
**Captura**. `Import` y `Ajustes` ya cumplen el estándar (no renderizan dinero;
i18n en su lugar) → sin cambios de código (verificado).

## Alcance (aditivo, sin rediseño)
- **FR-001**: cifras monetarias con `FontFeature.tabularFigures()` en Search
  (tile), Recurring (comprometido, regla, próxima) y Metas (resumen, tarjeta,
  aportes, plan mensual, requerido por período).
- **FR-002**: estado de carga con skeleton de lista (`ListSkeleton` reutilizable)
  en Search, Recurring, Metas y Captura (inbox), en vez de spinner genérico.
- **FR-003**: `ErrorState` en Search y Recurring (Recurring además evita el
  `snap.data!` que crasheaba si el load fallaba).
- **FR-004**: `EmptyState` compartido en Metas (antes bloque inline).
- **FR-005**: sin literales nuevos sin l10n (claves `searchLoadError`,
  `recurringLoadError`); guardián verde.
- **FR-006**: sin cambios en `Decimal`/`int bps`, schema ni CI/firma.

## Success Criteria
- `flutter analyze` limpio · `flutter test` (suite completa) verde · guardián l10n
  verde · `dart format` limpio.
- Release APK publicado por el push a `main`.

## Out of Scope
- Rediseño; cambios en lógica de datos; Import/Ajustes (ya conformes).
