import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/i18n_lite.dart';
import '../../../data/models/loan.dart';
import '../../../data/services/loan_calculator.dart';
import 'loan_widgets.dart';

/// "Resumen" tab: KPIs, interest/principal split, balance chart, next payment
/// and payoff date. Pure presentation over a precomputed [LoanPlan].
class LoanResumenTab extends StatelessWidget {
  final Loan loan;
  final LoanPlan plan;

  const LoanResumenTab({super.key, required this.loan, required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.app.colors;

    final proximo = _proximoPago(plan);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (plan.negAmort)
          _WarningBanner(text: l10n.loansNegAmortWarning, color: c.danger),
        if (plan.alcanzadoLimite1500)
          _WarningBanner(text: l10n.loansLimitWarning, color: c.warning),
        if (plan.saldoAlPlazo != null && plan.saldoAlPlazo! > Decimal.zero)
          _WarningBanner(
            text: tr(
              context,
              'Al plazo (${loanDate(loan.fechaCulminacion!)}) queda un saldo de '
                  '${loanMoney(plan.saldoAlPlazo!)}: la cuota no amortiza todo el '
                  'préstamo. Sube la cuota, baja la tasa o amplía la fecha.',
              'At maturity (${loanDate(loan.fechaCulminacion!)}) a balance of '
                  '${loanMoney(plan.saldoAlPlazo!)} remains: the payment does not '
                  'amortize the whole loan. Raise the payment, lower the rate or '
                  'extend the date.',
            ),
            color: c.danger,
          ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _kpi(
              context,
              l10n.loansKpiCuota,
              loanMoney(plan.cuotaVigente),
              c.primary,
              160,
            ),
            _kpi(
              context,
              l10n.loansKpiSaldoActual,
              loanMoney(plan.saldoHoy),
              c.textPrimary,
              160,
            ),
            _kpi(
              context,
              l10n.loansKpiInteresTotal,
              loanMoney(plan.interesTotal),
              c.danger,
              160,
            ),
            _kpi(
              context,
              l10n.loansKpiTotalPagado,
              loanMoney(plan.totalPagadoAcum),
              c.success,
              160,
            ),
          ],
        ),
        const SizedBox(height: 14),
        LoanSectionCard(
          title: l10n.loansSplitTitle,
          child: _SplitBar(
            interes: plan.interesTotal,
            capital: plan.capitalTotal,
          ),
        ),
        LoanSectionCard(
          title: l10n.loansSaldoChartTitle,
          child: SizedBox(height: 180, child: _SaldoChart(rows: plan.rows)),
        ),
        LoanSectionCard(
          child: Column(
            children: [
              _infoRow(
                context,
                l10n.loansProximoPago,
                proximo == null
                    ? l10n.loansSinLiquidacion
                    : '${loanDate(proximo.fecha)} · ${loanMoney(proximo.totalPagado)}',
              ),
              const SizedBox(height: 8),
              _infoRow(
                context,
                l10n.loansFechaLiquidacion,
                plan.fechaLiquidacion == null
                    ? l10n.loansSinLiquidacion
                    : loanDate(plan.fechaLiquidacion!),
              ),
              if (loan.saldoBancoBps != null) ...[
                const SizedBox(height: 8),
                _infoRow(
                  context,
                  tr(context, 'Saldo según banco', 'Bank balance'),
                  loanMoney(DecimalUtils.fromBps(loan.saldoBancoBps!)),
                ),
                const SizedBox(height: 8),
                _infoRow(
                  context,
                  tr(context, 'Diferencia vs banco', 'Difference vs bank'),
                  loanMoney(
                    plan.saldoHoy - DecimalUtils.fromBps(loan.saldoBancoBps!),
                  ),
                ),
              ],
              if (loan.fechaCulminacion != null) ...[
                const SizedBox(height: 8),
                _infoRow(
                  context,
                  tr(context, 'Fecha de culminación', 'End date'),
                  loanDate(loan.fechaCulminacion!),
                ),
              ],
              const SizedBox(height: 8),
              _infoRow(
                context,
                tr(
                  context,
                  'Interés pagado a la fecha',
                  'Interest paid to date',
                ),
                loanMoney(plan.interesPagado),
              ),
              const SizedBox(height: 8),
              _infoRow(
                context,
                tr(
                  context,
                  'Capital pagado a la fecha',
                  'Principal paid to date',
                ),
                loanMoney(plan.capitalPagado),
              ),
              const SizedBox(height: 8),
              _infoRow(
                context,
                tr(context, 'Total pagado a la fecha', 'Total paid to date'),
                loanMoney(plan.totalPagadoHoy),
              ),
              const SizedBox(height: 8),
              _infoRow(
                context,
                tr(
                  context,
                  'Interés total proyectado',
                  'Total projected interest',
                ),
                loanMoney(plan.interesTotal),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpi(
    BuildContext context,
    String label,
    String value,
    Color color,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: LoanKpiCard(label: label, value: value, color: color),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    final c = context.app.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: c.textSecondary)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  AmortRow? _proximoPago(LoanPlan plan) {
    final now = DateTime.now();
    for (final r in plan.rows) {
      if (r.fecha.isAfter(now)) return r;
    }
    return plan.rows.isNotEmpty ? plan.rows.first : null;
  }
}

class _WarningBanner extends StatelessWidget {
  final String text;
  final Color color;

  const _WarningBanner({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: context.app.radii.brMd,
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 12, color: color)),
          ),
        ],
      ),
    );
  }
}

