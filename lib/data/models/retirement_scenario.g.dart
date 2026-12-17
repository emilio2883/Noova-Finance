// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'retirement_scenario.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetRetirementScenarioCollection on Isar {
  IsarCollection<RetirementScenario> get retirementScenarios =>
      this.collection();
}

const RetirementScenarioSchema = CollectionSchema(
  name: r'RetirementScenario',
  id: 8335314946386193778,
  properties: {
    r'aporteRequeridoBps': PropertySchema(
      id: 0,
      name: r'aporteRequeridoBps',
      type: IsarType.long,
    ),
    r'brechaBps': PropertySchema(
      id: 1,
      name: r'brechaBps',
      type: IsarType.long,
    ),
    r'capitalNecesarioBps': PropertySchema(
      id: 2,
      name: r'capitalNecesarioBps',
      type: IsarType.long,
    ),
    r'capitalProyectadoBps': PropertySchema(
      id: 3,
      name: r'capitalProyectadoBps',
      type: IsarType.long,
    ),
    r'createdAt': PropertySchema(
      id: 4,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'ingresoEstimadoBps': PropertySchema(
      id: 5,
      name: r'ingresoEstimadoBps',
      type: IsarType.long,
    ),
    r'nombre': PropertySchema(
      id: 6,
      name: r'nombre',
      type: IsarType.string,
      enumMap: _RetirementScenarionombreEnumValueMap,
    ),
    r'profileId': PropertySchema(
      id: 7,
      name: r'profileId',
      type: IsarType.long,
    ),
    r'readiness': PropertySchema(
      id: 8,
      name: r'readiness',
      type: IsarType.long,
    ),
    r'rendimientoBps': PropertySchema(
      id: 9,
      name: r'rendimientoBps',
      type: IsarType.long,
    ),
    r'replacementBps': PropertySchema(
      id: 10,
      name: r'replacementBps',
      type: IsarType.long,
    ),
  },

  estimateSize: _retirementScenarioEstimateSize,
  serialize: _retirementScenarioSerialize,
  deserialize: _retirementScenarioDeserialize,
  deserializeProp: _retirementScenarioDeserializeProp,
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

  getId: _retirementScenarioGetId,
  getLinks: _retirementScenarioGetLinks,
  attach: _retirementScenarioAttach,
  version: '3.4.1',
);

int _retirementScenarioEstimateSize(
  RetirementScenario object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.nombre.name.length * 3;
  return bytesCount;
}

void _retirementScenarioSerialize(
  RetirementScenario object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.aporteRequeridoBps);
  writer.writeLong(offsets[1], object.brechaBps);
  writer.writeLong(offsets[2], object.capitalNecesarioBps);
  writer.writeLong(offsets[3], object.capitalProyectadoBps);
  writer.writeDateTime(offsets[4], object.createdAt);
  writer.writeLong(offsets[5], object.ingresoEstimadoBps);
  writer.writeString(offsets[6], object.nombre.name);
  writer.writeLong(offsets[7], object.profileId);
  writer.writeLong(offsets[8], object.readiness);
  writer.writeLong(offsets[9], object.rendimientoBps);
  writer.writeLong(offsets[10], object.replacementBps);
}

RetirementScenario _retirementScenarioDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RetirementScenario(
    aporteRequeridoBps: reader.readLongOrNull(offsets[0]) ?? 0,
    brechaBps: reader.readLongOrNull(offsets[1]) ?? 0,
    capitalNecesarioBps: reader.readLongOrNull(offsets[2]) ?? 0,
    capitalProyectadoBps: reader.readLongOrNull(offsets[3]) ?? 0,
    ingresoEstimadoBps: reader.readLongOrNull(offsets[5]) ?? 0,
    nombre:
        _RetirementScenarionombreValueEnumMap[reader.readStringOrNull(
          offsets[6],
        )] ??
        RetirementScenarioName.base,
    profileId: reader.readLongOrNull(offsets[7]) ?? 0,
    readiness: reader.readLongOrNull(offsets[8]) ?? 0,
    rendimientoBps: reader.readLongOrNull(offsets[9]) ?? 0,
    replacementBps: reader.readLongOrNull(offsets[10]) ?? 0,
  );
  object.createdAt = reader.readDateTime(offsets[4]);
  object.id = id;
  return object;
}

P _retirementScenarioDeserializeProp<P>(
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
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (_RetirementScenarionombreValueEnumMap[reader.readStringOrNull(
                offset,
              )] ??
              RetirementScenarioName.base)
          as P;
    case 7:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 8:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 9:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 10:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _RetirementScenarionombreEnumValueMap = {
  r'conservador': r'conservador',
  r'base': r'base',
  r'optimista': r'optimista',
};
const _RetirementScenarionombreValueEnumMap = {
  r'conservador': RetirementScenarioName.conservador,
  r'base': RetirementScenarioName.base,
  r'optimista': RetirementScenarioName.optimista,
};

Id _retirementScenarioGetId(RetirementScenario object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _retirementScenarioGetLinks(
  RetirementScenario object,
) {
  return [];
}

void _retirementScenarioAttach(
  IsarCollection<dynamic> col,
  Id id,
  RetirementScenario object,
) {
  object.id = id;
}

extension RetirementScenarioQueryWhereSort
    on QueryBuilder<RetirementScenario, RetirementScenario, QWhere> {
  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhere>
  anyProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'profileId'),
      );
    });
  }
}

