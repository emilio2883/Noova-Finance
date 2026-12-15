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
/// Used by both entry points (Nivel Pro → /loans and Ajustes → /settings/prestamos)
/// so any feature setting is always in sync no matter where it is opened.
class LoansSettingsSection extends ConsumerWidget {
  const LoansSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    return settingsAsync.maybeWhen(
      data: (settings) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _tr(
                          context,
                          'Configuración de Préstamos',
                          'Loans settings',
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                key: const ValueKey('settings_item_loans_show'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                secondary: const Icon(Icons.account_balance_outlined),
                title: Text(
                  _tr(
                    context,
                    'Mostrar Préstamos / Deudas en Inicio',
                    'Show Loans / Debts on Home',
                  ),
                ),
                subtitle: Text(
                  _tr(
                    context,
                    'Muestra la deuda y el acceso en la pantalla de Inicio',
                    'Shows debt and the entry point on Home',
                  ),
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                secondary: const Icon(Icons.receipt_long_outlined),
                title: Text(
                  _tr(
                    context,
                    'Registrar pagos de préstamo como gasto en Consumo',
                    'Record loan payments as spending',
                  ),
                ),
                subtitle: Text(
                  _tr(
                    context,
                    'Cada pago se refleja como gasto en Consumo y Quincena',
                    'Each payment is mirrored as an expense in Spending and Fortnight',
                  ),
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
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}
