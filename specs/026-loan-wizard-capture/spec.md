# Spec 026 — Shortcut captura, wizard de préstamos v3 y tooltip persistente

**Branch**: `026-loan-wizard-capture` · **Risk**: P1 (Préstamos/datos) + P2 (UI)

## FR-001 — Shortcut de captura en Inicio
- Si hay capturas de Google Wallet pendientes (`pendingCaptureCountProvider > 0`), Inicio muestra una tarjeta compacta “Pagos por confirmar” con el conteo y acceso directo a `/capture/inbox`. Si no hay, no ocupa espacio.

## FR-002 — Wizard de nuevo préstamo
- En modo **Ya tengo el préstamo**: reemplazar “Plazo restante (meses)” por **Fecha de culminación (AAAA-MM-DD)**; guardar `fechaCulminacion` y `fechaVencimiento` y derivar el plazo para cálculos/estrategias.
- En modo **Desde originación**, los campos de cálculo son, en orden: **Saldo inicial**, **Saldo a capital**, **Mensualidad**, **Tasa de interés**, **Frecuencia de pago (Mensual, solo lectura)**, **Fecha de vencimiento**, **FECI**, **Seguro/mes**, **Comisión/mes**. `principalBps = saldo a capital`, `saldoInicialBps = saldo inicial`, `fechaEmision = hoy`, `diaPago = día del vencimiento`.
- **Valor y garantía** simplificado: solo **Valor de compra del activo (estimado)** (mandatorio para tipos con garantía) y **Valor de mercado actual (opcional, estimado; si vacío usa el valor de compra)**. Se eliminan avalúo, abono, descuento, voucher, gastos, comisiones y datos de vehículo del wizard.
- Validación: fechas coherentes (vencimiento posterior al inicio); saldo inicial y saldo a capital > 0 en originación.

## FR-003 — Tooltip persistente en Mi Retiro
- `InfoTooltip` deja de usar `Tooltip` temporal: al tocar el signo de interrogación abre un diálogo con la explicación que permanece hasta tocar **Cerrar** o fuera del diálogo. Aplica a todos los campos/KPIs de Mi Retiro.

## Gate
`flutter analyze` 0 · suite completa verde · `dart format` limpio. Release por tag.
