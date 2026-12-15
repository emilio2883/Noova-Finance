# Plan 026

1. `_CaptureInboxCard` en dashboard leyendo `pendingCaptureCountProvider`; solo visible con pendientes.
2. Wizard:
   - Controllers `saldoInicial`, `saldoCapital`, `culminacion`, `vencimiento`.
   - Modo saldo actual: fecha de culminación → `fechaCulminacion`/`fechaVencimiento` + plazo derivado.
   - Modo originación: campos exactos solicitados; frecuencia mensual read-only; vencimiento → fecha y día de pago.
   - Garantía: solo valor de compra + valor de mercado opcional; validar precio.
3. `InfoTooltip` → `showDialog` barrierDismissible (persistente hasta cerrar).
4. Gates + PR + merge + tag `v1.1.91`.
