import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../settings/settings_providers.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Shared settings for the Préstamos feature.
///
/// Used by both entry points (Nivel Pro → /loans and Ajustes →
/// /settings/prestamos) so any feature setting is always in sync no matter
/// where it is opened. Compact one-line rows to save vertical space.
class LoansSettingsSection extends ConsumerWidget {
  const LoansSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    return settingsAsync.maybeWhen(
      data: (settings) => Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            SwitchListTile(
              key: const ValueKey('settings_item_loans_show'),
              dense: true,
              visualDensity: VisualDensity.compact,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              secondary: const Icon(Icons.account_balance_outlined, size: 20),
              title: Text(
                _tr(
                  context,
                  'Mostrar Préstamos / Deudas en Inicio',
                  'Show Loans / Debts on Home',
                ),
                style: const TextStyle(fontSize: 13),
              ),
              value: settings.loansEnabled,
              onChanged: (v) async {
                final repo = await ref.read(settingsRepoProvider.future);
                final s = await repo.get();
                s.loansEnabled = v;
                await repo.update(s);
                AppFlags.loansEnabled = v;
                ref.read(loansEnabledProvider.notifier).state = v;
                ref.invalidate(appSettingsProvider);
                ref.invalidate(settingsRepoProvider);
                ref.invalidate(dashboardProvider);
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              key: const ValueKey('settings_item_loans_mirror_consumo'),
              dense: true,
              visualDensity: VisualDensity.compact,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              secondary: const Icon(Icons.receipt_long_outlined, size: 20),
              title: Text(
                _tr(
                  context,
                  'Pagos de préstamo como gasto en Consumo',
                  'Loan payments as spending',
                ),
                style: const TextStyle(fontSize: 13),
              ),
              value: settings.loanPaymentsToConsumo ?? false,
              onChanged: (v) async {
                final repo = await ref.read(settingsRepoProvider.future);
                final s = await repo.get();
                s.loanPaymentsToConsumo = v;
                await repo.update(s);
                ref.invalidate(appSettingsProvider);
                ref.invalidate(settingsRepoProvider);
                ref.invalidate(dashboardProvider);
              },
            ),
          ],
        ),
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}
