# Feature Specification: Niveles de funciones (Nivel 101 / Nivel Pro) + reorganización de Ajustes

**Feature Branch**: `017-niveles-nav` · **Risk**: P2 (navegación/estructura) · **Created**: 2026-12-11

## Contexto
Reorganizar el acceso a funciones por **nivel**, con dos *hubs* en la barra
inferior que despliegan un menú de features, y espejar la estructura en Ajustes.

## Layout elegido (barra inferior = 5 tabs)
`Consumo · **Nivel 101** · [Inicio] · **Nivel Pro** · Ajustes`
(Los dos tabs que flanqueaban Inicio se convierten en hubs; Presupuestos y Metas
pasan a vivir dentro de Nivel 101 para no perder el acceso.)

## Requirements
- **FR-001**: Al tocar **Nivel 101** se abre un bottom-sheet con: Préstamo (/loans),
  Metas (/goals), Suscripciones (/subscriptions), Presupuestos (/budgets).
- **FR-002**: Al tocar **Nivel Pro** se abre un bottom-sheet con:
  Inversiones/Portafolio (/investments), Préstamos y Deudas (/loans), QR/CUFE
  (/receipts/qr), Mi Retiro (/retirement).
- **FR-003**: Cada hub resalta como activo cuando la ubicación pertenece a su grupo.
- **FR-004**: Ajustes — nuevo grupo **"Funciones Básicas"** (/settings/basicas) con
  Préstamo, Metas y Suscripciones (espejo de "Funciones Avanzadas" = Nivel Pro).
- **FR-005**: Ajustes → General: quitar el ítem **Suscripciones** y la sección
  **Finanzas/Préstamos** (ahora viven en Funciones Básicas / Nivel Pro).
- **FR-006**: i18n: claves `navNivel101`, `navNivelPro` (mismas en es/en); guardián
  l10n verde. Sin cambios en dinero/schema/CI/firma.

## Success Criteria
- Tests de widget: hubs abren su menú con los ítems; Funciones Básicas lista sus 3
  ítems; barra muestra Nivel 101 / Nivel Pro (es/en).
- `flutter analyze` limpio · suite completa verde · l10n verde · `dart format` limpio.

## Out of Scope
- Cambiar las pantallas de cada feature; lógica de datos; rediseño visual.
