// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holding.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetHoldingCollection on Isar {
  IsarCollection<Holding> get holdings => this.collection();
}

const HoldingSchema = CollectionSchema(
  name: r'Holding',
  id: 5149792246537423500,
  properties: {
    r'assetClass': PropertySchema(
      id: 0,
      name: r'assetClass',
      type: IsarType.string,
    ),
    r'avgCostBps': PropertySchema(
      id: 1,
      name: r'avgCostBps',
      type: IsarType.long,
    ),
    r'broker': PropertySchema(id: 2, name: r'broker', type: IsarType.string),
    r'createdAt': PropertySchema(
      id: 3,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'currency': PropertySchema(
      id: 4,
      name: r'currency',
      type: IsarType.string,
    ),
    r'investedBps': PropertySchema(
      id: 5,
      name: r'investedBps',
      type: IsarType.long,
    ),
    r'manualUpdatedAt': PropertySchema(
      id: 6,
      name: r'manualUpdatedAt',
      type: IsarType.dateTime,
    ),
    r'manualValueBps': PropertySchema(
      id: 7,
      name: r'manualValueBps',
      type: IsarType.long,
    ),
    r'name': PropertySchema(id: 8, name: r'name', type: IsarType.string),
    r'navBps': PropertySchema(id: 9, name: r'navBps', type: IsarType.long),
    r'navUpdatedAt': PropertySchema(
      id: 10,
      name: r'navUpdatedAt',
      type: IsarType.dateTime,
    ),
    r'quantityBps': PropertySchema(
      id: 11,
      name: r'quantityBps',
      type: IsarType.long,
    ),
    r'ticker': PropertySchema(id: 12, name: r'ticker', type: IsarType.string),
    r'valuationMode': PropertySchema(
      id: 13,
      name: r'valuationMode',
      type: IsarType.string,
    ),
  },

  estimateSize: _holdingEstimateSize,
  serialize: _holdingSerialize,
  deserialize: _holdingDeserialize,
  deserializeProp: _holdingDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _holdingGetId,
  getLinks: _holdingGetLinks,
  attach: _holdingAttach,
  version: '3.4.1',
);

int _holdingEstimateSize(
  Holding object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.assetClass.length * 3;
  {
    final value = object.broker;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.currency.length * 3;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.ticker.length * 3;
  bytesCount += 3 + object.valuationMode.length * 3;
  return bytesCount;
}

void _holdingSerialize(
  Holding object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.assetClass);
  writer.writeLong(offsets[1], object.avgCostBps);
  writer.writeString(offsets[2], object.broker);
  writer.writeDateTime(offsets[3], object.createdAt);
  writer.writeString(offsets[4], object.currency);
  writer.writeLong(offsets[5], object.investedBps);
  writer.writeDateTime(offsets[6], object.manualUpdatedAt);
  writer.writeLong(offsets[7], object.manualValueBps);
  writer.writeString(offsets[8], object.name);
  writer.writeLong(offsets[9], object.navBps);
  writer.writeDateTime(offsets[10], object.navUpdatedAt);
  writer.writeLong(offsets[11], object.quantityBps);
  writer.writeString(offsets[12], object.ticker);
  writer.writeString(offsets[13], object.valuationMode);
}

Holding _holdingDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Holding(
    assetClass: reader.readStringOrNull(offsets[0]) ?? 'Acciones',
    avgCostBps: reader.readLongOrNull(offsets[1]) ?? 0,
    broker: reader.readStringOrNull(offsets[2]),
    currency: reader.readStringOrNull(offsets[4]) ?? 'USD',
    investedBps: reader.readLongOrNull(offsets[5]) ?? 0,
    manualUpdatedAt: reader.readDateTimeOrNull(offsets[6]),
    manualValueBps: reader.readLongOrNull(offsets[7]) ?? 0,
    name: reader.readStringOrNull(offsets[8]) ?? '',
    navBps: reader.readLongOrNull(offsets[9]) ?? 0,
    navUpdatedAt: reader.readDateTimeOrNull(offsets[10]),
    quantityBps: reader.readLongOrNull(offsets[11]) ?? 0,
    ticker: reader.readStringOrNull(offsets[12]) ?? '',
    valuationMode: reader.readStringOrNull(offsets[13]) ?? 'market',
  );
  object.createdAt = reader.readDateTime(offsets[3]);
  object.id = id;
  return object;
}

