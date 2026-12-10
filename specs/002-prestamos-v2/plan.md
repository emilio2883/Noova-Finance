# Plan — 002 Préstamos v2

1. Modelo Loan aditivo (tipo, modo inicio, saldo actual, garantía) + LoanCollateral/LoanValuation + migración V4→V5.
2. Motor `loan_calculator` con `modoInicio` y fecha de próximo pago; conservar fixture real.
3. `equity_analyzer` y `sale_analyzer` con DTOs y pruebas exactas.
4. Wizard de alta con tipo/modo/condiciones/garantía; detalle con pestañas Valor/Venta/Aprender.
5. Integración lista/dashboard/recurrente y export existente.
6. QA: analyze, tests, docs.
