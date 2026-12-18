import 'package:isar_community/isar.dart';

part 'merchant_rule.g.dart';

/// Merchant -> category rule for auto-categorizing captured payments.
@collection
class MerchantRule {
  Id id = Isar.autoIncrement;
  @Index()
  String pattern = ''; // normalized merchant or keyword
  int categoryId = 0;
  int priority = 0; // higher first

  MerchantRule({this.pattern = '', this.categoryId = 0, this.priority = 0});
}
