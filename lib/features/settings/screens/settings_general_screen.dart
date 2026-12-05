import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../../data/services/biometric_service.dart';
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
              key: const ValueKey('settings_item_budgets'),
              icon: Icons.savings_outlined,
              title: l10n.settingsGeneralBudgets,
              subtitle: l10n.settingsGeneralBudgetsSub,
              onTap: () => context.push('/budgets'),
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
            SettingsSectionLabel(l10n.settingsGeneralSectionSearch),
            SettingsItemTile(
              key: const ValueKey('settings_item_search'),
              icon: Icons.search,
              title: l10n.settingsGeneralSearch,
              subtitle: l10n.settingsGeneralSearchSub,
              onTap: () => context.push('/search'),
            ),
            SettingsSectionLabel(l10n.settingsGeneralSectionVoice),
            const _VoiceBlock(),
            SettingsSectionLabel(l10n.settingsGeneralSecurity),
            SettingsItemTile(
              key: const ValueKey('settings_item_pin'),
              icon: Icons.lock_outline,
              title: l10n.settingsGeneralSecurity,
              subtitle: l10n.settingsGeneralPinSub,
              onTap: () => showDialog(
                context: context,
                builder: (_) => const PinSetupDialog(),
              ),
            ),
            const _BiometricBlock(),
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
    final l10n = AppLocalizations.of(context);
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
              ListTile(
                key: const ValueKey('settings_item_voice_test'),
                leading: const Icon(Icons.mic_none),
                title: Text(l10n.settingsGeneralVoiceTest),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => startVoiceEntry(context, ref),
              ),
          ],
        );
      },
    );
  }
}

/// Seguridad — desbloqueo biométrico (FR-001..FR-008, ADR-012).
///
/// Conveniencia sobre un PIN ya configurado. Solo es **activables** cuando hay
/// PIN **y** el dispositivo tiene hardware + enrolamiento; en cualquier otro
/// caso se muestra deshabilitado con una explicación (nunca se oculta el
/// estado real de forma silenciosa). Al activar se exige una autenticación
/// real; solo con éxito se persiste `AppSettings.biometricEnabled`. Desactivar
/// persiste `false` de inmediato (el usuario ya está dentro de la app).
class _BiometricBlock extends ConsumerStatefulWidget {
  const _BiometricBlock();

  @override
  ConsumerState<_BiometricBlock> createState() => _BiometricBlockState();
}

class _BiometricBlockState extends ConsumerState<_BiometricBlock> {
  Future<BiometricStatus>? _statusFuture;
  bool _busy = false;

  Future<void> _onToggle(bool value) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      if (value) {
        // Activar: verificación real; solo persistir con éxito (FR-004/005).
        final ok = await ref
            .read(biometricServiceProvider)
            .authenticate(l10n.settingsBiometricActivateReason);
        if (!ok) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.settingsBiometricEnableFailed)),
          );
          return; // no persistir; el switch permanece OFF (estado de settings).
        }
      }
      final repo = await ref.read(settingsRepoProvider.future);
      final current = await repo.get();
      current.biometricEnabled = value;
      await repo.update(current);
      ref.invalidate(appSettingsProvider);
      ref.invalidate(settingsRepoProvider);
    } catch (_) {
      // Falla cerrada: nunca dejar un estado inconsistente.
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsBiometricEnableFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(appSettingsProvider);
    return settingsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (settings) {
        final hasPin = settings.pinHash?.isNotEmpty ?? false;
        if (!hasPin) {
          // Sin PIN no hay credencial que atajar: deshabilitado con explicación.
          return _tile(
            l10n: l10n,
            subtitle: l10n.settingsBiometricNeedsPin,
            value: false,
            onChanged: null,
          );
        }
        // Resolver la capacidad una sola vez por pantalla (no por frame).
        _statusFuture ??= ref.read(biometricServiceProvider).status();
        return FutureBuilder<BiometricStatus>(
          future: _statusFuture,
          builder: (context, snap) {
            final status = snap.data ?? BiometricStatus.unknown;
            final bool canEnable = status == BiometricStatus.supportedEnrolled;
            final String subtitle;
            switch (status) {
              case BiometricStatus.supportedEnrolled:
                subtitle = l10n.settingsBiometricSub;
              case BiometricStatus.supportedNotEnrolled:
                subtitle = l10n.settingsBiometricNotEnrolled;
              case BiometricStatus.unsupported:
              case BiometricStatus.unknown:
                subtitle = l10n.settingsBiometricUnsupported;
            }
            // Reconciliar el valor mostrado con la disponibilidad real
            // (p. ej. flag restaurado de un backup en dispositivo sin
            // enrolamiento → se muestra OFF, FR-020).
            final value = canEnable && settings.biometricEnabled;
            return _tile(
              l10n: l10n,
              subtitle: subtitle,
              value: value,
              onChanged: (canEnable && !_busy) ? _onToggle : null,
            );
          },
        );
      },
    );
  }

  Widget _tile({
    required AppLocalizations l10n,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return SwitchListTile(
      key: const ValueKey('settings_biometric_switch'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      secondary: const Icon(Icons.fingerprint),
      title: Text(l10n.settingsBiometricTitle),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      value: value,
      onChanged: onChanged,
    );
  }
}
