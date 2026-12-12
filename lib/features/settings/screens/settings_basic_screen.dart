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
        children: [
          SettingsSectionLabel(_tr(context, 'GESTIÓN BÁSICA', 'BASIC')),
          SettingsItemTile(
            key: const ValueKey('settings_item_loans'),
            icon: Icons.account_balance_outlined,
            title: _tr(context, 'Préstamo', 'Loan'),
            subtitle: _tr(
                context,
                'Amortización, condiciones y estrategias de pago',
                'Amortization, terms and payment strategies'),
            onTap: () => context.push('/loans'),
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
