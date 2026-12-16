import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_radii.dart';
import 'package:noova_finance/theme/app_theme.dart';

/// Hero card: "Disponible para gastar" (saldo − compromisos pendientes),
/// with saldo total and delta vs previous quincena below.
class SaldoCard extends StatelessWidget {
  final String disponibleFormatted;
  final String saldoFormatted;
  final String pendingFormatted;
  final String deltaFormatted;
  final bool deltaPositive;

  const SaldoCard({
    super.key,
    required this.disponibleFormatted,
    required this.saldoFormatted,
    required this.pendingFormatted,
    required this.deltaFormatted,
    required this.deltaPositive,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.hero, Color.lerp(c.hero, c.primary, 0.18)!],
        ),
        borderRadius: AppRadii.standard.brXl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  size: 18, color: c.onHero.withValues(alpha: 0.85)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.saldoDisponible,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: c.onHero.withValues(alpha: 0.85),
                        fontSize: 12,
                        letterSpacing: 1.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              disponibleFormatted,
              maxLines: 1,
              style: TextStyle(
                color: c.onHero,
                fontSize: 40,
                fontWeight: FontWeight.bold,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.saldoTotal(saldoFormatted),
                  style: TextStyle(
                      color: c.onHero.withValues(alpha: 0.85), fontSize: 12)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: c.onHero.withValues(alpha: 0.14),
                  borderRadius: AppRadii.standard.brPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                        deltaPositive
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 12,
                        color: c.onHero),
                    const SizedBox(width: 2),
                    Text(deltaFormatted,
                        style: TextStyle(color: c.onHero, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(l10n.saldoPending(pendingFormatted),
                style: TextStyle(
                    color: c.onHero.withValues(alpha: 0.7), fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
