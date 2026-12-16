import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Funciones Básicas — agrupa Préstamos, Metas y Suscripciones (Nivel 101).
class SettingsBasicScreen extends StatelessWidget {
  const SettingsBasicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(_tr(context, 'Funciones Básicas', 'Basic features'))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          SettingsSectionLabel(_tr(context, 'GESTIÓN BÁSICA', 'BASIC')),
          SettingsItemTile(
            key: const ValueKey('settings_item_budgets'),
            icon: Icons.pie_chart_outline,
            title: l10n.navPresupuestos,
            subtitle: _tr(
                context, 'Presupuestos por categoría', 'Budgets by category'),
            onTap: () => context.push('/budgets'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_item_goals'),
            icon: Icons.savings_outlined,
            title: l10n.navMetas,
            subtitle: _tr(context, 'Metas de ahorro y aportes',
                'Savings goals and contributions'),
            onTap: () => context.push('/goals'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_item_subscriptions'),
            icon: Icons.subscriptions_outlined,
            title: l10n.settingsGeneralSubscriptions,
            subtitle: l10n.settingsGeneralSubscriptionsSub,
            onTap: () => context.push('/subscriptions'),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
