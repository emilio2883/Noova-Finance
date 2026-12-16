import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

/// Acerca de — información y versión (inventario #20). Mismo diálogo que hoy.
class SettingsAboutScreen extends ConsumerWidget {
  const SettingsAboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsAboutTitle)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsItemTile(
              key: const ValueKey('settings_item_about'),
              icon: Icons.info_outline,
              title: l10n.settingsAboutItemTitle,
              subtitle: l10n.settingsAboutVersion,
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Noova Finance',
                applicationVersion: '1.1',
                children: [
                  Text(l10n.settingsAboutBody),
                ],
              ),
            ),
            SettingsItemTile(
              key: const ValueKey('settings_item_privacy'),
              icon: Icons.privacy_tip_outlined,
              title: l10n.settingsPrivacyTitle,
              subtitle: l10n.settingsPrivacySub,
              onTap: () => context.push('/settings/privacy'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
