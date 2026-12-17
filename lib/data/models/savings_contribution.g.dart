// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_contribution.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetSavingsContributionCollection on Isar {
  IsarCollection<SavingsContribution> get savingsContributions =>
      this.collection();
}

const SavingsContributionSchema = CollectionSchema(
  name: r'SavingsContribution',
  id: -7365987507444962158,
  properties: {
    r'amountBps': PropertySchema(
      id: 0,
      name: r'amountBps',
      type: IsarType.long,
    ),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'date': PropertySchema(id: 2, name: r'date', type: IsarType.dateTime),
    r'goalId': PropertySchema(id: 3, name: r'goalId', type: IsarType.long),
  },

  estimateSize: _savingsContributionEstimateSize,
  serialize: _savingsContributionSerialize,
  deserialize: _savingsContributionDeserialize,
  deserializeProp: _savingsContributionDeserializeProp,
  idName: r'id',
  indexes: {
    r'goalId': IndexSchema(
      id: 2738626632585230611,
      name: r'goalId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'goalId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _savingsContributionGetId,
  getLinks: _savingsContributionGetLinks,
  attach: _savingsContributionAttach,
  version: '3.4.1',
);

int _savingsContributionEstimateSize(
  SavingsContribution object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _savingsContributionSerialize(
  SavingsContribution object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.amountBps);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeDateTime(offsets[2], object.date);
  writer.writeLong(offsets[3], object.goalId);
}

SavingsContribution _savingsContributionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SavingsContribution(
    amountBps: reader.readLong(offsets[0]),
    createdAt: reader.readDateTimeOrNull(offsets[1]),
    date: reader.readDateTime(offsets[2]),
    goalId: reader.readLong(offsets[3]),
  );
  object.id = id;
  return object;
}

P _savingsContributionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _savingsContributionGetId(SavingsContribution object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _savingsContributionGetLinks(
  SavingsContribution object,
) {
  return [];
}

void _savingsContributionAttach(
  IsarCollection<dynamic> col,
  Id id,
  SavingsContribution object,
) {
  object.id = id;
}

extension SavingsContributionQueryWhereSort
    on QueryBuilder<SavingsContribution, SavingsContribution, QWhere> {
  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhere>
  anyGoalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'goalId'),
      );
    });
  }
}

extension SavingsContributionQueryWhere
    on QueryBuilder<SavingsContribution, SavingsContribution, QWhereClause> {
  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  goalIdEqualTo(int goalId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'goalId', value: [goalId]),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  goalIdNotEqualTo(int goalId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'goalId',
                lower: [],
                upper: [goalId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'goalId',
                lower: [goalId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'goalId',
                lower: [goalId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'goalId',
                lower: [],
                upper: [goalId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  goalIdGreaterThan(int goalId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'goalId',
          lower: [goalId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  goalIdLessThan(int goalId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'goalId',
          lower: [],
          upper: [goalId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterWhereClause>
  goalIdBetween(
    int lowerGoalId,
    int upperGoalId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'goalId',
          lower: [lowerGoalId],
          includeLower: includeLower,
          upper: [upperGoalId],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SavingsContributionQueryFilter
    on
        QueryBuilder<
          SavingsContribution,
          SavingsContribution,
          QFilterCondition
        > {
  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  amountBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'amountBps', value: value),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  createdAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'createdAt'),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  createdAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'createdAt'),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  createdAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  createdAtGreaterThan(DateTime? value, {bool include = false}) {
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  createdAtLessThan(DateTime? value, {bool include = false}) {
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  createdAtBetween(
    DateTime? lower,
    DateTime? upper, {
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'date', value: value),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  goalIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'goalId', value: value),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  goalIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'goalId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  goalIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'goalId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  goalIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'goalId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterFilterCondition>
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
}

extension SavingsContributionQueryObject
    on
        QueryBuilder<
          SavingsContribution,
          SavingsContribution,
          QFilterCondition
        > {}

extension SavingsContributionQueryLinks
    on
        QueryBuilder<
          SavingsContribution,
          SavingsContribution,
          QFilterCondition
        > {}

extension SavingsContributionQuerySortBy
    on QueryBuilder<SavingsContribution, SavingsContribution, QSortBy> {
  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByAmountBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.desc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByGoalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'goalId', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  sortByGoalIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'goalId', Sort.desc);
    });
  }
}

extension SavingsContributionQuerySortThenBy
    on QueryBuilder<SavingsContribution, SavingsContribution, QSortThenBy> {
  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByAmountBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.desc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByGoalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'goalId', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByGoalIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'goalId', Sort.desc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }
}

extension SavingsContributionQueryWhereDistinct
    on QueryBuilder<SavingsContribution, SavingsContribution, QDistinct> {
  QueryBuilder<SavingsContribution, SavingsContribution, QDistinct>
  distinctByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'amountBps');
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QDistinct>
  distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<SavingsContribution, SavingsContribution, QDistinct>
  distinctByGoalId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'goalId');
    });
  }
}

extension SavingsContributionQueryProperty
    on QueryBuilder<SavingsContribution, SavingsContribution, QQueryProperty> {
  QueryBuilder<SavingsContribution, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SavingsContribution, int, QQueryOperations> amountBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'amountBps');
    });
  }

  QueryBuilder<SavingsContribution, DateTime?, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<SavingsContribution, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<SavingsContribution, int, QQueryOperations> goalIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'goalId');
    });
  }
}