extension RetirementScenarioQueryWhere
    on QueryBuilder<RetirementScenario, RetirementScenario, QWhereClause> {
  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
  profileIdEqualTo(int profileId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'profileId', value: [profileId]),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterWhereClause>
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

extension RetirementScenarioQueryFilter
    on QueryBuilder<RetirementScenario, RetirementScenario, QFilterCondition> {
  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  aporteRequeridoBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'aporteRequeridoBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  aporteRequeridoBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'aporteRequeridoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  aporteRequeridoBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'aporteRequeridoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  aporteRequeridoBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'aporteRequeridoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  brechaBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'brechaBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  brechaBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'brechaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  brechaBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'brechaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  brechaBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'brechaBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalNecesarioBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'capitalNecesarioBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalNecesarioBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'capitalNecesarioBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalNecesarioBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'capitalNecesarioBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalNecesarioBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'capitalNecesarioBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalProyectadoBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'capitalProyectadoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalProyectadoBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'capitalProyectadoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalProyectadoBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'capitalProyectadoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  capitalProyectadoBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'capitalProyectadoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  createdAtGreaterThan(DateTime value, {bool include = false}) {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  createdAtLessThan(DateTime value, {bool include = false}) {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  createdAtBetween(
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  ingresoEstimadoBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ingresoEstimadoBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  ingresoEstimadoBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ingresoEstimadoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  ingresoEstimadoBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ingresoEstimadoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  ingresoEstimadoBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ingresoEstimadoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreEqualTo(RetirementScenarioName value, {bool caseSensitive = true}) {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreGreaterThan(
    RetirementScenarioName value, {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreLessThan(
    RetirementScenarioName value, {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreBetween(
    RetirementScenarioName lower,
    RetirementScenarioName upper, {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreEndsWith(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreContains(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreMatches(String pattern, {bool caseSensitive = true}) {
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  nombreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  profileIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'profileId', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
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

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  readinessEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'readiness', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  readinessGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'readiness',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  readinessLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'readiness',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  readinessBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'readiness',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  rendimientoBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rendimientoBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  rendimientoBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rendimientoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  rendimientoBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rendimientoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  rendimientoBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rendimientoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  replacementBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'replacementBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  replacementBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'replacementBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  replacementBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'replacementBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterFilterCondition>
  replacementBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'replacementBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension RetirementScenarioQueryObject
    on QueryBuilder<RetirementScenario, RetirementScenario, QFilterCondition> {}

extension RetirementScenarioQueryLinks
    on QueryBuilder<RetirementScenario, RetirementScenario, QFilterCondition> {}

extension RetirementScenarioQuerySortBy
    on QueryBuilder<RetirementScenario, RetirementScenario, QSortBy> {
  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByAporteRequeridoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRequeridoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByAporteRequeridoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRequeridoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByBrechaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brechaBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByBrechaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brechaBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByCapitalNecesarioBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalNecesarioBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByCapitalNecesarioBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalNecesarioBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByCapitalProyectadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalProyectadoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByCapitalProyectadoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalProyectadoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByIngresoEstimadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoEstimadoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByIngresoEstimadoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoEstimadoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByProfileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByReadiness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readiness', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByReadinessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readiness', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByRendimientoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByRendimientoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByReplacementBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replacementBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  sortByReplacementBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replacementBps', Sort.desc);
    });
  }
}

extension RetirementScenarioQuerySortThenBy
    on QueryBuilder<RetirementScenario, RetirementScenario, QSortThenBy> {
  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByAporteRequeridoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRequeridoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByAporteRequeridoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteRequeridoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByBrechaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brechaBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByBrechaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'brechaBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByCapitalNecesarioBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalNecesarioBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByCapitalNecesarioBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalNecesarioBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByCapitalProyectadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalProyectadoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByCapitalProyectadoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capitalProyectadoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByIngresoEstimadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoEstimadoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByIngresoEstimadoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoEstimadoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByProfileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByReadiness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readiness', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByReadinessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readiness', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByRendimientoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByRendimientoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByReplacementBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replacementBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QAfterSortBy>
  thenByReplacementBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replacementBps', Sort.desc);
    });
  }
}

extension RetirementScenarioQueryWhereDistinct
    on QueryBuilder<RetirementScenario, RetirementScenario, QDistinct> {
  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByAporteRequeridoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'aporteRequeridoBps');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByBrechaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'brechaBps');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByCapitalNecesarioBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'capitalNecesarioBps');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByCapitalProyectadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'capitalProyectadoBps');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByIngresoEstimadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ingresoEstimadoBps');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByNombre({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nombre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'profileId');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByReadiness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'readiness');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByRendimientoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rendimientoBps');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenario, QDistinct>
  distinctByReplacementBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'replacementBps');
    });
  }
}

extension RetirementScenarioQueryProperty
    on QueryBuilder<RetirementScenario, RetirementScenario, QQueryProperty> {
  QueryBuilder<RetirementScenario, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations>
  aporteRequeridoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'aporteRequeridoBps');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations> brechaBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'brechaBps');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations>
  capitalNecesarioBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'capitalNecesarioBps');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations>
  capitalProyectadoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'capitalProyectadoBps');
    });
  }

  QueryBuilder<RetirementScenario, DateTime, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations>
  ingresoEstimadoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ingresoEstimadoBps');
    });
  }

  QueryBuilder<RetirementScenario, RetirementScenarioName, QQueryOperations>
  nombreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nombre');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations> profileIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'profileId');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations> readinessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'readiness');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations>
  rendimientoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rendimientoBps');
    });
  }

  QueryBuilder<RetirementScenario, int, QQueryOperations>
  replacementBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'replacementBps');
    });
  }
}
