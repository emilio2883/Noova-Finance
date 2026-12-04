import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/main_nav_bar.dart';
import 'widgets/settings_tiles.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          SettingsItemTile(
            key: const ValueKey('settings_group_general'),
            icon: Icons.tune,
            title: 'General',
            subtitle: 'Gestión, búsqueda, seguridad y voz',
            onTap: () => context.push('/settings/general'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_apariencia'),
            icon: Icons.palette_outlined,
            title: 'Apariencia',
            subtitle: 'Tema de la aplicación',
            onTap: () => context.push('/settings/apariencia'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_inversiones'),
            icon: Icons.trending_up,
            title: 'Inversiones/Portafolio',
            subtitle: 'Portafolio y recordatorios de cuotas',
            onTap: () => context.push('/settings/inversiones'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_datos'),
            icon: Icons.backup_outlined,
            title: 'Datos y respaldos',
            subtitle: 'Importar, exportar, respaldar y restaurar',
            onTap: () => context.push('/settings/datos'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_idioma'),
            icon: Icons.language,
            title: 'Idioma',
            subtitle: 'Idioma de la aplicación',
            onTap: () => context.push('/settings/idioma'),
          ),
          SettingsItemTile(
            key: const ValueKey('settings_group_acerca'),
            icon: Icons.info_outline,
            title: 'Acerca de',
            subtitle: 'Información y versión',
            onTap: () => context.push('/settings/acerca'),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
