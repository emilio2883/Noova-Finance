import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../data/providers.dart';
import '../../../data/services/biometric_service.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../settings_providers.dart';
import '../widgets/pin_setup.dart';
import '../widgets/settings_tiles.dart';

/// Seguridad — PIN + biometría (biometría es conveniencia sobre el PIN).
class SettingsSecurityScreen extends ConsumerWidget {
  const SettingsSecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsGeneralSecurity)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
        final ok = await ref
            .read(biometricServiceProvider)
            .authenticate(l10n.settingsBiometricActivateReason);
        if (!ok) {
          messenger.showSnackBar(
              SnackBar(content: Text(l10n.settingsBiometricEnableFailed)));
          return;
        }
      }
      final repo = await ref.read(settingsRepoProvider.future);
      final current = await repo.get();
      current.biometricEnabled = value;
      await repo.update(current);
      ref.invalidate(appSettingsProvider);
      ref.invalidate(settingsRepoProvider);
    } catch (_) {
      messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsBiometricEnableFailed)));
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
          return _tile(
              l10n: l10n,
              subtitle: l10n.settingsBiometricNeedsPin,
              value: false,
              onChanged: null);
        }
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
            final value = canEnable && settings.biometricEnabled;
            return _tile(
                l10n: l10n,
                subtitle: subtitle,
                value: value,
                onChanged: (canEnable && !_busy) ? _onToggle : null);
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
