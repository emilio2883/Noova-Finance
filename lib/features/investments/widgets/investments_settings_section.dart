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
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.settingsInvestmentsTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                key: const ValueKey('settings_item_investments_show'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(l10n.settingsInvestmentsShow),
                subtitle: Text(l10n.settingsInvestmentsShowSub),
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
              const Divider(height: 1),
              SwitchListTile(
                key: const ValueKey('settings_item_investments_nav_reminder'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(l10n.settingsInvestmentsNavReminder),
                subtitle: Text(l10n.settingsInvestmentsNavReminderSub),
                value: settings.navReminderEnabled,
                onChanged: (v) async {
                  final repo = await ref.read(settingsRepoProvider.future);
                  final s = await repo.get();
                  s.navReminderEnabled = v;
                  await repo.update(s);
                  ref.invalidate(appSettingsProvider);
                  ref.invalidate(settingsRepoProvider);
                },
              ),
            ],
          ),
        ),
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}
