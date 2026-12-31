import 'package:flutter/material.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/i18n_lite.dart';
import '../../../core/utils/money_format.dart';
import '../providers/dashboard_provider.dart';

/// Card listing upcoming payments with a tappable 7-day heatmap that filters
/// the list by the selected day. Extracted from `dashboard_screen.dart`
/// (spec 059) to keep that file smaller.
class UpcomingPaymentsCard extends StatefulWidget {
  final List<UpcomingPayment> upcoming;
  const UpcomingPaymentsCard({super.key, required this.upcoming});

  @override
  State<UpcomingPaymentsCard> createState() => _UpcomingPaymentsCardState();
}

class _UpcomingPaymentsCardState extends State<UpcomingPaymentsCard> {
  DateTime? _selected;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final l10n = AppLocalizations.of(context);
    final upcoming = widget.upcoming;
    if (upcoming.isEmpty) return const SizedBox.shrink();
    final filtered = _selected == null
        ? upcoming
        : upcoming.where((p) => _sameDay(p.date, _selected!)).toList();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Padding(
        padding: EdgeInsets.all(app.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.dashSectionUpcoming,
                    style: TextStyle(
                      color: app.colors.textSecondary,
                      fontSize: 11,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                if (_selected != null)
                  TextButton(
                    key: const ValueKey('upcomingClearFilter'),
                    onPressed: () => setState(() => _selected = null),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      tr(context, 'Ver todo', 'Show all'),
                      style: TextStyle(fontSize: 11, color: app.colors.primary),
                    ),
                  ),
              ],
            ),
            SizedBox(height: app.spacing.xs),
            _UpcomingHeatmap(
              upcoming: upcoming,
              selected: _selected,
              onDayTap: (d) => setState(
                () => _selected = (_selected != null && _sameDay(_selected!, d))
                    ? null
                    : d,
              ),
            ),
            SizedBox(height: app.spacing.xs),
            if (filtered.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: app.spacing.xxs),
                child: Text(
                  tr(context, 'Sin pagos este día.', 'No payments this day.'),
                  style: TextStyle(
                    fontSize: 12,
                    color: app.colors.textSecondary,
                  ),
                ),
              )
            else
              for (final p in filtered)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: app.spacing.xxs),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 46,
                        child: Text(
                          '${p.date.day}/${p.date.month}',
                          style: TextStyle(
                            fontSize: 11,
                            color: app.colors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          p.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${p.isIncome ? '+' : '-'}${MoneyFormat.format(p.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: p.isIncome
                              ? app.colors.income
                              : app.colors.expense,
                        ),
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

class _UpcomingHeatmap extends StatelessWidget {
  final List<UpcomingPayment> upcoming;
  final DateTime? selected;
  final ValueChanged<DateTime> onDayTap;
  const _UpcomingHeatmap({
    required this.upcoming,
    required this.selected,
    required this.onDayTap,
  });

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';
  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final perDay = <String, double>{};
    for (final p in upcoming) {
      final d = DateTime(p.date.year, p.date.month, p.date.day);
      perDay[_key(d)] = (perDay[_key(d)] ?? 0) + p.amount.toDouble();
    }
    final maxV = perDay.values.fold<double>(0, (a, b) => a > b ? a : b);
    const wd = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final day = start.add(Duration(days: i));
                final has = perDay.containsKey(_key(day));
                final isSel = selected != null && _sameDay(selected!, day);
                return GestureDetector(
                  onTap: has ? () => onDayTap(day) : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: app.spacing.xxs),
                    child: Column(
                      children: [
                        Container(
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: app.radii.brXs,
                            border: isSel
                                ? Border.all(
                                    color: app.colors.primary,
                                    width: 2,
                                  )
                                : null,
                            color: has
                                ? app.colors.expense.withValues(
                                    alpha:
                                        0.25 +
                                        0.75 *
                                            ((perDay[_key(day)] ?? 0) /
                                                (maxV <= 0 ? 1 : maxV)),
                                  )
                                : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                          ),
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 9,
                              color: has
                                  ? Colors.white
                                  : app.colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          wd[day.weekday - 1],
                          style: TextStyle(
                            fontSize: 9,
                            color: app.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
