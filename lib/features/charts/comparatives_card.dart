import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/theme/app_theme.dart';
import 'package:noova_finance/l10n/app_localizations.dart';
import '../../core/utils/money_format.dart';
import 'comparatives.dart';

/// Current-vs-previous comparatives card (reused in Inicio).
class ComparativesCard extends StatelessWidget {
  final ComparativesResult result;
  final String label;
  const ComparativesCard(
      {super.key, required this.result, required this.label});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    final r = result;

    Widget deltaRow(StatDelta s,
        {required bool inverse, required String label}) {
      final up = s.up;
      final good = inverse ? !up : up;
      final color = s.delta == Decimal.zero
          ? app.colors.textSecondary
          : (good ? app.colors.income : app.colors.expense);
      final icon = s.delta == Decimal.zero
          ? Icons.remove
          : (up ? Icons.arrow_upward : Icons.arrow_downward);
      return Padding(
        padding: EdgeInsets.symmetric(vertical: app.spacing.xs),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(MoneyFormat.format(s.current),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
            SizedBox(width: app.spacing.sm),
            Icon(icon, size: 16, color: color),
            Text('${s.pct.abs().toStringAsFixed(0)}%',
                style: TextStyle(
                    fontSize: 12, color: color, fontWeight: FontWeight.w700)),
          ],
        ),
      );
    }

    Widget promedio(String l, Decimal v) => Padding(
          padding: EdgeInsets.symmetric(vertical: app.spacing.xxs),
          child: Row(
            children: [
              Expanded(
                child: Text(l, style: const TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(MoneyFormat.format(v),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );

    return Card(
      margin: EdgeInsets.symmetric(
          horizontal: app.spacing.md, vertical: app.spacing.xs),
      child: Padding(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.comparativeTitle,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            SizedBox(height: app.spacing.xxs),
            Text(l10n.comparativeVsPrevious(label),
                style:
                    TextStyle(fontSize: 12, color: app.colors.textSecondary)),
            SizedBox(height: app.spacing.sm),
            deltaRow(r.gasto, inverse: true, label: l10n.commonExpense),
            deltaRow(r.ingreso, inverse: false, label: l10n.commonIncome),
            deltaRow(r.utilidad, inverse: false, label: l10n.utilidadUtilidad),
            Divider(height: app.spacing.lg, color: app.colors.divider),
            promedio(l10n.comparativeAvgDaily, r.gastoDiarioPromedio),
            promedio(l10n.comparativeAvgMonth3m, r.gastoMesPromedio),
            promedio(l10n.comparativeAvgBiweek3m, r.gastoQuincenaPromedio),
            promedio(l10n.comparativeAvgIncomeMonth3m, r.ingresoMesPromedio),
            Padding(
              padding: EdgeInsets.only(top: app.spacing.sm),
              child: Row(
                children: [
                  Icon(
                      r.tendenciaGastoPct >= 0
                          ? Icons.trending_up
                          : Icons.trending_down,
                      size: 16,
                      color: r.tendenciaGastoPct >= 0
                          ? app.colors.expense
                          : app.colors.income),
                  SizedBox(width: app.spacing.xs),
                  Expanded(
                    child: Text(
                        l10n.comparativeSpendTrend(
                            r.tendenciaGastoPct.abs().toStringAsFixed(0)),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
            if (r.topSubidaNombre != null)
              Padding(
                padding: EdgeInsets.only(top: app.spacing.xs),
                child: Row(
                  children: [
                    Icon(Icons.arrow_upward,
                        size: 14, color: app.colors.expense),
                    SizedBox(width: app.spacing.xs),
                    Expanded(
                      child: Text(
                          l10n.comparativeTopRise(r.topSubidaNombre!,
                              MoneyFormat.format(r.topSubidaMonto)),
                          style: TextStyle(
                              fontSize: 12, color: app.colors.expense)),
                    ),
                  ],
                ),
              ),
            if (r.topBajadaNombre != null)
              Padding(
                padding: EdgeInsets.only(top: app.spacing.xxs),
                child: Row(
                  children: [
                    Icon(Icons.arrow_downward,
                        size: 14, color: app.colors.income),
                    SizedBox(width: app.spacing.xs),
                    Expanded(
                      child: Text(
                          l10n.comparativeTopFall(r.topBajadaNombre!,
                              MoneyFormat.format(r.topBajadaMonto)),
                          style: TextStyle(
                              fontSize: 12, color: app.colors.income)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
