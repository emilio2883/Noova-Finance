# Plan — 001 Mi Retiro

1. Modelos Isar: `RetirementProfile`, `RetirementProduct`, `RetirementScenario`, `RetirementHolding`; migración aditiva V3→V4 y seed del catálogo (7 productos).
2. Servicios puros: `RetirementCalculator` (Decimal, guardas, escenarios, PJP) y `ProductMatcher` (score 0–100).
3. Providers Riverpod + repositorios CRUD; registro en `database.dart`.
4. UI: Simulador (`/retirement`), Comparador (`/retirement/products`), Educación (`/retirement/education`), con `InfoTooltip`, KPI cards, readiness, fan chart, score bars y disclaimer.
5. Integración: bandera `retirementEnabled` (AppSettings/AppFlags/StateProvider), Ajustes→Funciones Avanzadas→Mi Retiro, tarjeta de Inicio y prefill desde `Transaction`/`SaldoCalculator`.
6. Pruebas: caso base exacto, costo de esperar, guardas, impuestos, escenarios, fee sign, comparador y ausencia de CSS.
7. Gates: `flutter analyze`, `dart run tool/check_raw_values.dart`, `flutter test`; build/release por CI.
