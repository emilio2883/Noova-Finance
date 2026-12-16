import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import '../../../shared/widgets/main_nav_bar.dart';
import '../../../theme/app_theme.dart';

/// Public-facing privacy policy. The same document lives at [privacyPolicyUrl]
/// and must be kept in sync with PRIVACY.md at the repository root.
const String privacyPolicyUrl =
    'https://github.com/emilio2883/Noova-Finance/blob/main/PRIVACY.md';

class SettingsPrivacyScreen extends StatelessWidget {
  const SettingsPrivacyScreen({super.key});

  String _tr(BuildContext c, String es, String en) =>
      Localizations.localeOf(c).languageCode == 'en' ? en : es;

  Future<void> _open(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(privacyPolicyUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_tr(context, 'No se pudo abrir el enlace.',
            'Could not open the link.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final app = context.app;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPrivacyTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        children: [
          Text(
            _tr(
              context,
              'Noova Finance es 100% offline. Tus datos financieros, tu nombre y tu foto se guardan únicamente en tu dispositivo. No hay cuentas, servidores ni analítica.',
              'Noova Finance is 100% offline. Your financial data, name and photo are stored only on your device. There are no accounts, servers or analytics.',
            ),
            style: const TextStyle(fontSize: 15, height: 1.45),
          ),
          const SizedBox(height: 12),
          Text(
            _tr(
              context,
              'El micrófono se usa solo para el dictado local de movimientos. El acceso a notificaciones de Google Wallet es opcional y solo lee pagos de Wallet. Los respaldos los exportas tú y se quedan en tus archivos.',
              'The microphone is used only for local transaction dictation. Google Wallet notification access is optional and only reads Wallet payments. Backups are exported by you and stay in your files.',
            ),
            style: TextStyle(
                fontSize: 14, height: 1.45, color: app.colors.textSecondary),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            key: const ValueKey('settings_privacy_open'),
            onPressed: () => _open(context),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(l10n.settingsPrivacyOpen),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
