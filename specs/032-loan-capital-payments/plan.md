# Plan 032

1. Extender `LoanPayment` con `abonoCapitalBps` y regenerar Isar.
2. Extender `AmortRow`/`LoanPlan` con el abono mostrado y aplicar pagos capital-only en `LoanCalculator`.
3. Agregar la hoja `LoanCapitalPaymentSheet` y la opción `Pago a capital` al menú de la tarjeta.
4. Persistir el pago, invalidar providers y reflejarlo en Resumen/Plan/Estrategias.
5. Añadir columna `Abono a capital` al Plan y al export XLSX.
6. Quitar la pestaña `Valor` del detalle.
7. Tests + analyze + format + PR/CI.