class _SplitBar extends StatelessWidget {
  final Decimal interes;
  final Decimal capital;

  const _SplitBar({required this.interes, required this.capital});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final l10n = AppLocalizations.of(context);
    final total = interes + capital;
    var interPct = 0;
    if (total > Decimal.zero) {
      interPct = (interes.toRational() / total.toRational())
          .toDecimal(scaleOnInfinitePrecision: 4)
          .shift(2)
          .toBigInt()
          .toInt()
          .clamp(0, 100);
    }
    final capPct = 100 - interPct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: context.app.radii.brSm,
          child: SizedBox(
            height: 14,
            child: Row(
              children: [
                if (interPct > 0)
                  Expanded(
                    flex: interPct,
                    child: Container(color: c.danger),
                  ),
                if (capPct > 0)
                  Expanded(
                    flex: capPct,
                    child: Container(color: c.success),
                  ),
                if (interPct == 0 && capPct == 0)
                  Expanded(child: Container(color: c.divider)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _legend(
              context,
              c.danger,
              l10n.loansSplitInteres,
              interPct,
              loanMoney(interes),
            ),
            _legend(
              context,
              c.success,
              l10n.loansSplitCapital,
              capPct,
              loanMoney(capital),
            ),
          ],
        ),
      ],
    );
  }

  Widget _legend(
    BuildContext context,
    Color color,
    String label,
    int pct,
    String amount,
  ) {
    final c = context.app.colors;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label $pct% · $amount',
          style: TextStyle(fontSize: 11, color: c.textSecondary),
        ),
      ],
    );
  }
}

class _SaldoChart extends StatelessWidget {
  final List<AmortRow> rows;

  const _SaldoChart({required this.rows});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    if (rows.isEmpty) return const SizedBox.shrink();

    // Downsample to keep the chart light.
    final maxPoints = 80;
    final step = (rows.length / maxPoints).ceil().clamp(1, rows.length);
    final spots = <FlSpot>[];
    for (var i = 0; i < rows.length; i += step) {
      spots.add(FlSpot(i.toDouble(), rows[i].saldo.toDouble()));
    }
    if (spots.isEmpty || spots.last.x != (rows.length - 1).toDouble()) {
      spots.add(
        FlSpot((rows.length - 1).toDouble(), rows.last.saldo.toDouble()),
      );
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (v) =>
              FlLine(color: c.divider, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 52,
              getTitlesWidget: (value, meta) => Text(
                _compact(value),
                style: TextStyle(fontSize: 9, color: c.textSecondary),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: c.primary,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: c.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }

  String _compact(double v) {
    if (v.abs() >= 1000000) return '\$${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '\$${(v / 1000).toStringAsFixed(0)}k';
    return '\$${v.toStringAsFixed(0)}';
  }
}
