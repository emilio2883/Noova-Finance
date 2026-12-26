import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../core/utils/money_format.dart';

/// Money with the cents rendered smaller/muted (spec 040, "format your
/// numbers"). The integer part keeps the full size; the `.<cents>` sit at ~60%
/// size. Double-free — it reads exact parts via [MoneyFormat.richParts].
class MoneyText extends StatelessWidget {
  final Decimal value;
  final double size;
  final Color? color;
  final Color? centsColor;
  final FontWeight weight;
  final String? symbol;

  const MoneyText({
    super.key,
    required this.value,
    this.size = 16,
    this.color,
    this.centsColor,
    this.weight = FontWeight.w700,
    this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final p = MoneyFormat.richParts(value);
    final sym = symbol ?? MoneyFormat.symbol;
    final showCents = MoneyFormat.decimals > 0 && p.cents.isNotEmpty;
    final centsSize = size * 0.6;
    final centsCol = (centsColor ?? color)?.withValues(alpha: 0.72);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${p.negative ? '-' : ''}$sym${p.whole}',
            style: TextStyle(fontSize: size, fontWeight: weight, color: color),
          ),
          if (showCents)
            TextSpan(
              text: '.${p.cents}',
              style: TextStyle(
                fontSize: centsSize,
                fontWeight: weight,
                color: centsCol,
              ),
            ),
        ],
      ),
      maxLines: 1,
    );
  }
}
