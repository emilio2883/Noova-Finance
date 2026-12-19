# Plan 031

1. Crear `NoovaMaterialLocalizations` para español con `narrowWeekdays` `['D','L','M','M','J','V','S']` y registrarlo en la app.
2. Convertir `_MovementsSection` a StatefulWidget con modo selección, long-press, checkbox/selected state, contador y confirmación de borrado.
3. Añadir `TransactionRepository.deleteMany` y `TransactionService.deleteMany`; callback desde Quincenal.
4. Añadir `getSalaryDeductions`/`saveSalaryDeductions` en `TransactionService` y campos al detalle de salario.
5. Tests: localizaciones, selección, deducciones; analyze + full suite; PR/CI.
