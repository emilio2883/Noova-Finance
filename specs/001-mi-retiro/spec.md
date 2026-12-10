# 001 — Mi Retiro (planificador privado)

## Objetivo
Planificador de retiro privado, offline y 100% local. Permite:
- Crear/editar un perfil de supuestos (edad, ingreso, ahorro, aportes, retorno, comisión, inflación, ingreso deseado, tasa de retiro).
- Simular capital proyectado/necesario, brecha, aporte requerido, ingreso estimado, tasa de reemplazo, readiness, ahorro fiscal PJP, escenarios y costo de esperar.
- Comparar 7 productos privados del mercado panameño con filtros de horizonte/riesgo/liquidez y marcar uno como contratado (solo seguimiento).
- Aprender con tooltips y una guía rápida de 12 conceptos.

## Fuera de alcance
CSS/pensión pública, metas de ahorro de corto/mediano plazo, compra/venta de productos, asesoría personalizada, conexión bancaria, multi-moneda, backend/nube, iOS en esta fase.

## Reglas
- Dinero en `int ...Bps` y `Decimal`; nunca `double` para saldos/aportes. Tasas en puntos base (6.25% = 625).
- Todo offline. Datos indicativos, no oferta ni asesoría.
- Feature opt-in (`AppSettings.retirementEnabled`, default false) + entrada en Ajustes→Funciones Avanzadas + tarjeta de Inicio cuando está activo. Sin nueva pestaña.

## Caso base de aceptación
35→65, P0 15,000, PMT 400, nominal 6.5%, fee 1%, inflación 2.5%, deseado 1,750/mes, tasa 4%, ingreso 2,500/mes:
capitalProyectado 261,280.14 · necesario 525,000.00 · brecha 263,719.86 · aporte requerido 866.16 · ingreso estimado 870.93 · reemplazo 34.84% · readiness 50 · retorno real 2.86% · ahorro fiscal 450.00. A los 40: 204,526.14 / 1,136.11 / readiness 39.
