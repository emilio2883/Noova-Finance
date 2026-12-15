import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../../core/app_flags.dart';
import '../../../data/providers.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../settings/settings_providers.dart';

/// Shared settings for the Inversiones feature.
///
/// Used by both entry points (Nivel Pro → /investments and Ajustes →
/// /settings/inversiones) so every feature setting stays in sync.
class InvestmentsSettingsSection extends ConsumerWidget {
  const InvestmentsSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(appSettingsProvider);
    return settingsAsync.maybeWhen(
      data: (settings) => Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: SwitchListTile(
          key: const ValueKey('settings_item_investments_show'),
          dense: true,
          visualDensity: VisualDensity.compact,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          secondary: const Icon(Icons.trending_up, size: 20),
          title: Text(
            l10n.settingsInvestmentsShow,
            style: const TextStyle(fontSize: 13),
          ),
          value: settings.investmentsEnabled,
          onChanged: (v) async {
            final repo = await ref.read(settingsRepoProvider.future);
            final s = await repo.get();
            s.investmentsEnabled = v;
            await repo.update(s);
            AppFlags.investmentsEnabled = v;
            ref.read(investmentsEnabledProvider.notifier).state = v;
            ref.invalidate(appSettingsProvider);
            ref.invalidate(settingsRepoProvider);
            ref.invalidate(dashboardProvider);
          },
        ),
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}
