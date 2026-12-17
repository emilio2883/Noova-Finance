import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/theme/app_typography.dart';

void main() {
  test('AppTypography uses the bundled Lexend and Source Sans 3 families', () {
    expect(AppTypography.base.display.fontFamily, 'Lexend');
    expect(AppTypography.base.headline.fontFamily, 'Lexend');
    expect(AppTypography.base.title.fontFamily, 'Lexend');
    expect(AppTypography.base.moneyHero.fontFamily, 'Lexend');
    expect(AppTypography.base.body.fontFamily, 'SourceSans3');
    expect(AppTypography.base.bodySmall.fontFamily, 'SourceSans3');
    expect(AppTypography.base.label.fontFamily, 'SourceSans3');
  });
}
