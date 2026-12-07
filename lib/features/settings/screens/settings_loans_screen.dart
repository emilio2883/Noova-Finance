import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../settings_providers.dart';
import '../widgets/settings_tiles.dart';

/// Préstamos / Deudas — interruptor "Mostrar en Inicio" + acceso.
class SettingsLoansScreen extends ConsumerWidget {
  const SettingsLoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Préstamos / Deudas')),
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
                      title: const Text('Mostrar Préstamos / Deudas en Inicio'),
                      subtitle: const Text(
                          'Muestra la deuda y el acceso en la pantalla de Inicio'),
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
                      title: 'Abrir Préstamos',
                      subtitle: 'Gestionar préstamos, pagos y estrategias',
                      enabled: enabled,
                      onTap: () => context.push('/loans'),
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
