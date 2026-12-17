// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'retirement_holding.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetRetirementHoldingCollection on Isar {
  IsarCollection<RetirementHolding> get retirementHoldings => this.collection();
}

const RetirementHoldingSchema = CollectionSchema(
  name: r'RetirementHolding',
  id: 3551387087157947829,
  properties: {
    r'aporteRecurrenteBps': PropertySchema(
      id: 0,
      name: r'aporteRecurrenteBps',
      type: IsarType.long,
    ),
    r'fechaInicio': PropertySchema(
      id: 1,
      name: r'fechaInicio',
      type: IsarType.dateTime,
    ),
    r'investmentHoldingId': PropertySchema(
      id: 2,
      name: r'investmentHoldingId',
      type: IsarType.long,
    ),
    r'notas': PropertySchema(id: 3, name: r'notas', type: IsarType.string),
    r'productId': PropertySchema(
      id: 4,
      name: r'productId',
      type: IsarType.long,
    ),
    r'profileId': PropertySchema(
      id: 5,
      name: r'profileId',
      type: IsarType.long,
    ),
    r'saldoBps': PropertySchema(id: 6, name: r'saldoBps', type: IsarType.long),
  },

  estimateSize: _retirementHoldingEstimateSize,
  serialize: _retirementHoldingSerialize,
  deserialize: _retirementHoldingDeserialize,
  deserializeProp: _retirementHoldingDeserializeProp,
  idName: r'id',
  indexes: {
    r'profileId': IndexSchema(
      id: 6052971939042612300,
      name: r'profileId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'profileId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _retirementHoldingGetId,
  getLinks: _retirementHoldingGetLinks,
  attach: _retirementHoldingAttach,
  version: '3.4.1',
);

int _retirementHoldingEstimateSize(
  RetirementHolding object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.notas;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _retirementHoldingSerialize(
  RetirementHolding object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.aporteRecurrenteBps);
  writer.writeDateTime(offsets[1], object.fechaInicio);
  writer.writeLong(offsets[2], object.investmentHoldingId);
  writer.writeString(offsets[3], object.notas);
  writer.writeLong(offsets[4], object.productId);
  writer.writeLong(offsets[5], object.profileId);
  writer.writeLong(offsets[6], object.saldoBps);
}

RetirementHolding _retirementHoldingDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RetirementHolding(
    aporteRecurrenteBps: reader.readLongOrNull(offsets[0]),
    investmentHoldingId: reader.readLongOrNull(offsets[2]),
    notas: reader.readStringOrNull(offsets[3]),
    productId: reader.readLongOrNull(offsets[4]) ?? 0,
    profileId: reader.readLongOrNull(offsets[5]) ?? 0,
    saldoBps: reader.readLongOrNull(offsets[6]) ?? 0,
  );
  object.fechaInicio = reader.readDateTime(offsets[1]);
  object.id = id;
  return object;
}

P _retirementHoldingDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _retirementHoldingGetId(RetirementHolding object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _retirementHoldingGetLinks(
  RetirementHolding object,
) {
  return [];
}

void _retirementHoldingAttach(
  IsarCollection<dynamic> col,
  Id id,
  RetirementHolding object,
) {
  object.id = id;
}

extension RetirementHoldingQueryWhereSort
    on QueryBuilder<RetirementHolding, RetirementHolding, QWhere> {
  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhere>
  anyProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'profileId'),
      );
    });
  }
}

