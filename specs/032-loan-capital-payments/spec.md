# Spec 032 — Préstamos: abonos extraordinarios a capital

**Branch**: `feat/032-loan-capital-payments` · **Risk**: P1 (dinero / cálculo)

## FR-001 — Pago a capital desde la tarjeta
- En `Préstamos y deudas`, el menú de tres puntos de cada tarjeta muestra `Editar`, `Pago a capital` y `Eliminar`.
- `Pago a capital` abre una hoja con monto y fecha; guarda un `LoanPayment` con `abonoCapitalBps` y sin cuota/interés/fees.
- El abono reduce el saldo del préstamo en la fecha indicada.

## FR-002 — Impacto en Resumen, Plan y Estrategias
- El abono participa en el cálculo del plan igual que un pago real: baja el saldo y el interés proyectado.
- En el Plan, la tabla agrega al final la columna **Abono a capital** y muestra el monto en la fila de su fecha.
- En Estrategias, los escenarios comparados usan el saldo ya reducido por el abono.
- En Resumen se ve el impacto en saldo, total pagado e interés.

## FR-003 — Quitar sección Valor
- En el detalle de préstamos con garantía, eliminar la pestaña `Valor` (`LoanEquityTab`).
- Conservar `Venta` y el resto de pestañas.

## Datos
- `LoanPayment.abonoCapitalBps`: int bps, default `0`; requiere regenerar `loan_payment.g.dart`.
- Compatibilidad: respaldos antiguos sin el campo se restauran con `0`.
- Sin `double`; importes en `Decimal` y bps.

## Gate
`flutter analyze` 0 · suite completa verde · tests de calculadora y UI · PR + CI.

