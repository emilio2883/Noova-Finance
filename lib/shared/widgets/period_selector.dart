import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/date_utils.dart';

/// Period granularity used across Análisis/Consumo.
enum PeriodView { quincena, mes, anio }

extension PeriodRangeX on PeriodView {
  /// Inclusive (start, end) for [anchor] at this granularity.
  (DateTime, DateTime) range(DateTime anchor) {
    switch (this) {
      case PeriodView.quincena:
        return (
          QuincenaUtils.quincenaStart(anchor),
          QuincenaUtils.quincenaEnd(anchor),
        );
      case PeriodView.mes:
        return (
          QuincenaUtils.monthStart(anchor),
          QuincenaUtils.monthEnd(anchor),
        );
      case PeriodView.anio:
        return (QuincenaUtils.yearStart(anchor), QuincenaUtils.yearEnd(anchor));
    }
  }

  /// Localized label for the anchored period. Reuses the [chartMonthJan..Dec]
  /// catalog keys for month abbreviations and [periodYearLabel] for the year
  /// title, so nothing is hardcoded in Spanish.
  String label(AppLocalizations l10n, DateTime anchor) {
    switch (this) {
      case PeriodView.quincena:
        final month = _monthAbbr(l10n, anchor.month);
        if (anchor.day <= 15) return '$month 1-15';
        final lastDay = DateTime(anchor.year, anchor.month + 1, 0).day;
        return '$month 16-$lastDay';
      case PeriodView.mes:
        return '${_monthAbbr(l10n, anchor.month)} ${anchor.year}';
      case PeriodView.anio:
        return l10n.periodYearLabel('${anchor.year}');
    }
  }

  String _monthAbbr(AppLocalizations l10n, int month) {
    switch (month) {
      case 1:
        return l10n.chartMonthJan;
      case 2:
        return l10n.chartMonthFeb;
      case 3:
        return l10n.chartMonthMar;
      case 4:
        return l10n.chartMonthApr;
      case 5:
        return l10n.chartMonthMay;
      case 6:
        return l10n.chartMonthJun;
      case 7:
        return l10n.chartMonthJul;
      case 8:
        return l10n.chartMonthAug;
      case 9:
        return l10n.chartMonthSep;
      case 10:
        return l10n.chartMonthOct;
      case 11:
        return l10n.chartMonthNov;
      default:
        return l10n.chartMonthDec;
    }
  }

  String textLabel(AppLocalizations l10n) {
    switch (this) {
      case PeriodView.quincena:
        return l10n.periodQuincena;
      case PeriodView.mes:
        return l10n.periodMonth;
      case PeriodView.anio:
        return l10n.periodYear;
    }
  }
}

/// Reusable period selector: SegmentedButton (Quincena/Mes/Año) + chevrons +
/// centered label. Anchors to a [DateTime] the caller advances/shrinks.
class PeriodSelector extends StatelessWidget {
  final PeriodView view;
  final DateTime anchor;
  final ValueChanged<PeriodView> onViewChanged;
  final ValueChanged<int> onShift;

  const PeriodSelector({
    super.key,
    required this.view,
    required this.anchor,
    required this.onViewChanged,
    required this.onShift,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          children: [
            SegmentedButton<PeriodView>(
              showSelectedIcon: false,
              // At large text scales (e.g. 200%) three equal segments are too
              // narrow for labels like "Biweek"/"Quincena", which would wrap
              // mid-word. Let the label shrink to fit instead.
              segments: [
                for (final v in PeriodView.values)
                  ButtonSegment(
                    value: v,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(v.textLabel(l10n), maxLines: 1),
                    ),
                  ),
              ],
              selected: {view},
              onSelectionChanged: (s) => onViewChanged(s.first),
            ),
            SizedBox(height: app.spacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => onShift(-1),
                  icon: const Icon(Icons.chevron_left),
                  tooltip: l10n.periodPrev,
                ),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      view.label(l10n, anchor),
                      textAlign: TextAlign.center,
                      style: theme(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => onShift(1),
                  icon: const Icon(Icons.chevron_right),
                  tooltip: l10n.periodNext,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  ThemeData theme(BuildContext context) => Theme.of(context);
}
