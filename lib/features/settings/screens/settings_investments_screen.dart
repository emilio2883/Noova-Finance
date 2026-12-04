import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../settings_providers.dart';
import '../widgets/settings_tiles.dart';

/// Inversiones/Portafolio — 2 switches + acceso al portafolio (FR-008).
/// El acceso al portafolio sigue condicionado a "Mostrar Inversiones en Inicio".
class SettingsInvestmentsScreen extends ConsumerWidget {
  const SettingsInvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Inversiones/Portafolio')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            settingsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (settings) {
                final enabled = settings.investmentsEnabled;
                return Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('settings_item_investments_show'),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      title: const Text('Mostrar Inversiones en Inicio'),
                      subtitle: const Text(
                          'Tarjetas de portafolio y patrimonio neto'),
                      value: enabled,
                      onChanged: (v) async {
                        final repo =
                            await ref.read(settingsRepoProvider.future);
                        final s = await repo.get();
                        s.investmentsEnabled = v;
                        await repo.update(s);
                        AppFlags.investmentsEnabled = v;
                        ref.read(investmentsEnabledProvider.notifier).state = v;
                        ref.invalidate(appSettingsProvider);
                        ref.invalidate(settingsRepoProvider);
                      },
                    ),
                    SwitchListTile(
                      key: const ValueKey(
                          'settings_item_investments_nav_reminder'),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      title: const Text(
                          'Recordarme actualizar el valor de las cuotas'),
                      subtitle: const Text('Aviso mensual para fondos (nav)'),
                      value: settings.navReminderEnabled,
                      onChanged: (v) async {
                        final repo =
                            await ref.read(settingsRepoProvider.future);
                        final s = await repo.get();
                        s.navReminderEnabled = v;
                        await repo.update(s);
                        ref.invalidate(appSettingsProvider);
                        ref.invalidate(settingsRepoProvider);
                      },
                    ),
                    SettingsItemTile(
                      key:
                          const ValueKey('settings_item_investments_portfolio'),
                      icon: Icons.trending_up,
                      title: 'Inversiones',
                      subtitle: 'Portafolio, valor y rentabilidad',
                      enabled: enabled,
                      onTap: () => context.push('/investments'),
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
