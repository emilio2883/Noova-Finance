import 'package:isar_community/isar.dart';

part 'retirement_holding.g.dart';

/// Optional "I already contracted this product" tracker. Does NOT execute a
/// purchase or move money.
@collection
class RetirementHolding {
  Id id = Isar.autoIncrement;

  @Index()
  int profileId = 0;

  int productId = 0;

  /// Optional FK -> Holding.id in the Inversiones module. When set, the
  /// investment position is the source of truth for the balance.
  int? investmentHoldingId;

  int saldoBps = 0;
  DateTime fechaInicio = DateTime.now();
  int? aporteRecurrenteBps;
  String? notas;

  RetirementHolding({
    this.profileId = 0,
    this.productId = 0,
    this.investmentHoldingId,
    this.saldoBps = 0,
    this.aporteRecurrenteBps,
    this.notas,
  });
}
