# Spec: Ajuste de contenido de los menús de nivel (018)

**Branch**: `018-niveles-menus` · **Risk**: P2 (navegación) · **Created**: 2026-12-12

## Contexto
Tras v1.1.82 (hubs Nivel 101 / Nivel Pro), el usuario fijó el contenido exacto de
cada menú y el layout (ya correcto): `Consumo · Nivel 101 · Inicio · Nivel Pro · Ajustes`.

## Cambios
- **Nivel 101** (bottom-sheet): **Presupuestos · Metas · Suscripciones** (se retira Préstamo).
- **Nivel Pro** (bottom-sheet): **Préstamos · Mi Retiro · Inversiones · QR** (en ese orden).
- **Ajustes → Funciones Básicas**: se alinea con Nivel 101 → **Presupuestos · Metas · Suscripciones**
  (Préstamo pasa a "Funciones Avanzadas" / Nivel Pro, donde ya está Préstamos/Deudas).

## Success Criteria
- Tests de hubs actualizados (Nivel 101 sin "Préstamo"; Nivel Pro con Préstamos/Mi Retiro/Inversiones/QR).
- Navegación de Ajustes (N6) refleja el set actualizado.
- analyze limpio · suite verde · l10n verde · format limpio.

## Out of Scope
- Cambios de layout de la barra (ya fijado) ni de las pantallas destino.
