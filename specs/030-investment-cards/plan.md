# Plan 030

1. Eliminar el bloque `_HistoryCard` y su call site; conservar `portfolio_history.dart` mientras siga cubierto por tests.
2. Crear `investment_action_sheets.dart` con `DividendSheet` y `SaleSheet` usando el patrón de `InvestmentEditorSheet`.
3. Reemplazar `showDialog` de `_registerDividend` y `_registerSale` por `showModalBottomSheet`.
4. Validar campos dentro de la hoja y mantener el flujo de guardado existente.
5. `dart format` de archivos tocados + analyze + tests; PR; CI.
