import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../settings_providers.dart';
import '../widgets/settings_tiles.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Préstamos / Deudas — interruptor "Mostrar en Inicio" + acceso.
class SettingsLoansScreen extends ConsumerWidget {
  const SettingsLoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    return Scaffold(
      appBar: AppBar(
          title: Text(_tr(context, 'Préstamos / Deudas', 'Loans / Debts'))),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            settingsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (settings) {
                final enabled = settings.loansEnabled;
                return Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('settings_item_loans_show'),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      secondary: const Icon(Icons.account_balance_outlined),
                      title: Text(_tr(
                          context,
                          'Mostrar Préstamos / Deudas en Inicio',
                          'Show Loans / Debts on Home')),
                      subtitle: Text(_tr(
                          context,
                          'Muestra la deuda y el acceso en la pantalla de Inicio',
                          'Shows debt and the entry point on Home')),
                      value: enabled,
                      onChanged: (v) async {
                        final repo =
                            await ref.read(settingsRepoProvider.future);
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
                    SettingsItemTile(
                      icon: Icons.list_alt,
                      title: _tr(context, 'Abrir Préstamos', 'Open Loans'),
                      subtitle: _tr(
                          context,
                          'Gestionar préstamos, pagos y estrategias',
                          'Manage loans, payments and strategies'),
                      enabled: enabled,
                      onTap: () => context.push('/loans'),
                    ),
                    SwitchListTile(
                      key: const ValueKey('settings_item_loans_mirror_consumo'),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      secondary: const Icon(Icons.receipt_long_outlined),
                      title: Text(_tr(
                          context,
                          'Registrar pagos de préstamo como gasto en Consumo',
                          'Record loan payments as spending')),
                      subtitle: Text(_tr(
                          context,
                          'Cada pago se refleja como gasto en Consumo y Quincena',
                          'Each payment is mirrored as an expense in Spending and Fortnight')),
                      value: settings.loanPaymentsToConsumo ?? false,
                      onChanged: (v) async {
                        final repo =
                            await ref.read(settingsRepoProvider.future);
                        final s = await repo.get();
                        s.loanPaymentsToConsumo = v;
                        await repo.update(s);
                        ref.invalidate(appSettingsProvider);
                        ref.invalidate(settingsRepoProvider);
                        ref.invalidate(dashboardProvider);
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
