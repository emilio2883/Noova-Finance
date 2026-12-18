# Spec 028 — Fechas en dividendos/ventas, nombres de fondos, contraste de lotes y área segura inferior

**Branch**: `028-invest-dates-safearea` · **Risk**: P2 (UI) + P2 (safe area)

## FR-001 — Fecha en dividendo y venta
- El diálogo **Registrar dividendo** incluye selector de fecha (por defecto hoy; no futura) y usa esa fecha en la transacción (y en `activationDay` si es recurrente).
- El diálogo **Registrar venta** incluye selector de fecha y usa esa fecha en la transferencia de capital, ganancia o pérdida.

## FR-002 — Fondos en lista de venta
- El desplegable de activos usa `Holding.name` cuando `ticker` está vacío (fondos), en vez de mostrar `(0.00)`. Si hay cantidad >0 se muestra entre paréntesis; si no, solo el nombre.

## FR-003 — Contraste del resumen de lotes en tema claro
- La tarjeta “Costo promedio ponderado” usa `onHero` para etiquetas y valores; en modo dark OFF (tema claro) los valores se leen sobre el fondo hero.

## FR-004 — Botones inferiores y barra del teléfono
- `MainNavBar` refuerza el inset inferior con `MediaQuery.viewPadding.bottom` (incluso si Scaffold consume `padding`).
- Todas las hojas modales (`showModalBottomSheet`) que faltaban usan `useSafeArea: true` para que sus botones no queden bajo la barra/gesto del sistema.

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` limpio. Release por tag.
