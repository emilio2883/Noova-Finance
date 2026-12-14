import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../../shared/widgets/main_nav_bar.dart';
import '../../loans/widgets/loans_settings_section.dart';
import '../settings_providers.dart';
import '../widgets/settings_tiles.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;

/// Préstamos y Deudas — misma configuración que la feature (widget compartido)
/// + acceso directo. El nombre y los switches son idénticos en ambos lados.
class SettingsLoansScreen extends ConsumerWidget {
  const SettingsLoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(appSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loansTitle)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            settingsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (settings) => Column(
                children: [
                  const LoansSettingsSection(),
                  SettingsItemTile(
                    icon: Icons.list_alt,
                    title: _tr(context, 'Abrir Préstamos y Deudas',
                        'Open Loans & Debts'),
                    subtitle: _tr(
                        context,
                        'Gestionar préstamos, pagos y estrategias',
                        'Manage loans, payments and strategies'),
                    enabled: settings.loansEnabled,
                    onTap: () => context.push('/loans'),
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
