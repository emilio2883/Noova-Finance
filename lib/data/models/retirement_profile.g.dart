// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'retirement_profile.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetRetirementProfileCollection on Isar {
  IsarCollection<RetirementProfile> get retirementProfiles => this.collection();
}

const RetirementProfileSchema = CollectionSchema(
  name: r'RetirementProfile',
  id: 1370351502096557196,
  properties: {
    r'ahorroActualBps': PropertySchema(
      id: 0,
      name: r'ahorroActualBps',
      type: IsarType.long,
    ),
    r'aporteMensualBps': PropertySchema(
      id: 1,
      name: r'aporteMensualBps',
      type: IsarType.long,
    ),
    r'comisionBps': PropertySchema(
      id: 2,
      name: r'comisionBps',
      type: IsarType.long,
    ),
    r'createdAt': PropertySchema(
      id: 3,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'edadActual': PropertySchema(
      id: 4,
      name: r'edadActual',
      type: IsarType.long,
    ),
    r'edadRetiro': PropertySchema(
      id: 5,
      name: r'edadRetiro',
      type: IsarType.long,
    ),
    r'esperanzaVida': PropertySchema(
      id: 6,
      name: r'esperanzaVida',
      type: IsarType.long,
    ),
    r'inflacionBps': PropertySchema(
      id: 7,
      name: r'inflacionBps',
      type: IsarType.long,
    ),
    r'ingresoDeseadoBps': PropertySchema(
      id: 8,
      name: r'ingresoDeseadoBps',
      type: IsarType.long,
    ),
    r'ingresoMensualBps': PropertySchema(
      id: 9,
      name: r'ingresoMensualBps',
      type: IsarType.long,
    ),
    r'isActive': PropertySchema(id: 10, name: r'isActive', type: IsarType.bool),
    r'nombre': PropertySchema(id: 11, name: r'nombre', type: IsarType.string),
    r'rendimientoBps': PropertySchema(
      id: 12,
      name: r'rendimientoBps',
      type: IsarType.long,
    ),
    r'tasaRetiroBps': PropertySchema(
      id: 13,
      name: r'tasaRetiroBps',
      type: IsarType.long,
    ),
    r'updatedAt': PropertySchema(
      id: 14,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
  },

  estimateSize: _retirementProfileEstimateSize,
  serialize: _retirementProfileSerialize,
  deserialize: _retirementProfileDeserialize,
  deserializeProp: _retirementProfileDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _retirementProfileGetId,
  getLinks: _retirementProfileGetLinks,
  attach: _retirementProfileAttach,
  version: '3.4.1',
);

int _retirementProfileEstimateSize(
  RetirementProfile object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.nombre;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _retirementProfileSerialize(
  RetirementProfile object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.ahorroActualBps);
  writer.writeLong(offsets[1], object.aporteMensualBps);
  writer.writeLong(offsets[2], object.comisionBps);
  writer.writeDateTime(offsets[3], object.createdAt);
  writer.writeLong(offsets[4], object.edadActual);
  writer.writeLong(offsets[5], object.edadRetiro);
  writer.writeLong(offsets[6], object.esperanzaVida);
  writer.writeLong(offsets[7], object.inflacionBps);
  writer.writeLong(offsets[8], object.ingresoDeseadoBps);
  writer.writeLong(offsets[9], object.ingresoMensualBps);
  writer.writeBool(offsets[10], object.isActive);
  writer.writeString(offsets[11], object.nombre);
  writer.writeLong(offsets[12], object.rendimientoBps);
  writer.writeLong(offsets[13], object.tasaRetiroBps);
  writer.writeDateTime(offsets[14], object.updatedAt);
}

RetirementProfile _retirementProfileDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RetirementProfile(
    ahorroActualBps: reader.readLongOrNull(offsets[0]) ?? 0,
    aporteMensualBps: reader.readLongOrNull(offsets[1]) ?? 0,
    comisionBps: reader.readLongOrNull(offsets[2]) ?? 100,
    edadActual: reader.readLongOrNull(offsets[4]) ?? 35,
    edadRetiro: reader.readLongOrNull(offsets[5]) ?? 65,
    esperanzaVida: reader.readLongOrNull(offsets[6]),
    inflacionBps: reader.readLongOrNull(offsets[7]) ?? 250,
    ingresoDeseadoBps: reader.readLongOrNull(offsets[8]) ?? 0,
    ingresoMensualBps: reader.readLongOrNull(offsets[9]) ?? 0,
    isActive: reader.readBoolOrNull(offsets[10]) ?? true,
    nombre: reader.readStringOrNull(offsets[11]),
    rendimientoBps: reader.readLongOrNull(offsets[12]) ?? 650,
    tasaRetiroBps: reader.readLongOrNull(offsets[13]) ?? 400,
  );
  object.createdAt = reader.readDateTime(offsets[3]);
  object.id = id;
  object.updatedAt = reader.readDateTime(offsets[14]);
  return object;
}

P _retirementProfileDeserializeProp<P>(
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
      return (reader.readLongOrNull(offset) ?? 100) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 35) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 65) as P;
    case 6:
      return (reader.readLongOrNull(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset) ?? 250) as P;
    case 8:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 9:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 10:
      return (reader.readBoolOrNull(offset) ?? true) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readLongOrNull(offset) ?? 650) as P;
    case 13:
      return (reader.readLongOrNull(offset) ?? 400) as P;
    case 14:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _retirementProfileGetId(RetirementProfile object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _retirementProfileGetLinks(
  RetirementProfile object,
) {
  return [];
}

void _retirementProfileAttach(
  IsarCollection<dynamic> col,
  Id id,
  RetirementProfile object,
) {
  object.id = id;
}

extension RetirementProfileQueryWhereSort
    on QueryBuilder<RetirementProfile, RetirementProfile, QWhere> {
  QueryBuilder<RetirementProfile, RetirementProfile, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension RetirementProfileQueryWhere
    on QueryBuilder<RetirementProfile, RetirementProfile, QWhereClause> {
  QueryBuilder<RetirementProfile, RetirementProfile, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterWhereClause>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterWhereClause>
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
}

extension RetirementProfileQueryFilter
    on QueryBuilder<RetirementProfile, RetirementProfile, QFilterCondition> {
  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ahorroActualBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ahorroActualBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ahorroActualBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ahorroActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ahorroActualBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ahorroActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ahorroActualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ahorroActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  aporteMensualBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'aporteMensualBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  aporteMensualBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'aporteMensualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  aporteMensualBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'aporteMensualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  aporteMensualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'aporteMensualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  comisionBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'comisionBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadActualEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'edadActual', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadActualGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'edadActual',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadActualLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'edadActual',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadActualBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'edadActual',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadRetiroEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'edadRetiro', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadRetiroGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'edadRetiro',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadRetiroLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'edadRetiro',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  edadRetiroBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'edadRetiro',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  esperanzaVidaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'esperanzaVida'),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  esperanzaVidaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'esperanzaVida'),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  esperanzaVidaEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'esperanzaVida', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  esperanzaVidaGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'esperanzaVida',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  esperanzaVidaLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'esperanzaVida',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  esperanzaVidaBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'esperanzaVida',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  inflacionBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'inflacionBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  inflacionBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'inflacionBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  inflacionBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'inflacionBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  inflacionBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'inflacionBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoDeseadoBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ingresoDeseadoBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoDeseadoBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ingresoDeseadoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoDeseadoBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ingresoDeseadoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoDeseadoBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ingresoDeseadoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoMensualBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ingresoMensualBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoMensualBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ingresoMensualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoMensualBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ingresoMensualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  ingresoMensualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ingresoMensualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  isActiveEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isActive', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'nombre'),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'nombre'),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreEqualTo(String? value, {bool caseSensitive = true}) {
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreGreaterThan(
    String? value, {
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreLessThan(
    String? value, {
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreBetween(
    String? lower,
    String? upper, {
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  nombreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  rendimientoBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rendimientoBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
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

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  tasaRetiroBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tasaRetiroBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  tasaRetiroBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'tasaRetiroBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  tasaRetiroBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'tasaRetiroBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  tasaRetiroBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tasaRetiroBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'updatedAt', value: value),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  updatedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  updatedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterFilterCondition>
  updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'updatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension RetirementProfileQueryObject
    on QueryBuilder<RetirementProfile, RetirementProfile, QFilterCondition> {}

extension RetirementProfileQueryLinks
    on QueryBuilder<RetirementProfile, RetirementProfile, QFilterCondition> {}

extension RetirementProfileQuerySortBy
    on QueryBuilder<RetirementProfile, RetirementProfile, QSortBy> {
  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByAhorroActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ahorroActualBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByAhorroActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ahorroActualBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByAporteMensualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteMensualBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByAporteMensualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteMensualBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByEdadActual() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadActual', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByEdadActualDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadActual', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByEdadRetiro() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadRetiro', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByEdadRetiroDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadRetiro', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByEsperanzaVida() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'esperanzaVida', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByEsperanzaVidaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'esperanzaVida', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByInflacionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inflacionBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByInflacionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inflacionBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByIngresoDeseadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoDeseadoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByIngresoDeseadoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoDeseadoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByIngresoMensualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoMensualBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByIngresoMensualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoMensualBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByRendimientoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByRendimientoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByTasaRetiroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaRetiroBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByTasaRetiroBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaRetiroBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension RetirementProfileQuerySortThenBy
    on QueryBuilder<RetirementProfile, RetirementProfile, QSortThenBy> {
  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByAhorroActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ahorroActualBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByAhorroActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ahorroActualBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByAporteMensualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteMensualBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByAporteMensualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'aporteMensualBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByEdadActual() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadActual', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByEdadActualDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadActual', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByEdadRetiro() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadRetiro', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByEdadRetiroDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'edadRetiro', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByEsperanzaVida() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'esperanzaVida', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByEsperanzaVidaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'esperanzaVida', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByInflacionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inflacionBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByInflacionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inflacionBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByIngresoDeseadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoDeseadoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByIngresoDeseadoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoDeseadoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByIngresoMensualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoMensualBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByIngresoMensualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ingresoMensualBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByIsActiveDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isActive', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByRendimientoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByRendimientoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rendimientoBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByTasaRetiroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaRetiroBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByTasaRetiroBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaRetiroBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QAfterSortBy>
  thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension RetirementProfileQueryWhereDistinct
    on QueryBuilder<RetirementProfile, RetirementProfile, QDistinct> {
  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByAhorroActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ahorroActualBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByAporteMensualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'aporteMensualBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'comisionBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByEdadActual() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'edadActual');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByEdadRetiro() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'edadRetiro');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByEsperanzaVida() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'esperanzaVida');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByInflacionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'inflacionBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByIngresoDeseadoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ingresoDeseadoBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByIngresoMensualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ingresoMensualBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByIsActive() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isActive');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByNombre({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nombre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByRendimientoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rendimientoBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByTasaRetiroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tasaRetiroBps');
    });
  }

  QueryBuilder<RetirementProfile, RetirementProfile, QDistinct>
  distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension RetirementProfileQueryProperty
    on QueryBuilder<RetirementProfile, RetirementProfile, QQueryProperty> {
  QueryBuilder<RetirementProfile, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations>
  ahorroActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ahorroActualBps');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations>
  aporteMensualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'aporteMensualBps');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations> comisionBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comisionBps');
    });
  }

  QueryBuilder<RetirementProfile, DateTime, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations> edadActualProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'edadActual');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations> edadRetiroProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'edadRetiro');
    });
  }

  QueryBuilder<RetirementProfile, int?, QQueryOperations>
  esperanzaVidaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'esperanzaVida');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations>
  inflacionBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'inflacionBps');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations>
  ingresoDeseadoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ingresoDeseadoBps');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations>
  ingresoMensualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ingresoMensualBps');
    });
  }

  QueryBuilder<RetirementProfile, bool, QQueryOperations> isActiveProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isActive');
    });
  }

  QueryBuilder<RetirementProfile, String?, QQueryOperations> nombreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nombre');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations>
  rendimientoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rendimientoBps');
    });
  }

  QueryBuilder<RetirementProfile, int, QQueryOperations>
  tasaRetiroBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tasaRetiroBps');
    });
  }

  QueryBuilder<RetirementProfile, DateTime, QQueryOperations>
  updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
