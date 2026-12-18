// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_account.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetCardAccountCollection on Isar {
  IsarCollection<CardAccount> get cardAccounts => this.collection();
}

const CardAccountSchema = CollectionSchema(
  name: r'CardAccount',
  id: 8831707859195352096,
  properties: {
    r'defaultCategoryId': PropertySchema(
      id: 0,
      name: r'defaultCategoryId',
      type: IsarType.long,
    ),
    r'last4': PropertySchema(id: 1, name: r'last4', type: IsarType.string),
    r'nombre': PropertySchema(id: 2, name: r'nombre', type: IsarType.string),
  },

  estimateSize: _cardAccountEstimateSize,
  serialize: _cardAccountSerialize,
  deserialize: _cardAccountDeserialize,
  deserializeProp: _cardAccountDeserializeProp,
  idName: r'id',
  indexes: {
    r'last4': IndexSchema(
      id: 1640251994861247042,
      name: r'last4',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'last4',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cardAccountGetId,
  getLinks: _cardAccountGetLinks,
  attach: _cardAccountAttach,
  version: '3.4.1',
);

int _cardAccountEstimateSize(
  CardAccount object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.last4.length * 3;
  bytesCount += 3 + object.nombre.length * 3;
  return bytesCount;
}

void _cardAccountSerialize(
  CardAccount object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.defaultCategoryId);
  writer.writeString(offsets[1], object.last4);
  writer.writeString(offsets[2], object.nombre);
}

CardAccount _cardAccountDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CardAccount(
    defaultCategoryId: reader.readLongOrNull(offsets[0]),
    last4: reader.readStringOrNull(offsets[1]) ?? '',
    nombre: reader.readStringOrNull(offsets[2]) ?? '',
  );
  object.id = id;
  return object;
}

P _cardAccountDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cardAccountGetId(CardAccount object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cardAccountGetLinks(CardAccount object) {
  return [];
}

void _cardAccountAttach(
  IsarCollection<dynamic> col,
  Id id,
  CardAccount object,
) {
  object.id = id;
}

extension CardAccountQueryWhereSort
    on QueryBuilder<CardAccount, CardAccount, QWhere> {
  QueryBuilder<CardAccount, CardAccount, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CardAccountQueryWhere
    on QueryBuilder<CardAccount, CardAccount, QWhereClause> {
  QueryBuilder<CardAccount, CardAccount, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterWhereClause> last4EqualTo(
    String last4,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'last4', value: [last4]),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterWhereClause> last4NotEqualTo(
    String last4,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'last4',
                lower: [],
                upper: [last4],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'last4',
                lower: [last4],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'last4',
                lower: [last4],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'last4',
                lower: [],
                upper: [last4],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CardAccountQueryFilter
    on QueryBuilder<CardAccount, CardAccount, QFilterCondition> {
  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  defaultCategoryIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'defaultCategoryId'),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  defaultCategoryIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'defaultCategoryId'),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  defaultCategoryIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'defaultCategoryId', value: value),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  defaultCategoryIdGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'defaultCategoryId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  defaultCategoryIdLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'defaultCategoryId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  defaultCategoryIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'defaultCategoryId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4EqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'last4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  last4GreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'last4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4LessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'last4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4Between(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'last4',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4StartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'last4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4EndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'last4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4Contains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'last4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4Matches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'last4',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> last4IsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'last4', value: ''),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  last4IsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'last4', value: ''),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> nombreEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  nombreGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> nombreLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> nombreBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nombre',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  nombreStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> nombreEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> nombreContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition> nombreMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'nombre',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  nombreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterFilterCondition>
  nombreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nombre', value: ''),
      );
    });
  }
}

extension CardAccountQueryObject
    on QueryBuilder<CardAccount, CardAccount, QFilterCondition> {}

extension CardAccountQueryLinks
    on QueryBuilder<CardAccount, CardAccount, QFilterCondition> {}

extension CardAccountQuerySortBy
    on QueryBuilder<CardAccount, CardAccount, QSortBy> {
  QueryBuilder<CardAccount, CardAccount, QAfterSortBy>
  sortByDefaultCategoryId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultCategoryId', Sort.asc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy>
  sortByDefaultCategoryIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultCategoryId', Sort.desc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> sortByLast4() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'last4', Sort.asc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> sortByLast4Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'last4', Sort.desc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> sortByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> sortByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }
}

extension CardAccountQuerySortThenBy
    on QueryBuilder<CardAccount, CardAccount, QSortThenBy> {
  QueryBuilder<CardAccount, CardAccount, QAfterSortBy>
  thenByDefaultCategoryId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultCategoryId', Sort.asc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy>
  thenByDefaultCategoryIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultCategoryId', Sort.desc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> thenByLast4() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'last4', Sort.asc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> thenByLast4Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'last4', Sort.desc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> thenByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QAfterSortBy> thenByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }
}

extension CardAccountQueryWhereDistinct
    on QueryBuilder<CardAccount, CardAccount, QDistinct> {
  QueryBuilder<CardAccount, CardAccount, QDistinct>
  distinctByDefaultCategoryId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'defaultCategoryId');
    });
  }

  QueryBuilder<CardAccount, CardAccount, QDistinct> distinctByLast4({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'last4', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CardAccount, CardAccount, QDistinct> distinctByNombre({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nombre', caseSensitive: caseSensitive);
    });
  }
}

extension CardAccountQueryProperty
    on QueryBuilder<CardAccount, CardAccount, QQueryProperty> {
  QueryBuilder<CardAccount, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CardAccount, int?, QQueryOperations>
  defaultCategoryIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'defaultCategoryId');
    });
  }

  QueryBuilder<CardAccount, String, QQueryOperations> last4Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'last4');
    });
  }

  QueryBuilder<CardAccount, String, QQueryOperations> nombreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nombre');
    });
  }
}
