import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_radii.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../shared/ui/money_text.dart';

/// Hero card: "Disponible para gastar" (saldo − compromisos pendientes),
/// with saldo total and delta vs previous quincena below.
class SaldoCard extends StatelessWidget {
  final String disponibleFormatted;
  final String saldoFormatted;
  final String pendingFormatted;
  final String deltaFormatted;
  final bool deltaPositive;

  /// Optional exact value for the hero amount, so the cents can render smaller
  /// (spec 040). Falls back to [disponibleFormatted] when null.
  final Decimal? disponibleValue;

  const SaldoCard({
    super.key,
    required this.disponibleFormatted,
    required this.saldoFormatted,
    required this.pendingFormatted,
    required this.deltaFormatted,
    required this.deltaPositive,
    this.disponibleValue,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final t = context.app.typography;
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
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: c.onHero.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.saldoDisponible,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.label.copyWith(
                    color: c.onHero.withValues(alpha: 0.85),
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: disponibleValue != null
                ? MoneyText(
                    value: disponibleValue!,
                    size: 40,
                    color: c.onHero,
                    weight: FontWeight.w700,
                  )
                : Text(
                    disponibleFormatted,
                    maxLines: 1,
                    style: t.moneyHero.copyWith(color: c.onHero, fontSize: 40),
                  ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.saldoTotal(saldoFormatted),
                style: t.caption.copyWith(
                  color: c.onHero.withValues(alpha: 0.85),
                ),
              ),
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
                      deltaPositive ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12,
                      color: c.onHero,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      deltaFormatted,
                      style: t.caption.copyWith(color: c.onHero),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.saldoPending(pendingFormatted),
              style: t.caption.copyWith(color: c.onHero.withValues(alpha: 0.7)),
            ),
          ),
        ],
      ),
    );
  }
}
