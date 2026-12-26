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
import '../../../core/utils/i18n_lite.dart';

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
        padding: const EdgeInsets.only(bottom: 96),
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
            SettingsSectionLabel(l10n.settingsGeneralSectionVoice),
            const _VoiceBlock(),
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

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    bool value,
    dynamic settings,
  ) async {
    final c = context.app.colors;
    if (value) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            tr(
              context,
              'Divulgación: acceso a notificaciones',
              'Disclosure: notification access',
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              tr(
                context,
                'Noova usará el acceso a notificaciones únicamente para leer las '
                    'notificaciones de Google Wallet al pagar y registrarlas como gastos '
                    'pendientes de aprobación.\n\n'
                    '• Solo se leen notificaciones de Google Wallet.\n'
                    '• Procesamiento 100% local (sin nube).\n'
                    '• Solo se guardan los últimos 4 dígitos de la tarjeta.\n'
                    '• Es opcional y puedes desactivarlo/revocar cuando quieras.\n'
                    '• No se solicitan SMS ni se leen otras apps.',
                'Noova will use notification access only to read Google Wallet '
                    'notifications when you pay and record them as pending expenses '
                    'for approval.\n\n'
                    '• Only Google Wallet notifications are read.\n'
                    '• 100% local processing (no cloud).\n'
                    '• Only the last 4 digits of the card are stored.\n'
                    '• It is optional and you can disable/revoke it whenever you want.\n'
                    '• No SMS are requested and no other apps are read.',
              ),
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr(context, 'Cancelar', 'Cancel')),
            ),
            FilledButton(
              key: const ValueKey('captureDisclosureAccept'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                tr(
                  context,
                  'Aceptar y abrir ajustes',
                  'Accept and open settings',
                ),
              ),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    final repo = await ref.read(settingsRepoProvider.future);
    final s = await repo.get();
    s.walletCaptureEnabled = value;
    await repo.update(s);
    ref.invalidate(appSettingsProvider);
    ref.invalidate(settingsRepoProvider);
    if (value) {
      final svc = await ref.read(notificationCaptureServiceProvider.future);
      await svc.drain();
      ref.invalidate(pendingCaptureCountProvider);
      await svc.openSettings();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.app.colors;
    final settingsAsync = ref.watch(appSettingsProvider);
    final permAsync = ref.watch(walletPermissionProvider);
    final pending = ref
        .watch(pendingCaptureCountProvider)
        .maybeWhen(data: (v) => v, orElse: () => 0);
    final granted = permAsync.maybeWhen(data: (v) => v, orElse: () => false);
    return settingsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (settings) {
        final enabled = settings.walletCaptureEnabled;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.primary.withValues(alpha: 0.14),
                        borderRadius: context.app.radii.brMd,
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_outlined,
                        color: c.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(context, 'Captura de pagos', 'Payment capture'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            tr(
                              context,
                              'Google Wallet · solo en tu dispositivo',
                              'Google Wallet · only on your device',
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: const ValueKey('settings_capture_switch'),
                      value: enabled,
                      onChanged: (v) => _toggle(context, ref, v, settings),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip(
                      context,
                      granted ? 'Permiso concedido' : 'Sin permiso',
                      granted ? c.success : c.warning,
                    ),
                    if (pending > 0)
                      _chip(context, '$pending pendientes', c.expense),
                    _chip(
                      context,
                      enabled ? 'Activo' : 'Inactivo',
                      enabled ? c.primary : c.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('settings_capture_open_settings'),
                      onPressed: () async {
                        final svc = await ref.read(
                          notificationCaptureServiceProvider.future,
                        );
                        await svc.openSettings();
                        ref.invalidate(walletPermissionProvider);
                      },
                      icon: const Icon(Icons.settings_outlined, size: 16),
                      label: const Text('Permiso'),
                    ),
                    TextButton.icon(
                      key: const ValueKey('settings_capture_inbox'),
                      onPressed: () => context.push('/capture/inbox'),
                      icon: const Icon(Icons.inbox_outlined, size: 16),
                      label: const Text('Bandeja'),
                    ),
                    TextButton.icon(
                      key: const ValueKey('settings_capture_rules'),
                      onPressed: () => context.push('/capture/rules'),
                      icon: const Icon(Icons.rule_outlined, size: 16),
                      label: const Text('Reglas'),
                    ),
                    TextButton.icon(
                      key: const ValueKey('settings_capture_sources'),
                      onPressed: () => context.push('/capture/sources'),
                      icon: const Icon(Icons.tune_outlined, size: 16),
                      label: const Text('Fuentes'),
                    ),
                    TextButton.icon(
                      key: const ValueKey('settings_capture_disclosure'),
                      onPressed: () => context.push('/capture/disclosure'),
                      icon: const Icon(Icons.privacy_tip_outlined, size: 16),
                      label: Text(tr(context, 'Divulgación', 'Disclosure')),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    context,
                    'Privacidad: solo se guardan los últimos 4 dígitos. Opt-in y revocable.',
                    'Privacy: only the last 4 digits are stored. Opt-in and revocable.',
                  ),
                  style: TextStyle(fontSize: 11, color: c.textSecondary),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(BuildContext context, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: context.app.radii.brSm,
      ),
      child: Text(text, style: TextStyle(fontSize: 11, color: color)),
    );
  }
}
