import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/money_format.dart';
import '../../../core/utils/decimal_utils.dart';
import '../../../core/utils/i18n_lite.dart';
import '../../../data/services/retirement_calculator.dart';

class InfoTooltip extends StatelessWidget {
  final String text;
  final double size;
  const InfoTooltip(this.text, {super.key, this.size = 16});

  void _open(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Más información', 'More information')),
        content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr(context, 'Cerrar', 'Close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Semantics(
      label: text,
      button: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(Icons.help_outline, size: size, color: c.textSecondary),
        ),
      ),
    );
  }
}

class RetirementKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String? tooltip;
  final Color? valueColor;
  final IconData? icon;

  const RetirementKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.tooltip,
    this.valueColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Card(
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: EdgeInsets.all(app.spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: app.colors.primary),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: app.colors.textSecondary,
                    ),
                  ),
                ),
                if (tooltip != null) InfoTooltip(tooltip!, size: 14),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: valueColor ?? app.colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReadinessGauge extends StatelessWidget {
  final int readiness;
  const ReadinessGauge({super.key, required this.readiness});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final color = readiness >= 80
        ? c.success
        : readiness >= 50
        ? c.warning
        : c.expense;
    return Card(
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: readiness / 100,
                    strokeWidth: 7,
                    backgroundColor: c.border,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                  Center(
                    child: Text(
                      '$readiness',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        tr(context, 'Preparación (readiness)', 'Readiness'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const InfoTooltip(
                        'Cobertura estimada del capital proyectado frente al necesario. No es una probabilidad ni una promesa.',
                      ),
                    ],
                  ),
                  Text(
                    tr(
                      context,
                      'Cobertura, no probabilidad.',
                      'Coverage, not probability.',
                    ),
                    style: TextStyle(fontSize: 11, color: c.textSecondary),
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

class ScenarioFanChart extends StatelessWidget {
  final RetirementInputs inputs;
  final Decimal? target;
  const ScenarioFanChart({super.key, required this.inputs, this.target});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final cons = RetirementCalculator.projectionSeries(inputs, 450);
    final base = RetirementCalculator.projectionSeries(
      inputs,
      inputs.rendimientoBps,
    );
    final opt = RetirementCalculator.projectionSeries(inputs, 850);
    final maxY = [
      ...cons.map((e) => e.toDouble()),
      ...base.map((e) => e.toDouble()),
      ...opt.map((e) => e.toDouble()),
    ].reduce((a, b) => a > b ? a : b);
    List<FlSpot> spots(List<dynamic> values) => [
      for (var i = 0; i < values.length; i++)
        FlSpot(i.toDouble(), (values[i] as dynamic).toDouble()),
    ];
    return Card(
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 20, 8),
        child: SizedBox(
          height: 230,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY * 1.1,
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 52,
                    getTitlesWidget: (v, meta) => Text(
                      MoneyFormat.compact(DecimalUtils.fromDouble(v)),
                      style: TextStyle(fontSize: 9, color: c.textSecondary),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: (base.length / 5).ceilToDouble(),
                    getTitlesWidget: (v, meta) => Text(
                      '${inputs.edadActual + v.toInt()}',
                      style: TextStyle(fontSize: 9, color: c.textSecondary),
                    ),
                  ),
                ),
              ),
              extraLinesData: target == null
                  ? const ExtraLinesData()
                  : ExtraLinesData(
                      horizontalLines: [
                        HorizontalLine(
                          y: target!.toDouble(),
                          color: c.warning,
                          strokeWidth: 1,
                          dashArray: [6, 4],
                        ),
                      ],
                    ),
              lineBarsData: [
                _line(spots(cons), c.expense),
                _line(spots(base), c.primary),
                _line(spots(opt), c.success),
              ],
            ),
          ),
        ),
      ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) => LineChartBarData(
    spots: spots,
    isCurved: true,
    barWidth: 2,
    color: color,
    dotData: const FlDotData(show: false),
  );
}
