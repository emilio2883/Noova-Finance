import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../retirement/retirement_providers.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../settings_providers.dart';
import '../widgets/settings_tiles.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

class SettingsRetirementScreen extends ConsumerWidget {
  const SettingsRetirementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_tr(context, 'Mi Retiro', 'My Retirement'))),
      body: settingsAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => const SizedBox.shrink(),
        data: (settings) {
          final enabled = settings.retirementEnabled;
          return ListView(
            children: [
              SettingsSectionLabel(_tr(context, 'PLANIFICACIÓN PRIVADA', 'PRIVATE PLANNING')),
              SwitchListTile(
                key: const ValueKey('settings_item_retirement_show'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                secondary: const Icon(Icons.beach_access_outlined),
                title: Text(_tr(context, 'Mostrar Mi Retiro en Inicio',
                    'Show My Retirement on Home')),
                subtitle: Text(_tr(context,
                    'Simulador y comparador de productos privados de retiro',
                    'Private retirement simulator and product comparison')),
                value: enabled,
                onChanged: (v) async {
                  final repo = await ref.read(settingsRepoProvider.future);
                  final s = await repo.get();
                  s.retirementEnabled = v;
                  await repo.update(s);
                  AppFlags.retirementEnabled = v;
                  ref.read(retirementEnabledProvider.notifier).state = v;
                  ref.invalidate(appSettingsProvider);
                  ref.invalidate(settingsRepoProvider);
                  ref.invalidate(dashboardProvider);
                },
              ),
              SettingsItemTile(
                icon: Icons.beach_access_outlined,
                title: _tr(context, 'Abrir Mi Retiro', 'Open My Retirement'),
                subtitle: _tr(context, 'Simulador, comparador y educación',
                    'Simulator, comparison and education'),
                enabled: enabled,
                onTap: () => context.push('/retirement'),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
