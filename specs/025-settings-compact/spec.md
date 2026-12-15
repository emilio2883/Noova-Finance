# Spec 025 — Compactar configuraciones y restaurar heat map condicional

**Branch**: `025-settings-compact` · **Risk**: P3 (UI aditiva/ajuste visual)

## FR-001 — Inversiones: quitar switch de recordatorio
- Eliminar de la UI el switch “Recordarme actualizar el valor de las cuotas” (compartido y Ajustes). El campo `navReminderEnabled` se conserva por compatibilidad de datos/respaldo.

## FR-002 — Configuraciones compactas
- Las tarjetas de switches de **Inversiones y Portafolio** y **Préstamos y Deudas** usan filas de una sola línea, densidad compacta y sin subtítulos, para reducir altura.
- Se mantienen los mismos `ValueKey` y la sincronización entre feature y Ajustes.

## FR-003 — Heat map condicional como antes
- En Inicio, la tarjeta de próximos pagos/heat map solo se muestra si hay **pagos recurrentes configurados dentro de los próximos 7 días**; si no, no se muestra (se elimina el bloque vacío y la mezcla de cuotas de préstamos).

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` limpio. Release por tag.
