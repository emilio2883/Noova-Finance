# Spec: Pago de préstamo → gasto en Consumo (022)

**Branch**: `022-loan-payment-consumo` · **Risk**: P1 (datos)

## Contexto
Hoy `LoanPayment` vive solo en el ledger del préstamo; la cuota no aparece en
Consumo/Quincena. El usuario pidió un espejo **opt-in**.

## Requisitos
- **FR-001**: Ajustes → Préstamos incluye un toggle persistente
  `loanPaymentsToConsumo` (nullable/aditivo, default false).
- **FR-002**: Con el toggle activo, al guardar/editar un pago se crea/actualiza
  **una** `Transaction` de tipo gasto, categoría "Pago de Préstamo" (bajo el grupo
  `Prestamos` si existe), `importHash = LOANPAY|<paymentId>` (idempotente).
  Importe = `cuotaBps` (incluye cargos); si es 0, suma de componentes.
- **FR-003**: Al eliminar un préstamo se eliminan también sus gastos espejo.
- **FR-004**: El toggle se incluye en respaldo/restauración.
- **FR-005**: Test de servicio: sync crea 1 gasto, re-sync actualiza el mismo,
  deleteForPayments lo elimina.

## No objetivo
- No cambia el cálculo del préstamo ni el ledger `LoanPayment`.
- Desactivar el toggle no borra gastos ya espejados (solo deja de crear nuevos).