P _holdingDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset) ?? 'Acciones') as P;
    case 1:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset) ?? 'USD') as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 8:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 9:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 10:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 11:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 12:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 13:
      return (reader.readStringOrNull(offset) ?? 'market') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _holdingGetId(Holding object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _holdingGetLinks(Holding object) {
  return [];
}

void _holdingAttach(IsarCollection<dynamic> col, Id id, Holding object) {
  object.id = id;
}

extension HoldingQueryWhereSort on QueryBuilder<Holding, Holding, QWhere> {
  QueryBuilder<Holding, Holding, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension HoldingQueryWhere on QueryBuilder<Holding, Holding, QWhereClause> {
  QueryBuilder<Holding, Holding, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Holding, Holding, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Holding, Holding, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterWhereClause> idBetween(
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
}

extension HoldingQueryFilter
    on QueryBuilder<Holding, Holding, QFilterCondition> {
  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'assetClass',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'assetClass',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'assetClass',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'assetClass',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'assetClass',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'assetClass',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'assetClass',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'assetClass',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'assetClass', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> assetClassIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'assetClass', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> avgCostBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'avgCostBps', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> avgCostBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'avgCostBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> avgCostBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'avgCostBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> avgCostBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'avgCostBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'broker'),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'broker'),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'broker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'broker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'broker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'broker',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'broker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'broker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'broker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'broker',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'broker', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> brokerIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'broker', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> createdAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'currency',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'currency',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> currencyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<Holding, Holding, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<Holding, Holding, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Holding, Holding, QAfterFilterCondition> investedBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'investedBps', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> investedBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'investedBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> investedBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'investedBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> investedBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'investedBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition>
  manualUpdatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'manualUpdatedAt'),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition>
  manualUpdatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'manualUpdatedAt'),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> manualUpdatedAtEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'manualUpdatedAt', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition>
  manualUpdatedAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'manualUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> manualUpdatedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'manualUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> manualUpdatedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'manualUpdatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> manualValueBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'manualValueBps', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition>
  manualValueBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'manualValueBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> manualValueBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'manualValueBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> manualValueBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'manualValueBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'name',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'navBps', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'navBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'navBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'navBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navUpdatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'navUpdatedAt'),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition>
  navUpdatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'navUpdatedAt'),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navUpdatedAtEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'navUpdatedAt', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navUpdatedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'navUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navUpdatedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'navUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> navUpdatedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'navUpdatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> quantityBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'quantityBps', value: value),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> quantityBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'quantityBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> quantityBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'quantityBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> quantityBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'quantityBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ticker',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ticker',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ticker', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> tickerIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ticker', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'valuationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition>
  valuationModeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'valuationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'valuationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'valuationMode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'valuationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'valuationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'valuationMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'valuationMode',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition> valuationModeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'valuationMode', value: ''),
      );
    });
  }

  QueryBuilder<Holding, Holding, QAfterFilterCondition>
  valuationModeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'valuationMode', value: ''),
      );
    });
  }
}

extension HoldingQueryObject
    on QueryBuilder<Holding, Holding, QFilterCondition> {}

extension HoldingQueryLinks
    on QueryBuilder<Holding, Holding, QFilterCondition> {}

extension HoldingQuerySortBy on QueryBuilder<Holding, Holding, QSortBy> {
  QueryBuilder<Holding, Holding, QAfterSortBy> sortByAssetClass() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assetClass', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByAssetClassDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assetClass', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByAvgCostBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgCostBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByAvgCostBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgCostBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByBroker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broker', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByBrokerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broker', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByInvestedBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investedBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByInvestedBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investedBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByManualUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByManualUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByManualValueBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualValueBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByManualValueBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualValueBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByNavBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByNavBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByNavUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByNavUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByQuantityBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByQuantityBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByTicker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByTickerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByValuationMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valuationMode', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> sortByValuationModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valuationMode', Sort.desc);
    });
  }
}

extension HoldingQuerySortThenBy
    on QueryBuilder<Holding, Holding, QSortThenBy> {
  QueryBuilder<Holding, Holding, QAfterSortBy> thenByAssetClass() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assetClass', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByAssetClassDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assetClass', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByAvgCostBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgCostBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByAvgCostBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgCostBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByBroker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broker', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByBrokerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'broker', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByInvestedBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investedBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByInvestedBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investedBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByManualUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByManualUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByManualValueBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualValueBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByManualValueBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'manualValueBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByNavBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByNavBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByNavUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByNavUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByQuantityBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByQuantityBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByTicker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByTickerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.desc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByValuationMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valuationMode', Sort.asc);
    });
  }

  QueryBuilder<Holding, Holding, QAfterSortBy> thenByValuationModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valuationMode', Sort.desc);
    });
  }
}

extension HoldingQueryWhereDistinct
    on QueryBuilder<Holding, Holding, QDistinct> {
  QueryBuilder<Holding, Holding, QDistinct> distinctByAssetClass({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'assetClass', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByAvgCostBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avgCostBps');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByBroker({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'broker', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByCurrency({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currency', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByInvestedBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'investedBps');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByManualUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'manualUpdatedAt');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByManualValueBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'manualValueBps');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByNavBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'navBps');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByNavUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'navUpdatedAt');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByQuantityBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantityBps');
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByTicker({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ticker', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Holding, Holding, QDistinct> distinctByValuationMode({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'valuationMode',
        caseSensitive: caseSensitive,
      );
    });
  }
}

extension HoldingQueryProperty
    on QueryBuilder<Holding, Holding, QQueryProperty> {
  QueryBuilder<Holding, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Holding, String, QQueryOperations> assetClassProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'assetClass');
    });
  }

  QueryBuilder<Holding, int, QQueryOperations> avgCostBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avgCostBps');
    });
  }

  QueryBuilder<Holding, String?, QQueryOperations> brokerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'broker');
    });
  }

  QueryBuilder<Holding, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<Holding, String, QQueryOperations> currencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currency');
    });
  }

  QueryBuilder<Holding, int, QQueryOperations> investedBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'investedBps');
    });
  }

  QueryBuilder<Holding, DateTime?, QQueryOperations> manualUpdatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'manualUpdatedAt');
    });
  }

  QueryBuilder<Holding, int, QQueryOperations> manualValueBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'manualValueBps');
    });
  }

  QueryBuilder<Holding, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<Holding, int, QQueryOperations> navBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'navBps');
    });
  }

  QueryBuilder<Holding, DateTime?, QQueryOperations> navUpdatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'navUpdatedAt');
    });
  }

  QueryBuilder<Holding, int, QQueryOperations> quantityBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantityBps');
    });
  }

  QueryBuilder<Holding, String, QQueryOperations> tickerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ticker');
    });
  }

  QueryBuilder<Holding, String, QQueryOperations> valuationModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valuationMode');
    });
  }
}
