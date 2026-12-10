import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../widgets/settings_tiles.dart';

String _tr(BuildContext c, String es, String en) =>
    Localizations.localeOf(c).languageCode == 'en' ? en : es;


/// Funciones Avanzadas — agrupa Inversiones y Préstamos.
class SettingsAdvancedScreen extends StatelessWidget {
  const SettingsAdvancedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_tr(context, 'Funciones Avanzadas', 'Advanced features'))),
      body: ListView(
        children: [
          SettingsSectionLabel(_tr(context, 'GESTIÓN AVANZADA', 'ADVANCED')),
          SettingsItemTile(
            icon: Icons.trending_up,
            title: l10n.settingsInvestmentsTitle,
            subtitle: _tr(context, 'Portafolio, fondos y patrimonio', 'Portfolio, funds and net worth'),
            onTap: () => context.push('/settings/inversiones'),
          ),
          SettingsItemTile(
            icon: Icons.account_balance_outlined,
            title: _tr(context, 'Préstamos / Deudas', 'Loans / Debts'),
            subtitle: _tr(context, 'Amortización, condiciones y estrategias', 'Amortization, terms and strategies'),
            onTap: () => context.push('/settings/prestamos'),
          ),
          SettingsItemTile(
            icon: Icons.document_scanner_outlined,
            title: _tr(context, 'OCR de recibos', 'Receipt OCR'),
            subtitle: _tr(context, 'Escanea una factura y propone el gasto',
                'Scan a receipt and suggest the expense'),
            onTap: () => context.push('/receipts/ocr'),
          ),
          SettingsItemTile(
            icon: Icons.beach_access_outlined,
            title: _tr(context, 'Mi Retiro', 'My Retirement'),
            subtitle: _tr(context, 'Simulador y productos privados de retiro',
                'Private retirement simulator and products'),
            onTap: () => context.push('/settings/retiro'),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
