import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import 'package:noova_finance/theme/app_theme.dart';

import '../../../core/utils/money_format.dart';

/// Shared formatting + small building blocks for the Préstamos UI.
/// All user-visible labels are passed in already localized by the caller.

String loanMoney(Decimal value) => MoneyFormat.format(value);

String loanDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// A compact KPI card (label + value + optional accent color).
class LoanKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const LoanKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: c.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: color ?? c.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// A small pill badge used for the real/calc mode.
class LoanModeBadge extends StatelessWidget {
  final String label;
  final bool real;

  const LoanModeBadge({super.key, required this.label, required this.real});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final color = real ? c.success : c.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style:
            TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

/// A titled section card.
class LoanSectionCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const LoanSectionCard({super.key, this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}
