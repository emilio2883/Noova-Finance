# Plan 025

1. `InvestmentsSettingsSection`: un solo SwitchListTile compacto (sin recordatorio).
2. `LoansSettingsSection`: dos SwitchListTile `dense` + `VisualDensity.compact`, sin subtítulos.
3. `_UpcomingPaymentsCard`: volver a `StatelessWidget` con `if (upcoming.isEmpty) SizedBox.shrink()` usando solo `d.upcoming7`.
4. Gates y release por tag.
