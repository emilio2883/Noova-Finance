# Plan 024

1. `InvestmentsSettingsSection` (widget compartido) + uso en `investments_screen.dart` y `settings_investments_screen.dart`; unificar `invTitle`/`settingsInvestmentsTitle` y hub Nivel Pro.
2. `LoansSettingsSection` rediseñado como Card con encabezado y separador.
3. `BudgetSuggestionEngine`: `savingsTargetBps`; UI de ahorro sugerido + `SavingsGoal`; ingreso base editable (neto).
4. `InvestmentEditorSheet`: `_modes` sin `nav` al crear; con `nav` al editar.
5. Mover `_LoanBreakdownCard` de dashboard a `loans_screen.dart`; eliminar “Deuda consolidada”.
6. `_UpcomingPaymentsCard` ConsumerWidget siempre visible + merge de cuotas de préstamos.

## Tasks
- [ ] T1 Inversiones sync + nombres.
- [ ] T2 Tarjeta Préstamos.
- [ ] T3 Ahorro sugerido→Meta + ingreso neto.
- [ ] T4 Editor activo sin nav al crear.
- [ ] T5 Deuda por tipo en Préstamos.
- [ ] T6 Heat map visible + cuotas.
- [ ] T7 analyze/tests/format → PR → merge → tag `v1.1.89`.
