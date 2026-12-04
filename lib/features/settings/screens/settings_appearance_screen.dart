import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../../core/theme_provider.dart';
import '../../../shared/widgets/main_nav_bar.dart';

/// Apariencia — Theme control (FR-007). Un solo ajuste: modo oscuro.
class SettingsAppearanceScreen extends ConsumerWidget {
  const SettingsAppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Apariencia')),
      body: ListView(
        children: [
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SwitchListTile(
              key: const ValueKey('settings_item_dark_mode'),
              secondary: Icon(Icons.dark_mode_outlined,
                  color: context.app.colors.primary),
              title: const Text('Modo oscuro'),
              subtitle: const Text('Desactiva para modo claro',
                  style: TextStyle(fontSize: 12)),
              value: mode == ThemeMode.dark,
              onChanged: (v) => ref.read(themeModeProvider.notifier).setDark(v),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
