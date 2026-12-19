# Spec 031 — Consumo: fechas, selección múltiple y edición de salario

**Branch**: `feat/031-consumo-adjustments` · **Risk**: P2 (UI) + P2 (datos de deducciones)

## FR-001 — Calendario en español
- En los date pickers del app, el encabezado de días debe mostrar `L M M J V S D` (miércoles con `M`, no `X`).
- Aplicar mediante un `MaterialLocalizations` español propio; no cambiar el locale de la app.

## FR-002 — Selección múltiple de movimientos
- En **Consumo → Movimientos**, mantener presionado un movimiento para entrar en modo selección y seleccionarlo.
- Mientras el modo está activo, tocar otro movimiento lo agrega/quita de la selección.
- Mostrar contador y acción **Eliminar**; confirmar antes de borrar en lote.
- Salir del modo con cancelar/cerrar; tocar fuera de selección no abre el detalle mientras se selecciona.
- Al borrar, actualizar la lista y el dashboard.

## FR-003 — Editar deducciones de salario
- En el detalle de una transacción de ingreso cuya categoría sea **Salario/Salary**, mostrar la sección **Deducciones de ley** con ISR, Seguro Social y Seguro Educativo.
- Cargar las deducciones existentes asociadas a la fecha del salario (por categoría/descripción) y permitir actualizarlas o eliminarlas.
- Al guardar el salario, persistir las deducciones como egresos con las categorías de deducción existentes (mismo comportamiento que el alta rápida).
- No duplicar deducciones al editar; importes en `Decimal`/bps.

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` en archivos tocados · PR + CI.
