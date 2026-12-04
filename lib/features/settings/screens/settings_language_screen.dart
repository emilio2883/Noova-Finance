import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../../shared/widgets/main_nav_bar.dart';

/// Idioma — grupo reservado (FR-005). Muestra un aviso de "Próximamente" y
/// NO ofrece controles funcionales (el selector real llega en el Cambio 4).
class SettingsLanguageScreen extends ConsumerWidget {
  const SettingsLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = context.app;
    return Scaffold(
      appBar: AppBar(title: const Text('Idioma')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language, size: 48, color: app.colors.primary),
              const SizedBox(height: 16),
              const Text(
                'Próximamente',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'El selector de idioma estará disponible en una próxima actualización.',
                textAlign: TextAlign.center,
                style: TextStyle(color: app.colors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
