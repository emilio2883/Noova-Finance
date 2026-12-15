# Spec 024 — Ajustes UX: Inversiones sincronizado, tarjeta Préstamos, ahorro→Meta, activos, Deuda por tipo y heat map

**Branch**: `024-ux-batch2` · **Risk**: P2 (UI/config; sin schema nuevo)

## FR-001 — Inversiones y Portafolio sincronizado
- Mismo patrón que Préstamos: `InvestmentsSettingsSection` compartido entre **Nivel Pro → Inversiones y Portafolio** y **Ajustes → Funciones Avanzadas → Inversiones y Portafolio**.
- Los switches “Mostrar Inversiones y Portafolio en Inicio” y “Recordarme actualizar el valor de las cuotas” visibles desde la feature y desde Ajustes.
- Nombre unificado: **Inversiones y Portafolio** (hub, AppBar, Ajustes).

## FR-002 — Tarjeta de configuración de Préstamos
- Los dos switches de Préstamos se agrupan en una tarjeta con título “Configuración de Préstamos”, icono y separador, en ambos puntos de entrada.

## FR-003 — Ahorro sugerido → Meta de Ahorro
- Las estrategias 50/30/20 y 60/25/15 separan la porción de **Ahorro** aunque no exista categoría de ahorro (`savingsTargetBps`).
- Tras aplicar una sugerencia, si hay ahorro sin categoría, se muestra “Ahorro sugerido: $X/mes” con botón **Crear Meta**, que crea una `SavingsGoal` recurrente mensual (target = aporte × meses, por defecto 12).
- El ingreso base de la estrategia es **editable** y se etiqueta “Ingreso base (neto)”: la distribución correcta es sobre el ingreso neto realmente recibido, no el salario bruto.

## FR-004 — Crear activo en Inversiones sin “Fondo (Valor de cuota)”
- En **creación** de activo solo se ofrecen `market` y `manual`; `nav` sigue disponible al editar activos existentes (no romper datos).

## FR-005 — Deuda por tipo dentro de Préstamos y Deudas
- La tarjeta “Deuda por tipo” se mueve del Inicio a la pantalla de Préstamos y Deudas, reemplazando “Deuda consolidada”.
- Incluye total, desglose por tipo (top 3) y equity de garantías.

## FR-006 — Heat map de próximos pagos en Inicio
- La tarjeta de próximos pagos se muestra siempre en Inicio (aunque no haya pagos, con mensaje “Sin pagos próximos…”).
- El heat map y la lista combinan reglas recurrentes + cuotas de préstamos activos cuya fecha de pago cae en los próximos 7 días.

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` limpio. Release por tag (git-release-workflow).
