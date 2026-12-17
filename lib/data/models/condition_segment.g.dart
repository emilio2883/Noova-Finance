// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'condition_segment.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetConditionSegmentCollection on Isar {
  IsarCollection<ConditionSegment> get conditionSegments => this.collection();
}

const ConditionSegmentSchema = CollectionSchema(
  name: r'ConditionSegment',
  id: 20320018873311120,
  properties: {
    r'comisionBps': PropertySchema(
      id: 0,
      name: r'comisionBps',
      type: IsarType.long,
    ),
    r'cuotaBps': PropertySchema(id: 1, name: r'cuotaBps', type: IsarType.long),
    r'fechaFin': PropertySchema(
      id: 2,
      name: r'fechaFin',
      type: IsarType.dateTime,
    ),
    r'fechaInicio': PropertySchema(
      id: 3,
      name: r'fechaInicio',
      type: IsarType.dateTime,
    ),
    r'feciBps': PropertySchema(id: 4, name: r'feciBps', type: IsarType.long),
    r'loanId': PropertySchema(id: 5, name: r'loanId', type: IsarType.long),
    r'seguroBps': PropertySchema(
      id: 6,
      name: r'seguroBps',
      type: IsarType.long,
    ),
    r'tasaBps': PropertySchema(id: 7, name: r'tasaBps', type: IsarType.long),
  },

  estimateSize: _conditionSegmentEstimateSize,
  serialize: _conditionSegmentSerialize,
  deserialize: _conditionSegmentDeserialize,
  deserializeProp: _conditionSegmentDeserializeProp,
  idName: r'id',
  indexes: {
    r'loanId': IndexSchema(
      id: -2433238998242736672,
      name: r'loanId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'loanId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _conditionSegmentGetId,
  getLinks: _conditionSegmentGetLinks,
  attach: _conditionSegmentAttach,
  version: '3.4.1',
);

int _conditionSegmentEstimateSize(
  ConditionSegment object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _conditionSegmentSerialize(
  ConditionSegment object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.comisionBps);
  writer.writeLong(offsets[1], object.cuotaBps);
  writer.writeDateTime(offsets[2], object.fechaFin);
  writer.writeDateTime(offsets[3], object.fechaInicio);
  writer.writeLong(offsets[4], object.feciBps);
  writer.writeLong(offsets[5], object.loanId);
  writer.writeLong(offsets[6], object.seguroBps);
  writer.writeLong(offsets[7], object.tasaBps);
}

ConditionSegment _conditionSegmentDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ConditionSegment(
    comisionBps: reader.readLongOrNull(offsets[0]) ?? 0,
    cuotaBps: reader.readLongOrNull(offsets[1]) ?? 0,
    fechaFin: reader.readDateTimeOrNull(offsets[2]),
    fechaInicio: reader.readDateTime(offsets[3]),
    feciBps: reader.readLongOrNull(offsets[4]) ?? 0,
    loanId: reader.readLongOrNull(offsets[5]) ?? 0,
    seguroBps: reader.readLongOrNull(offsets[6]) ?? 0,
    tasaBps: reader.readLongOrNull(offsets[7]) ?? 0,
  );
  object.id = id;
  return object;
}

P _conditionSegmentDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 2:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 7:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _conditionSegmentGetId(ConditionSegment object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _conditionSegmentGetLinks(ConditionSegment object) {
  return [];
}

void _conditionSegmentAttach(
  IsarCollection<dynamic> col,
  Id id,
  ConditionSegment object,
) {
  object.id = id;
}

extension ConditionSegmentQueryWhereSort
    on QueryBuilder<ConditionSegment, ConditionSegment, QWhere> {
  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhere> anyLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'loanId'),
      );
    });
  }
}

