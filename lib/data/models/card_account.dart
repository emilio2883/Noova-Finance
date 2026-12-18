import 'package:isar_community/isar.dart';

part 'card_account.g.dart';

/// Minimal card mapping: last4 -> display name / default category.
@collection
class CardAccount {
  Id id = Isar.autoIncrement;
  @Index()
  String last4 = '';
  String nombre = '';
  int? defaultCategoryId;

  CardAccount({this.last4 = '', this.nombre = '', this.defaultCategoryId});
}
