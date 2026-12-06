import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/core/utils/money_format.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

/// "Patrimonio neto" card: net worth = cash + investments − loans debt.
///
/// The debt is **subtracted** from net worth (product decision for Préstamos,
/// feature 013). All amounts are exact [Decimal]; money is never `double`.
class NetWorthCard extends StatelessWidget {
  final Decimal cash;
  final Decimal invValue;
  final Decimal debt;

  const NetWorthCard({
    super.key,
    required this.cash,
    required this.invValue,
    required this.debt,
  });

  /// Cash + investments − outstanding loan debt.
  Decimal get net => cash + invValue - debt;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.dashNetWorth,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(MoneyFormat.format(net),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.dashCashInvestments(
                  MoneyFormat.format(cash), MoneyFormat.format(invValue)),
              style: TextStyle(fontSize: 11, color: app.colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Explicit consolidated loan-debt card (Préstamos, feature 013).
///
/// Shows the sum of the outstanding balance of **active** loans. Rendered only
/// when there is debt (`debt > 0`); tapping it opens the loans screen.
class DebtCard extends StatelessWidget {
  final Decimal debt;
  final VoidCallback? onTap;

  const DebtCard({super.key, required this.debt, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (debt <= Decimal.zero) return const SizedBox.shrink();
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading:
            Icon(Icons.account_balance_outlined, color: app.colors.expense),
        title: Text(l10n.dashDebt,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(l10n.dashDebtSubtitle,
            style: TextStyle(fontSize: 12, color: app.colors.textSecondary)),
        trailing: Text(
          MoneyFormat.format(debt),
          style:
              TextStyle(fontWeight: FontWeight.bold, color: app.colors.expense),
        ),
        onTap: onTap,
      ),
    );
  }
}
