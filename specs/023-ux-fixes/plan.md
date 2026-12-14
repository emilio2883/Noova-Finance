# Plan 023 — UX fixes

1. **Préstamos sincronizado**
   - Nuevo `lib/features/loans/widgets/loans_settings_section.dart` (ConsumerWidget) con los 2 switches.
   - `LoansListView` lo muestra arriba; `SettingsLoansScreen` lo reutiliza.
   - Unificar nombre a “Préstamos y Deudas” (l10n `loansTitle`, hub Nivel Pro, Ajustes avanzados).
2. **Resume**
   - `resolveEntryDestination`: `isResume` ⇒ `preserve` (tras onboarding y lock).
   - Actualizar tests unitarios/widget que asumían `/dashboard`.
3. **Sugerencias de presupuesto**
   - `lib/data/services/budget_suggestion_engine.dart`: clasificación por keywords + promedio 3 meses + reparto por buckets.
   - `budget_strategy_screen.dart`: botón + bottom sheet de 3 opciones, aplica a `_buckets`/`_amounts`.
   - Test unitario del motor.
4. **Retiro**
   - Quitar icono, tarjeta `_holdingsEntry`, método y ruta; borrar `holdings_screen.dart`; quitar botón “Marcar como contratado” de `products_screen.dart`.
5. Gates + PR + merge. **Release solo con tag `vX.Y.Z`** (workflow actual ya es por tag).

## Tasks
- [ ] T1: widget compartido + pantallas + l10n + nombre unificado.
- [ ] T2: resolver de resume + tests.
- [ ] T3: motor de sugerencias + UI + test.
- [ ] T4: limpieza Retiro (UI/ruta/archivo).
- [ ] T5: analyze + full tests + format; PR; tag release.