extension ConditionSegmentQueryWhere
    on QueryBuilder<ConditionSegment, ConditionSegment, QWhereClause> {
  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause> idBetween(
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
  loanIdEqualTo(int loanId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'loanId', value: [loanId]),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
  loanIdNotEqualTo(int loanId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'loanId',
                lower: [],
                upper: [loanId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'loanId',
                lower: [loanId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'loanId',
                lower: [loanId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'loanId',
                lower: [],
                upper: [loanId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
  loanIdGreaterThan(int loanId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'loanId',
          lower: [loanId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
  loanIdLessThan(int loanId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'loanId',
          lower: [],
          upper: [loanId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterWhereClause>
  loanIdBetween(
    int lowerLoanId,
    int upperLoanId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'loanId',
          lower: [lowerLoanId],
          includeLower: includeLower,
          upper: [upperLoanId],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ConditionSegmentQueryFilter
    on QueryBuilder<ConditionSegment, ConditionSegment, QFilterCondition> {
  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  comisionBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'comisionBps', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  comisionBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'comisionBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  comisionBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'comisionBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  comisionBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'comisionBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  cuotaBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cuotaBps', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  cuotaBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cuotaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  cuotaBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cuotaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  cuotaBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cuotaBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  fechaFinIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fechaFin'),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  fechaFinIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fechaFin'),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  fechaFinEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaFin', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  fechaFinGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaFin',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  fechaFinLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaFin',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  fechaFinBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaFin',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  fechaInicioEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaInicio', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  feciBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'feciBps', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  feciBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'feciBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  feciBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'feciBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  feciBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'feciBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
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

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  loanIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'loanId', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  loanIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'loanId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  loanIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'loanId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  loanIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'loanId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  seguroBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'seguroBps', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  seguroBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'seguroBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  seguroBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'seguroBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  seguroBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'seguroBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  tasaBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tasaBps', value: value),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  tasaBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'tasaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  tasaBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'tasaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterFilterCondition>
  tasaBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tasaBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ConditionSegmentQueryObject
    on QueryBuilder<ConditionSegment, ConditionSegment, QFilterCondition> {}

extension ConditionSegmentQueryLinks
    on QueryBuilder<ConditionSegment, ConditionSegment, QFilterCondition> {}

extension ConditionSegmentQuerySortBy
    on QueryBuilder<ConditionSegment, ConditionSegment, QSortBy> {
  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByCuotaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByCuotaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByFechaFin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaFin', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByFechaFinDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaFin', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByFechaInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByFeciBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortBySeguroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortBySeguroBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByTasaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  sortByTasaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaBps', Sort.desc);
    });
  }
}

extension ConditionSegmentQuerySortThenBy
    on QueryBuilder<ConditionSegment, ConditionSegment, QSortThenBy> {
  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByCuotaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByCuotaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByFechaFin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaFin', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByFechaFinDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaFin', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByFechaInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaInicio', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByFeciBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenBySeguroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenBySeguroBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.desc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByTasaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaBps', Sort.asc);
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QAfterSortBy>
  thenByTasaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaBps', Sort.desc);
    });
  }
}

extension ConditionSegmentQueryWhereDistinct
    on QueryBuilder<ConditionSegment, ConditionSegment, QDistinct> {
  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'comisionBps');
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctByCuotaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cuotaBps');
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctByFechaFin() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaFin');
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctByFechaInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaInicio');
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feciBps');
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'loanId');
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctBySeguroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'seguroBps');
    });
  }

  QueryBuilder<ConditionSegment, ConditionSegment, QDistinct>
  distinctByTasaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tasaBps');
    });
  }
}

extension ConditionSegmentQueryProperty
    on QueryBuilder<ConditionSegment, ConditionSegment, QQueryProperty> {
  QueryBuilder<ConditionSegment, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ConditionSegment, int, QQueryOperations> comisionBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comisionBps');
    });
  }

  QueryBuilder<ConditionSegment, int, QQueryOperations> cuotaBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cuotaBps');
    });
  }

  QueryBuilder<ConditionSegment, DateTime?, QQueryOperations>
  fechaFinProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaFin');
    });
  }

  QueryBuilder<ConditionSegment, DateTime, QQueryOperations>
  fechaInicioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaInicio');
    });
  }

  QueryBuilder<ConditionSegment, int, QQueryOperations> feciBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feciBps');
    });
  }

  QueryBuilder<ConditionSegment, int, QQueryOperations> loanIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'loanId');
    });
  }

  QueryBuilder<ConditionSegment, int, QQueryOperations> seguroBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'seguroBps');
    });
  }

  QueryBuilder<ConditionSegment, int, QQueryOperations> tasaBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tasaBps');
    });
  }
}
