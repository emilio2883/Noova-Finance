import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/core/theme.dart';
import 'package:noova_finance/theme/app_colors.dart';

void main() {
  test('CardTheme keeps a visible border in both themes', () {
    for (final entry in {
      'dark': (NoovaTheme.darkTheme, AppColors.dark),
      'light': (NoovaTheme.lightTheme, AppColors.light),
    }.entries) {
      final shape = entry.value.$1.cardTheme.shape;
      expect(
        shape,
        isA<RoundedRectangleBorder>(),
        reason: '${entry.key} card shape',
      );
      final border = (shape as RoundedRectangleBorder).side;
      expect(
        border.color,
        entry.value.$2.border,
        reason: '${entry.key} card border color',
      );
      expect(border.width, 1, reason: '${entry.key} card border width');
    }
  });
}
