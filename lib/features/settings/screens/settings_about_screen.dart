import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

/// Acerca de — información y versión (inventario #20). Mismo diálogo que hoy.
class SettingsAboutScreen extends ConsumerWidget {
  const SettingsAboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsItemTile(
              key: const ValueKey('settings_item_about'),
              icon: Icons.info_outline,
              title: 'Acerca de Noova Finance',
              subtitle: 'Versión 1.1 · 100% offline, datos locales',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Noova Finance',
                applicationVersion: '1.1',
                children: const [
                  Text(
                      'Finanzas personales 100% offline. Tus datos nunca salen del dispositivo.'),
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
