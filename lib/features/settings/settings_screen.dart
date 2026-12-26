import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../shared/widgets/main_nav_bar.dart';
import 'widgets/settings_tiles.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Settings hub — índice agrupado de Ajustes (spec 005 / ADR-005).
///
/// Muestra exactamente seis grupos de primer nivel. Cada grupo abre su propia
/// pantalla hija (`/settings/<grupo>`) con una lista plana de ajustes, de modo
/// que toda función queda a **≤2 toques** desde esta raíz (1 = abrir grupo,
/// 2 = operar el ajuste). No muestra interruptores inline: la uniformidad del
/// patrón drill-down es deliberada (ADR-005).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          SettingsItemTile(
            key: const ValueKey('settings_group_general'),
            icon: Icons.tune,
            title: l10n.settingsGroupGeneral,
            subtitle: l10n.settingsGroupGeneralSub,
            onTap: () => context.push('/settings/general'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_apariencia'),
            icon: Icons.palette_outlined,
            title: l10n.settingsGroupApariencia,
            subtitle: l10n.settingsGroupAparienciaSub,
            onTap: () => context.push('/settings/apariencia'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_basicas'),
            icon: Icons.school_outlined,
            title: _tr(context, 'Funciones Básicas', 'Basic features'),
            subtitle: _tr(
              context,
              'Préstamos, Metas y Suscripciones',
              'Loans, Goals and Subscriptions',
            ),
            onTap: () => context.push('/settings/basicas'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_avanzadas'),
            icon: Icons.auto_awesome_motion,
            title: _tr(context, 'Funciones Avanzadas', 'Advanced features'),
            subtitle: _tr(
              context,
              'Inversiones y Préstamos',
              'Investments and Loans',
            ),
            onTap: () => context.push('/settings/avanzadas'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_datos'),
            icon: Icons.backup_outlined,
            title: l10n.settingsGroupDatos,
            subtitle: l10n.settingsGroupDatosSub,
            onTap: () => context.push('/settings/datos'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_seguridad'),
            icon: Icons.security,
            title: l10n.settingsGeneralSecurity,
            subtitle: l10n.settingsGeneralPinSub,
            onTap: () => context.push('/settings/seguridad'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_idioma'),
            icon: Icons.language,
            title: l10n.settingsGroupIdioma,
            subtitle: l10n.settingsGroupIdiomaSub,
            onTap: () => context.push('/settings/idioma'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_moneda'),
            icon: Icons.payments_outlined,
            title: _tr(context, 'Moneda', 'Currency'),
            subtitle: _tr(
              context,
              'Moneda de visualización',
              'Display currency',
            ),
            onTap: () => context.push('/settings/moneda'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_acerca'),
            icon: Icons.info_outline,
            title: l10n.settingsGroupAcerca,
            subtitle: l10n.settingsGroupAcercaSub,
            onTap: () => context.push('/settings/acerca'),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
