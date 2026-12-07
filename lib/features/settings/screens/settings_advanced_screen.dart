import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

/// Funciones Avanzadas — agrupa Inversiones y Préstamos.
class SettingsAdvancedScreen extends StatelessWidget {
  const SettingsAdvancedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Funciones Avanzadas')),
      body: ListView(
        children: [
          const SettingsSectionLabel('GESTIÓN AVANZADA'),
          SettingsItemTile(
            icon: Icons.trending_up,
            title: l10n.settingsInvestmentsTitle,
            subtitle: 'Portafolio, fondos y patrimonio',
            onTap: () => context.push('/settings/inversiones'),
          ),
          SettingsItemTile(
            icon: Icons.account_balance_outlined,
            title: 'Préstamos / Deudas',
            subtitle: 'Amortización, condiciones y estrategias',
            onTap: () => context.push('/settings/prestamos'),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