extension RetirementHoldingQueryWhere
    on QueryBuilder<RetirementHolding, RetirementHolding, QWhereClause> {
  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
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

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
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

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  profileIdEqualTo(int profileId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'profileId', value: [profileId]),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  profileIdNotEqualTo(int profileId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'profileId',
                lower: [],
                upper: [profileId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'profileId',
                lower: [profileId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'profileId',
                lower: [profileId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'profileId',
                lower: [],
                upper: [profileId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  profileIdGreaterThan(int profileId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'profileId',
          lower: [profileId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  profileIdLessThan(int profileId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'profileId',
          lower: [],
          upper: [profileId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterWhereClause>
  profileIdBetween(
    int lowerProfileId,
    int upperProfileId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'profileId',
          lower: [lowerProfileId],
          includeLower: includeLower,
          upper: [upperProfileId],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension RetirementHoldingQueryFilter
    on QueryBuilder<RetirementHolding, RetirementHolding, QFilterCondition> {
  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  aporteRecurrenteBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'aporteRecurrenteBps'),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  aporteRecurrenteBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'aporteRecurrenteBps'),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  aporteRecurrenteBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'aporteRecurrenteBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  aporteRecurrenteBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'aporteRecurrenteBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  aporteRecurrenteBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'aporteRecurrenteBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  aporteRecurrenteBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'aporteRecurrenteBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  fechaInicioEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaInicio', value: value),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  fechaInicioGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaInicio',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  fechaInicioLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaInicio',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  fechaInicioBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaInicio',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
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

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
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

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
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

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  investmentHoldingIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'investmentHoldingId'),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  investmentHoldingIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'investmentHoldingId'),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  investmentHoldingIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'investmentHoldingId', value: value),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  investmentHoldingIdGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'investmentHoldingId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  investmentHoldingIdLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'investmentHoldingId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  investmentHoldingIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'investmentHoldingId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'notas'),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'notas'),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'notas',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'notas',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'notas',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'notas',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'notas',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'notas',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'notas',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'notas',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'notas', value: ''),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  notasIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'notas', value: ''),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  productIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'productId', value: value),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  productIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'productId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  productIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'productId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  productIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'productId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  profileIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'profileId', value: value),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  profileIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'profileId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  profileIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'profileId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  profileIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'profileId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  saldoBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'saldoBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  saldoBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'saldoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  saldoBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'saldoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterFilterCondition>
  saldoBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'saldoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension RetirementHoldingQueryObject
    on QueryBuilder<RetirementHolding, RetirementHolding, QFilterCondition> {}

extension RetirementHoldingQueryLinks
    on QueryBuilder<RetirementHolding, RetirementHolding, QFilterCondition> {}

extension RetirementHoldingQuerySortBy
    on QueryBuilder<RetirementHolding, RetirementHolding, QSortBy> {
  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByAporteRecurrenteBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRecurrenteBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByAporteRecurrenteBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRecurrenteBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByFechaInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByInvestmentHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investmentHoldingId', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByInvestmentHoldingIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investmentHoldingId', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByNotas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByNotasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortByProfileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortBySaldoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  sortBySaldoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBps', Sort.desc);
    });
  }
}

extension RetirementHoldingQuerySortThenBy
    on QueryBuilder<RetirementHolding, RetirementHolding, QSortThenBy> {
  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByAporteRecurrenteBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRecurrenteBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByAporteRecurrenteBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRecurrenteBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByFechaInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByInvestmentHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investmentHoldingId', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByInvestmentHoldingIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'investmentHoldingId', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByNotas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByNotasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenByProfileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.desc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenBySaldoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QAfterSortBy>
  thenBySaldoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBps', Sort.desc);
    });
  }
}

extension RetirementHoldingQueryWhereDistinct
    on QueryBuilder<RetirementHolding, RetirementHolding, QDistinct> {
  QueryBuilder<RetirementHolding, RetirementHolding, QDistinct>
  distinctByAporteRecurrenteBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'aporteRecurrenteBps');
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QDistinct>
  distinctByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaInicio');
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QDistinct>
  distinctByInvestmentHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'investmentHoldingId');
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QDistinct>
  distinctByNotas({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notas', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QDistinct>
  distinctByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'productId');
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QDistinct>
  distinctByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'profileId');
    });
  }

  QueryBuilder<RetirementHolding, RetirementHolding, QDistinct>
  distinctBySaldoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoBps');
    });
  }
}

extension RetirementHoldingQueryProperty
    on QueryBuilder<RetirementHolding, RetirementHolding, QQueryProperty> {
  QueryBuilder<RetirementHolding, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<RetirementHolding, int?, QQueryOperations>
  aporteRecurrenteBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'aporteRecurrenteBps');
    });
  }

  QueryBuilder<RetirementHolding, DateTime, QQueryOperations>
  fechaInicioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaInicio');
    });
  }

  QueryBuilder<RetirementHolding, int?, QQueryOperations>
  investmentHoldingIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'investmentHoldingId');
    });
  }

  QueryBuilder<RetirementHolding, String?, QQueryOperations> notasProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notas');
    });
  }

  QueryBuilder<RetirementHolding, int, QQueryOperations> productIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productId');
    });
  }

  QueryBuilder<RetirementHolding, int, QQueryOperations> profileIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'profileId');
    });
  }

  QueryBuilder<RetirementHolding, int, QQueryOperations> saldoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoBps');
    });
  }
}
