# Spec 023 — Ajustes UX: Préstamos sincronizado, resume sin reset, sugerencias de presupuesto y limpieza de Retiro

**Branch**: `023-ux-fixes` · **Risk**: P1 (toca datos de presupuesto/categorías y navegación; sin schema nuevo)

## FR-001 — Préstamos y Deudas sincronizado entre entradas
- La entrada desde **Nivel Pro** (barra inferior) y desde **Ajustes → Funciones Avanzadas** debe llevar a la misma feature, con el **mismo nombre**: “Préstamos y Deudas”.
- La pantalla de la feature debe mostrar la misma **configuración** que Ajustes: “Mostrar en Inicio” y “Registrar pagos de préstamo como gasto en Consumo”. Un solo widget compartido (`LoansSettingsSection`) para que cualquier cambio futuro se vea en ambos lados.

## FR-002 — Volver de otra app no debe resetear a Inicio
- Al reanudar la app (sin PIN), se debe **preservar la pantalla actual** (p. ej. el formulario de préstamo mientras se consulta otra app), en lugar de forzar `/dashboard`.
- Con PIN se mantiene el re-loqueo por seguridad (sin cambios).
- Cold start sigue yendo a Inicio/onboarding.

## FR-003 — Estrategias automáticas sugeridas en Presupuestos
- En “Estrategia 50/30/20”, un botón “Sugerir automáticamente” ofrece 3 estrategias calculadas con **las categorías/subcategorías del usuario y su historial de gastos (últimos 3 meses)**:
  1. **Realista (tu historial)**: monto mensual por categoría = promedio histórico; clasificación automática Necesidades/Gustos/Ahorro.
  2. **Regla 50/30/20**: reparte el ingreso del mes 50% necesidades / 30% gustos / 20% ahorro, proporcional al historial de cada bucket.
  3. **Conservadora 60/25/15**: misma mecánica con 60/25/15.
- El usuario elige una, se rellenan clasificación y montos, y puede **ajustar antes de guardar**.
- Regla: si una categoría ya tiene bucket asignado, se respeta; si no, se infiere por nombre. Ahorro no se inventa si no hay categorías de ahorro.
- Motor puro en `BudgetSuggestionEngine` con tests unitarios (BPS, sin float).

## FR-004 — Mi Retiro: eliminar “Productos Contratados”
- Quitar del todo la opción: icono en el AppBar, tarjeta de entrada, ruta `/retirement/holdings`, pantalla `holdings_screen.dart` y la acción “Marcar como contratado” del comparador.
- No se borran modelos/repositorios ni datos existentes (compatibilidad de respaldo); solo la UI/entrada.

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` limpio. Release por tag (metodología `git-release-workflow`).
