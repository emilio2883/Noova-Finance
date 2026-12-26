import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/app_locale.dart';
import '../../../core/locale_provider.dart';
import '../../../core/utils/i18n_lite.dart';
import '../../../shared/widgets/main_nav_bar.dart';

/// Idioma — selector real (Cambio 4 / spec 006). Ofrece exactamente tres
/// opciones: Auto (seguir el sistema) · Español · English, con **default
/// Español**. La selección se aplica **en vivo** (rebuild del MaterialApp vía
/// `localeModeProvider`) y se **persiste** en `AppSettings.localeMode`.
class SettingsLanguageScreen extends ConsumerWidget {
  const SettingsLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final app = context.app;
    final mode = ref.watch(localeModeProvider);

    void select(AppLocaleMode m) =>
        ref.read(localeModeProvider.notifier).setMode(m);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.langTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            child: Text(
              l10n.langDescription,
              style: TextStyle(color: app.colors.textSecondary, fontSize: 13),
            ),
          ),
          RadioListTile<AppLocaleMode>(
            key: const ValueKey('lang_option_system'),
            value: AppLocaleMode.system,
            groupValue: mode,
            onChanged: (m) => select(m ?? AppLocaleMode.system),
            title: Text(l10n.langModeSystem),
            secondary: Icon(
              Icons.brightness_auto_outlined,
              color: app.colors.primary,
            ),
          ),
          RadioListTile<AppLocaleMode>(
            key: const ValueKey('lang_option_es'),
            value: AppLocaleMode.es,
            groupValue: mode,
            onChanged: (m) => select(m ?? AppLocaleMode.es),
            title: Text(l10n.langModeSpanish),
            secondary: Icon(Icons.translate, color: app.colors.primary),
          ),
          RadioListTile<AppLocaleMode>(
            key: const ValueKey('lang_option_en'),
            value: AppLocaleMode.en,
            groupValue: mode,
            onChanged: (m) => select(m ?? AppLocaleMode.en),
            title: Text(l10n.langModeEnglish),
            secondary: Icon(Icons.translate, color: app.colors.primary),
          ),
          const Divider(height: 24),
          ListTile(
            key: const ValueKey('settings_currency_open'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.payments_outlined, color: app.colors.primary),
            title: Text(tr(context, 'Moneda', 'Currency')),
            subtitle: Text(
              tr(
                context,
                'Moneda de visualización (LATAM)',
                'Display currency (LATAM)',
              ),
              style: TextStyle(color: app.colors.textSecondary, fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/moneda'),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.langHelper,
              style: TextStyle(color: app.colors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MainNavBar(location: '/settings'),
    );
  }
}
