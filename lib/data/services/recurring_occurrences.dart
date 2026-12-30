import '../models/recurring_rule.dart';

/// Occurrence dates of [r] within [from, to] at day granularity.
///
/// - **monthly**: one date per month on `activationDay` (clamped to the
///   month's last day).
/// - **quincenal**: **two** dates per month — day **1** and day **16** (the
///   standard "quincena" cadence). `activationDay` is ignored for quincenal.
List<DateTime> recurringOccurrences(
  RecurringRule r,
  DateTime from,
  DateTime to,
) {
  if (!r.isActive) return const [];
  final res = <DateTime>[];
  final fromDay = DateTime(from.year, from.month, from.day);
  var cursor = DateTime(from.year, from.month, 1);
  while (!cursor.isAfter(to)) {
    final lastDay = DateTime(cursor.year, cursor.month + 1, 0).day;
    final days = r.frequency == RecurringFrequency.quincenal
        ? const [1, 16]
        : <int>[r.activationDay > lastDay ? lastDay : r.activationDay];
    for (final dy in days) {
      final d = DateTime(cursor.year, cursor.month, dy);
      final okStart = !d.isBefore(r.startDate) && !d.isBefore(fromDay);
      final okEnd =
          !d.isAfter(to) && (r.endDate == null || !d.isAfter(r.endDate!));
      if (okStart && okEnd) res.add(d);
    }
    cursor = DateTime(cursor.year, cursor.month + 1, 1);
  }
  res.sort();
  return res;
}
