import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';
import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../../voice/voice_entry_sheet.dart';
import '../settings_providers.dart';
import '../widgets/settings_tiles.dart';
import '../../capture/capture_providers.dart';

/// General — gestión, búsqueda, seguridad (PIN) y voz (FR-010, FR-013).
/// Los rótulos son visuales (no accionables): no añaden toques.
class SettingsGeneralScreen extends ConsumerWidget {
  const SettingsGeneralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsGeneralTitle)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsSectionLabel(l10n.settingsGeneralSectionManagement),
            SettingsItemTile(
              key: const ValueKey('settings_item_categories'),
              icon: Icons.category_outlined,
              title: l10n.settingsGeneralCategories,
              subtitle: l10n.settingsGeneralCategoriesSub,
              onTap: () => context.push('/categories'),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_recurring'),
              icon: Icons.autorenew,
              title: l10n.settingsGeneralRecurring,
              subtitle: l10n.settingsGeneralRecurringSub,
              onTap: () => context.push('/recurring'),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_subscriptions'),
              icon: Icons.subscriptions_outlined,
              title: l10n.settingsGeneralSubscriptions,
              subtitle: l10n.settingsGeneralSubscriptionsSub,
              onTap: () => context.push('/subscriptions'),
            ),
            SettingsSectionLabel(l10n.settingsGeneralSectionVoice),
            const _VoiceBlock(),
            const SizedBox(height: 8),
            SettingsSectionLabel('FINANZAS'),
            SettingsItemTile(
              key: const ValueKey('settings_item_loans'),
              icon: Icons.account_balance_outlined,
              title: 'Préstamos',
              subtitle: 'Amortización, condiciones y estrategias de pago',
              onTap: () => context.push('/loans'),
            ),
            const SizedBox(height: 8),
            SettingsSectionLabel('CAPTURA DE PAGOS'),
            const _WalletCaptureBlock(),
          ],
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}

/// Voz: tarjeta con interruptor "Registro por voz" + botón Probar.
class _VoiceBlock extends ConsumerWidget {
  const _VoiceBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(appSettingsProvider);
    return settingsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (settings) {
        final enabled = settings.voiceEntryEnabled;
        return Card(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Column(
            children: [
              SwitchListTile(
                key: const ValueKey('settings_item_voice'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                secondary: const Icon(Icons.mic_none),
                title: Text(l10n.settingsGeneralVoiceTitle),
                subtitle: Text(l10n.settingsGeneralVoiceSub),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      key: const ValueKey('settings_item_voice_test'),
                      onPressed: () => startVoiceEntry(context, ref),
                      icon: const Icon(Icons.mic),
                      label: Text(l10n.settingsGeneralVoiceTest),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WalletCaptureBlock extends ConsumerWidget {
  const _WalletCaptureBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.app.colors;
    final settingsAsync = ref.watch(appSettingsProvider);
    final permAsync = ref.watch(walletPermissionProvider);
    final granted = permAsync.maybeWhen(data: (v) => v, orElse: () => false);
    return settingsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (settings) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                key: const ValueKey('settings_capture_switch'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                secondary: const Icon(Icons.account_balance_wallet_outlined),
                title: const Text('Captura automática (Google Wallet)'),
                subtitle: const Text(
                    'Lee solo las notificaciones de Google Wallet para registrar gastos. Procesamiento local.'),
                value: settings.walletCaptureEnabled,
                onChanged: (v) async {
                  final repo = await ref.read(settingsRepoProvider.future);
                  final s = await repo.get();
                  s.walletCaptureEnabled = v;
                  await repo.update(s);
                  ref.invalidate(appSettingsProvider);
                  ref.invalidate(settingsRepoProvider);
                  if (v) {
                    final svc = await ref
                        .read(notificationCaptureServiceProvider.future);
                    await svc.drain();
                    ref.invalidate(pendingCaptureCountProvider);
                  }
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                        granted
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        size: 16,
                        color: granted ? c.success : c.warning),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        granted
                            ? 'Permiso de acceso a notificaciones: concedido'
                            : 'Permiso de acceso a notificaciones: no concedido',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      key: const ValueKey('settings_capture_open_settings'),
                      onPressed: () async {
                        final svc = await ref.read(
                            notificationCaptureServiceProvider.future);
                        await svc.openSettings();
                        ref.invalidate(walletPermissionProvider);
                      },
                      child: const Text('Abrir ajustes de notificaciones'),
                    ),
                    TextButton.icon(
                      key: const ValueKey('settings_capture_inbox'),
                      onPressed: () => context.push('/capture/inbox'),
                      icon: const Icon(Icons.inbox_outlined, size: 18),
                      label: const Text('Bandeja de capturas'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Privacidad: solo se guardan los últimos 4 dígitos de la tarjeta. Puedes desactivarlo cuando quieras.',
                  style: TextStyle(fontSize: 11, color: c.textSecondary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
