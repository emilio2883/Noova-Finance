// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holding_contribution.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetHoldingContributionCollection on Isar {
  IsarCollection<HoldingContribution> get holdingContributions =>
      this.collection();
}

const HoldingContributionSchema = CollectionSchema(
  name: r'HoldingContribution',
  id: 5654087747279513922,
  properties: {
    r'amountBps': PropertySchema(
      id: 0,
      name: r'amountBps',
      type: IsarType.long,
    ),
    r'date': PropertySchema(id: 1, name: r'date', type: IsarType.dateTime),
    r'holdingId': PropertySchema(
      id: 2,
      name: r'holdingId',
      type: IsarType.long,
    ),
    r'navBps': PropertySchema(id: 3, name: r'navBps', type: IsarType.long),
    r'unitsBps': PropertySchema(id: 4, name: r'unitsBps', type: IsarType.long),
  },

  estimateSize: _holdingContributionEstimateSize,
  serialize: _holdingContributionSerialize,
  deserialize: _holdingContributionDeserialize,
  deserializeProp: _holdingContributionDeserializeProp,
  idName: r'id',
  indexes: {
    r'holdingId': IndexSchema(
      id: -2350163493229337814,
      name: r'holdingId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'holdingId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _holdingContributionGetId,
  getLinks: _holdingContributionGetLinks,
  attach: _holdingContributionAttach,
  version: '3.4.1',
);

int _holdingContributionEstimateSize(
  HoldingContribution object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _holdingContributionSerialize(
  HoldingContribution object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.amountBps);
  writer.writeDateTime(offsets[1], object.date);
  writer.writeLong(offsets[2], object.holdingId);
  writer.writeLong(offsets[3], object.navBps);
  writer.writeLong(offsets[4], object.unitsBps);
}

HoldingContribution _holdingContributionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = HoldingContribution(
    amountBps: reader.readLongOrNull(offsets[0]) ?? 0,
    holdingId: reader.readLongOrNull(offsets[2]) ?? 0,
    navBps: reader.readLongOrNull(offsets[3]) ?? 0,
    unitsBps: reader.readLongOrNull(offsets[4]) ?? 0,
  );
  object.date = reader.readDateTime(offsets[1]);
  object.id = id;
  return object;
}

P _holdingContributionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _holdingContributionGetId(HoldingContribution object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _holdingContributionGetLinks(
  HoldingContribution object,
) {
  return [];
}

void _holdingContributionAttach(
  IsarCollection<dynamic> col,
  Id id,
  HoldingContribution object,
) {
  object.id = id;
}

extension HoldingContributionQueryWhereSort
    on QueryBuilder<HoldingContribution, HoldingContribution, QWhere> {
  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhere>
  anyHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'holdingId'),
      );
    });
  }
}

extension HoldingContributionQueryWhere
    on QueryBuilder<HoldingContribution, HoldingContribution, QWhereClause> {
  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  idNotEqualTo(Id id) {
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  idBetween(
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  holdingIdEqualTo(int holdingId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'holdingId', value: [holdingId]),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  holdingIdNotEqualTo(int holdingId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId',
                lower: [],
                upper: [holdingId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId',
                lower: [holdingId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId',
                lower: [holdingId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId',
                lower: [],
                upper: [holdingId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  holdingIdGreaterThan(int holdingId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId',
          lower: [holdingId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  holdingIdLessThan(int holdingId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId',
          lower: [],
          upper: [holdingId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterWhereClause>
  holdingIdBetween(
    int lowerHoldingId,
    int upperHoldingId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId',
          lower: [lowerHoldingId],
          includeLower: includeLower,
          upper: [upperHoldingId],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension HoldingContributionQueryFilter
    on
        QueryBuilder<
          HoldingContribution,
          HoldingContribution,
          QFilterCondition
        > {
  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  amountBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'amountBps', value: value),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  amountBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'amountBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  amountBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'amountBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  amountBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'amountBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'date', value: value),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  dateGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  dateLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'date',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  holdingIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'holdingId', value: value),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  holdingIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'holdingId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  holdingIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'holdingId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  holdingIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'holdingId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  idBetween(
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  navBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'navBps', value: value),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  navBpsGreaterThan(int value, {bool include = false}) {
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  navBpsLessThan(int value, {bool include = false}) {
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  navBpsBetween(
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

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  unitsBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'unitsBps', value: value),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  unitsBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'unitsBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  unitsBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'unitsBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterFilterCondition>
  unitsBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'unitsBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension HoldingContributionQueryObject
    on
        QueryBuilder<
          HoldingContribution,
          HoldingContribution,
          QFilterCondition
        > {}

extension HoldingContributionQueryLinks
    on
        QueryBuilder<
          HoldingContribution,
          HoldingContribution,
          QFilterCondition
        > {}

extension HoldingContributionQuerySortBy
    on QueryBuilder<HoldingContribution, HoldingContribution, QSortBy> {
  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByAmountBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByHoldingIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByNavBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByNavBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByUnitsBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitsBps', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  sortByUnitsBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitsBps', Sort.desc);
    });
  }
}

extension HoldingContributionQuerySortThenBy
    on QueryBuilder<HoldingContribution, HoldingContribution, QSortThenBy> {
  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByAmountBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByHoldingIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByNavBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByNavBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'navBps', Sort.desc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByUnitsBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitsBps', Sort.asc);
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QAfterSortBy>
  thenByUnitsBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unitsBps', Sort.desc);
    });
  }
}

extension HoldingContributionQueryWhereDistinct
    on QueryBuilder<HoldingContribution, HoldingContribution, QDistinct> {
  QueryBuilder<HoldingContribution, HoldingContribution, QDistinct>
  distinctByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'amountBps');
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QDistinct>
  distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QDistinct>
  distinctByHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'holdingId');
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QDistinct>
  distinctByNavBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'navBps');
    });
  }

  QueryBuilder<HoldingContribution, HoldingContribution, QDistinct>
  distinctByUnitsBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'unitsBps');
    });
  }
}

extension HoldingContributionQueryProperty
    on QueryBuilder<HoldingContribution, HoldingContribution, QQueryProperty> {
  QueryBuilder<HoldingContribution, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<HoldingContribution, int, QQueryOperations> amountBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'amountBps');
    });
  }

  QueryBuilder<HoldingContribution, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<HoldingContribution, int, QQueryOperations> holdingIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'holdingId');
    });
  }

  QueryBuilder<HoldingContribution, int, QQueryOperations> navBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'navBps');
    });
  }

  QueryBuilder<HoldingContribution, int, QQueryOperations> unitsBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'unitsBps');
    });
  }
}
