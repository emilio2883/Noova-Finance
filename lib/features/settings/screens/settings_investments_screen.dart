import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../../shared/widgets/main_nav_bar.dart';
import '../../investments/widgets/investments_settings_section.dart';
import '../settings_providers.dart';
import '../widgets/settings_tiles.dart';

/// Inversiones y Portafolio — misma configuración que la feature (widget
/// compartido) + acceso directo. Nombre y switches idénticos en ambos lados.
class SettingsInvestmentsScreen extends ConsumerWidget {
  const SettingsInvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(appSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsInvestmentsTitle)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            settingsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (settings) => Column(
                children: [
                  const InvestmentsSettingsSection(),
                  SettingsItemTile(
                    key: const ValueKey('settings_item_investments_portfolio'),
                    icon: Icons.trending_up,
                    title: l10n.settingsInvestmentsPortfolio,
                    subtitle: l10n.settingsInvestmentsPortfolioSub,
                    enabled: settings.investmentsEnabled,
                    onTap: () => context.push('/investments'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
