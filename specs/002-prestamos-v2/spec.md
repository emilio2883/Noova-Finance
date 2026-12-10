# 002 — Préstamos v2

## Objetivo
Ampliar Préstamos para cubrir préstamos nuevos y existentes, tipos/garantías, plan de amortización, estrategias, valor de propiedad (LTV/equity) y venta neta (ITBI/ISR/comisión), con educación y tooltips.

## Reglas
- Dinero en `int ...Bps` y `Decimal`; tasas en puntos base.
- Offline; sin nueva pestaña; entrada por Inicio y Ajustes→Funciones Avanzadas (`loansEnabled`, default OFF).
- No tocar Mi Retiro, CI, firma ni pestañas del bottom nav.

## Casos cubiertos
- Modo **originación**: monto, fecha de emisión, condiciones/tramos, pagos reales.
- Modo **saldo actual**: saldo al corte, fecha, tasa/cuota/seguro/comisión/FECI, próximo pago y plazo restante; plan desde el corte.
- Tipos: hipotecario vivienda/inversión, auto nuevo/usado, personal, línea, educativo, comercial, leasing, otro.
- Garantía/valor y venta: LTV inicial/actual, equity, plusvalía; ITBI 2%, anticipo ISR 3%, ISR 10%, comisión 3–6% + ITBMS 7%, neto y efectivo de cierre.

## Criterios
`flutter analyze` limpio, pruebas de servicios 1–8 y `flutter test` verde; migración V4→V5 aditiva; documentación en `specs/002-prestamos-v2/`.
