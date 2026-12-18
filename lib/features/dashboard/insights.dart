import 'package:decimal/decimal.dart';

import 'package:noova_finance/l10n/app_localizations.dart';

import '../../core/utils/money_format.dart';
import 'providers/dashboard_provider.dart';

enum InsightTone { positive, negative, warning, neutral }

/// One actionable/at-a-glance insight for the dashboard.
class Insight {
  final String title;
  final String subtitle;
  final InsightTone tone;
  const Insight(this.title, this.subtitle, this.tone);
}

/// Derives a short list of insights from the aggregated dashboard data.
List<Insight> buildInsights(DashboardData d, AppLocalizations l10n) {
  final out = <Insight>[];

  if (d.utilidadTotalAnio > Decimal.zero) {
    out.add(
      Insight(
        l10n.dashInsightPositiveTitle,
        l10n.dashInsightPositiveSub(MoneyFormat.format(d.utilidadTotalAnio)),
        InsightTone.positive,
      ),
    );
  } else if (d.utilidadTotalAnio < Decimal.zero) {
    out.add(
      Insight(
        l10n.dashInsightDeficitTitle,
        l10n.dashInsightDeficitSub(
          MoneyFormat.format(d.utilidadTotalAnio.abs()),
        ),
        InsightTone.negative,
      ),
    );
  }

  final withSpend = d.categorySpending
      .where((s) => s.total > Decimal.zero)
      .toList();
  if (withSpend.isNotEmpty) {
    final top = withSpend.first;
    out.add(
      Insight(
        l10n.dashInsightTopSpendTitle(top.parent.name),
        l10n.dashInsightTopSpendSub(MoneyFormat.format(top.total)),
        InsightTone.neutral,
      ),
    );
  }

  final comp = d.comparatives.gasto;
  if (comp.previous > Decimal.zero && comp.delta != Decimal.zero) {
    final pct = comp.pct.abs().toStringAsFixed(0);
    out.add(
      Insight(
        comp.up
            ? l10n.dashInsightCompareUpTitle(pct)
            : l10n.dashInsightCompareDownTitle(pct),
        l10n.dashInsightCompareSub(
          MoneyFormat.format(comp.current),
          MoneyFormat.format(comp.previous),
        ),
        comp.up ? InsightTone.warning : InsightTone.positive,
      ),
    );
  }

  for (final s in d.categorySpending.where((s) => s.hasBudget)) {
    if (s.percentUsed >= 100) {
      out.add(
        Insight(
          l10n.dashInsightOverTitle(s.parent.name),
          l10n.dashInsightBudgetSub(s.percentUsed),
          InsightTone.negative,
        ),
      );
    } else if (s.percentUsed >= 80) {
      out.add(
        Insight(
          l10n.dashInsightNearTitle(s.parent.name),
          l10n.dashInsightBudgetSub(s.percentUsed),
          InsightTone.warning,
        ),
      );
    }
    if (out.length >= 4) break;
  }

  return out.take(3).toList();
}
