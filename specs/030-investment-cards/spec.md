# Spec 030 — Inversiones y Portafolio: quitar histórico y unificar formularios

**Branch**: `feat/030-investment-cards` · **Risk**: P2 (UI)

## FR-001 — Eliminar la tarjeta “Histórico de valor”
- Quitar `_HistoryCard` de `investments_screen.dart`.
- No eliminar las utilidades de histórico que siguen usadas por datos/pruebas; solo se retira la superficie de UI.

## FR-002 — Formato consistente en registro de dividendo y venta
- Los formularios de **Registrar dividendo** y **Registrar venta** deben usar el mismo patrón visual que las otras hojas del proyecto: `showModalBottomSheet` con `useSafeArea`, contenido desplazable, título con la tipografía de sección y campos con `InputDecoration` del tema.
- Mantener la lógica existente de creación de transacciones y recurrencia.
- Validar monto/cantidad/precio antes de cerrar la hoja; no cerrar con datos inválidos.
- No introducir literales nuevos hardcodeados; usar `AppLocalizations` o `tr()`.

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` únicamente en archivos tocados · PR + CI.
