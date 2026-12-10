import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/retirement_product.dart';
import 'package:noova_finance/data/seed/retirement_products_seed.dart';
import 'package:noova_finance/data/services/product_matcher.dart';

List<RetirementProduct> products() {
  final list = buildRetirementSeed();
  for (var i = 0; i < list.length; i++) {
    list[i].id = i + 1;
  }
  return list;
}

void main() {
  test('default profile (largo/media/media) ranks PJP first', () {
    final ranked = ProductMatcher.rank(
      products(),
      horizonte: RetirementHorizon.largo,
      riesgo: RiskTolerance.media,
      liquidez: LiquidityNeed.media,
    );
    expect(ranked.first.product.tipo, RetirementProductType.pjp);
    expect(ranked.every((m) => m.score >= 0 && m.score <= 100), true);
  });

  test('short horizon ranks Depósito a Plazo first', () {
    final ranked = ProductMatcher.rank(
      products(),
      horizonte: RetirementHorizon.corto,
      riesgo: RiskTolerance.media,
      liquidez: LiquidityNeed.media,
    );
    expect(ranked.first.product.tipo, RetirementProductType.depositoPlazo);
  });

  test('all scores stay within 0..100', () {
    for (final h in RetirementHorizon.values) {
      for (final r in RiskTolerance.values) {
        for (final l in LiquidityNeed.values) {
          final ranked = ProductMatcher.rank(products(),
              horizonte: h, riesgo: r, liquidez: l);
          expect(ranked.length, 7);
          expect(ranked.every((m) => m.score >= 0 && m.score <= 100), true);
        }
      }
    }
  });

  test('no CSS/public-pension content in retirement feature', () {
    final dirs = [Directory('lib/features/retirement')];
    final matches = <String>[];
    for (final dir in dirs) {
      if (!dir.existsSync()) continue;
      for (final f in dir.listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        final text = f.readAsStringSync().toLowerCase();
        if (text.contains('css')) matches.add(f.path);
      }
    }
    expect(matches, isEmpty, reason: 'CSS content found: $matches');
  });
}
