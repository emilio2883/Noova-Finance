import '../models/retirement_product.dart';

enum RetirementHorizon { corto, mediano, largo }

enum RiskTolerance { baja, media, alta }

enum LiquidityNeed { baja, media, alta }

class ProductMatch {
  final RetirementProduct product;
  final int score;
  const ProductMatch(this.product, this.score);
}

/// Scores private-retirement products against a user's horizon, risk tolerance
/// and liquidity need. Oriented guidance only — never personalised advice.
class ProductMatcher {
  const ProductMatcher._();

  static int _riskTolerance(RiskTolerance t) => switch (t) {
        RiskTolerance.baja => 1,
        RiskTolerance.media => 3,
        RiskTolerance.alta => 4,
      };

  static int _liquidityNeed(LiquidityNeed n) => switch (n) {
        LiquidityNeed.baja => 1,
        LiquidityNeed.media => 2,
        LiquidityNeed.alta => 3,
      };

  static int _liquidityProduct(RetirementLiquidity l) => l.index + 1;

  static Set<RetirementHorizon> _horizonsFor(RetirementProductType t) {
    switch (t) {
      case RetirementProductType.cuentaAhorro:
      case RetirementProductType.depositoPlazo:
        return {RetirementHorizon.corto};
      case RetirementProductType.fondoConservador:
        return {RetirementHorizon.mediano};
      case RetirementProductType.fondoBalanceado:
        return {RetirementHorizon.mediano, RetirementHorizon.largo};
      case RetirementProductType.pjp:
      case RetirementProductType.rentaVitalicia:
      case RetirementProductType.etfInternacional:
        return {RetirementHorizon.largo};
    }
  }

  static int score(
    RetirementProduct p, {
    required RetirementHorizon horizonte,
    required RiskTolerance riesgo,
    required LiquidityNeed liquidez,
  }) {
    var s = 0;
    // Horizon fit.
    final fits = _horizonsFor(p.tipo).contains(horizonte);
    if (horizonte == RetirementHorizon.largo) {
      s += fits ? 35 : 12;
    } else if (horizonte == RetirementHorizon.mediano) {
      s += fits ? 35 : 12;
    } else {
      s += fits ? 35 : 12;
    }
    // Risk.
    final diff = (p.riesgo - _riskTolerance(riesgo)).abs();
    s += (30 - diff * 10).clamp(0, 30);
    // Liquidity.
    final need = _liquidityNeed(liquidez);
    final prod = _liquidityProduct(p.liquidez);
    if (prod >= need) {
      s += 25;
    } else {
      s += (25 - (need - prod) * 10).clamp(0, 25);
    }
    // Tax benefit only matters for long horizon.
    if (p.beneficioFiscal && horizonte == RetirementHorizon.largo) s += 10;
    return s.clamp(0, 100);
  }

  static List<ProductMatch> rank(
    List<RetirementProduct> products, {
    required RetirementHorizon horizonte,
    required RiskTolerance riesgo,
    required LiquidityNeed liquidez,
  }) {
    final matches = [
      for (final p in products)
        ProductMatch(
          p,
          score(p, horizonte: horizonte, riesgo: riesgo, liquidez: liquidez),
        ),
    ];
    matches.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.product.id.compareTo(b.product.id);
    });
    return matches;
  }
}
