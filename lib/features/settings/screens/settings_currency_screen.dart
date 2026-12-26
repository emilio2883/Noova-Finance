import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:noova_finance/core/utils/currency.dart';
import 'package:noova_finance/core/utils/money_format.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/i18n_lite.dart';
import '../../../data/providers.dart';
import '../settings_providers.dart';

/// Currency selector (Option A: one display currency per user). It does NOT
/// convert values; it only changes the symbol and decimals used to display
/// amounts across the app.
class SettingsCurrencyScreen extends ConsumerWidget {
  const SettingsCurrencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.app.colors;
    final cur =
        ref.watch(appSettingsProvider).valueOrNull?.defaultCurrency ?? 'USD';
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Moneda', 'Currency'))),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              tr(
                context,
                'Elige la moneda con la que se muestran tus montos. No '
                    'convierte valores: solo cambia el símbolo y los decimales.',
                'Choose the currency used to display amounts. It does not '
                    'convert values: it only changes the symbol and decimals.',
              ),
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          ),
          for (final m in kCurrencies)
            ListTile(
              key: ValueKey('currency_${m.code}'),
              title: Text('${m.code} · ${m.name}'),
              subtitle: Text(
                '${m.symbol}  ·  ${m.decimals} '
                '${tr(context, 'decimales', 'decimals')}',
                style: TextStyle(fontSize: 11, color: c.textSecondary),
              ),
              trailing: m.code == cur
                  ? Icon(Icons.check_circle, color: c.primary)
                  : null,
              onTap: () async {
                final repo = await ref.read(settingsRepoProvider.future);
                final s = await repo.get();
                s.defaultCurrency = m.code;
                await repo.update(s);
                MoneyFormat.configure(currencyFor(m.code));
                ref.invalidate(appSettingsProvider);
                ref.invalidate(settingsRepoProvider);
              },
            ),
        ],
      ),
    );
  }
}
