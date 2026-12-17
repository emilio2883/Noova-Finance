import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/theme/app_colors.dart';

double _contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final hi = a > b ? a : b;
  final lo = a > b ? b : a;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('AppColors — WCAG AA contrast', () {
    for (final entry in {
      'dark': AppColors.dark,
      'light': AppColors.light,
    }.entries) {
      test('${entry.key}: text and semantic colors >= 4.5:1', () {
        final c = entry.value;
        final pairs = <String, double>{
          'textPrimary/background': _contrast(c.textPrimary, c.background),
          'textSecondary/background': _contrast(c.textSecondary, c.background),
          'textOnPrimary/primary': _contrast(c.textOnPrimary, c.primary),
          'income/background': _contrast(c.income, c.background),
          'expense/background': _contrast(c.expense, c.background),
          'warning/background': _contrast(c.warning, c.background),
        };
        for (final p in pairs.entries) {
          expect(
            p.value,
            greaterThanOrEqualTo(4.5),
            reason: '${entry.key} ${p.key} = ${p.value.toStringAsFixed(2)}:1',
          );
        }
      });
    }
  });
}
