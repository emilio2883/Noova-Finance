import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../../voice/voice_entry_sheet.dart';
import '../settings_providers.dart';
import '../widgets/pin_setup.dart';
import '../widgets/settings_tiles.dart';

/// General — gestión, búsqueda, seguridad (PIN) y voz (FR-010, FR-013).
/// Los rótulos son visuales (no accionables): no añaden toques.
class SettingsGeneralScreen extends ConsumerWidget {
  const SettingsGeneralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('General')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SettingsSectionLabel('Gestión'),
            SettingsItemTile(
              key: const ValueKey('settings_item_categories'),
              icon: Icons.category_outlined,
              title: 'Categorías',
              subtitle: 'Principales y subcategorías',
              onTap: () => context.push('/categories'),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_budgets'),
              icon: Icons.savings_outlined,
              title: 'Presupuestos',
              subtitle: 'Límites por subcategoría',
              onTap: () => context.push('/budgets'),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_recurring'),
              icon: Icons.autorenew,
              title: 'Recurrentes',
              subtitle: 'Movimientos automáticos y próximos pagos',
              onTap: () => context.push('/recurring'),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_subscriptions'),
              icon: Icons.subscriptions_outlined,
              title: 'Suscripciones',
              subtitle: 'Total mensual/anual y recordatorios de cobro',
              onTap: () => context.push('/subscriptions'),
            ),
            const SettingsSectionLabel('Búsqueda'),
            SettingsItemTile(
              key: const ValueKey('settings_item_search'),
              icon: Icons.search,
              title: 'Buscar movimientos',
              subtitle: 'Filtros por texto, categoría, fecha e importe',
              onTap: () => context.push('/search'),
            ),
            const SettingsSectionLabel('Voz'),
            const _VoiceBlock(),
            const SettingsSectionLabel('Seguridad'),
            SettingsItemTile(
              key: const ValueKey('settings_item_pin'),
              icon: Icons.lock_outline,
              title: 'Seguridad',
              subtitle: 'PIN de acceso',
              onTap: () => showDialog(
                context: context,
                builder: (_) => const PinSetupDialog(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}

/// Voz: interruptor "Registro por voz" + "Probar…" condicionado a que esté
/// activo (FR-013). Misma lógica/persistencia que la pantalla original.
class _VoiceBlock extends ConsumerWidget {
  const _VoiceBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    return settingsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (settings) {
        final enabled = settings.voiceEntryEnabled;
        return Column(
          children: [
            SwitchListTile(
              key: const ValueKey('settings_item_voice'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              title: const Text('Registro por voz'),
              subtitle: const Text('Dicta una transacción y confírmala'),
              value: enabled,
              onChanged: (v) async {
                final repo = await ref.read(settingsRepoProvider.future);
                final s = await repo.get();
                s.voiceEntryEnabled = v;
                await repo.update(s);
                AppFlags.voiceEntryEnabled = v;
                ref.read(voiceEntryEnabledProvider.notifier).state = v;
                ref.invalidate(appSettingsProvider);
                ref.invalidate(settingsRepoProvider);
              },
            ),
            if (enabled)
              ListTile(
                key: const ValueKey('settings_item_voice_test'),
                leading: const Icon(Icons.mic_none),
                title: const Text('Probar registro por voz'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => startVoiceEntry(context, ref),
              ),
          ],
        );
      },
    );
  }
}
