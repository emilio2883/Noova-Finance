// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'retirement_product.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetRetirementProductCollection on Isar {
  IsarCollection<RetirementProduct> get retirementProducts => this.collection();
}

const RetirementProductSchema = CollectionSchema(
  name: r'RetirementProduct',
  id: -2737021947114421645,
  properties: {
    r'activo': PropertySchema(id: 0, name: r'activo', type: IsarType.bool),
    r'actualizadoEl': PropertySchema(
      id: 1,
      name: r'actualizadoEl',
      type: IsarType.dateTime,
    ),
    r'beneficioFiscal': PropertySchema(
      id: 2,
      name: r'beneficioFiscal',
      type: IsarType.bool,
    ),
    r'beneficioFiscalTexto': PropertySchema(
      id: 3,
      name: r'beneficioFiscalTexto',
      type: IsarType.string,
    ),
    r'comisionBps': PropertySchema(
      id: 4,
      name: r'comisionBps',
      type: IsarType.long,
    ),
    r'comisionTexto': PropertySchema(
      id: 5,
      name: r'comisionTexto',
      type: IsarType.string,
    ),
    r'fuenteUrl': PropertySchema(
      id: 6,
      name: r'fuenteUrl',
      type: IsarType.string,
    ),
    r'liquidez': PropertySchema(
      id: 7,
      name: r'liquidez',
      type: IsarType.string,
      enumMap: _RetirementProductliquidezEnumValueMap,
    ),
    r'minimoTexto': PropertySchema(
      id: 8,
      name: r'minimoTexto',
      type: IsarType.string,
    ),
    r'nombre': PropertySchema(id: 9, name: r'nombre', type: IsarType.string),
    r'nota': PropertySchema(id: 10, name: r'nota', type: IsarType.string),
    r'pais': PropertySchema(id: 11, name: r'pais', type: IsarType.string),
    r'proveedores': PropertySchema(
      id: 12,
      name: r'proveedores',
      type: IsarType.string,
    ),
    r'retornoMaxBps': PropertySchema(
      id: 13,
      name: r'retornoMaxBps',
      type: IsarType.long,
    ),
    r'retornoMinBps': PropertySchema(
      id: 14,
      name: r'retornoMinBps',
      type: IsarType.long,
    ),
    r'retornoTexto': PropertySchema(
      id: 15,
      name: r'retornoTexto',
      type: IsarType.string,
    ),
    r'riesgo': PropertySchema(id: 16, name: r'riesgo', type: IsarType.long),
    r'supervisor': PropertySchema(
      id: 17,
      name: r'supervisor',
      type: IsarType.string,
    ),
    r'tipo': PropertySchema(
      id: 18,
      name: r'tipo',
      type: IsarType.string,
      enumMap: _RetirementProducttipoEnumValueMap,
    ),
  },

  estimateSize: _retirementProductEstimateSize,
  serialize: _retirementProductSerialize,
  deserialize: _retirementProductDeserialize,
  deserializeProp: _retirementProductDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _retirementProductGetId,
  getLinks: _retirementProductGetLinks,
  attach: _retirementProductAttach,
  version: '3.4.1',
);

int _retirementProductEstimateSize(
  RetirementProduct object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.beneficioFiscalTexto.length * 3;
  bytesCount += 3 + object.comisionTexto.length * 3;
  {
    final value = object.fuenteUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.liquidez.name.length * 3;
  bytesCount += 3 + object.minimoTexto.length * 3;
  bytesCount += 3 + object.nombre.length * 3;
  bytesCount += 3 + object.nota.length * 3;
  bytesCount += 3 + object.pais.length * 3;
  bytesCount += 3 + object.proveedores.length * 3;
  bytesCount += 3 + object.retornoTexto.length * 3;
  bytesCount += 3 + object.supervisor.length * 3;
  bytesCount += 3 + object.tipo.name.length * 3;
  return bytesCount;
}

void _retirementProductSerialize(
  RetirementProduct object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.activo);
  writer.writeDateTime(offsets[1], object.actualizadoEl);
  writer.writeBool(offsets[2], object.beneficioFiscal);
  writer.writeString(offsets[3], object.beneficioFiscalTexto);
  writer.writeLong(offsets[4], object.comisionBps);
  writer.writeString(offsets[5], object.comisionTexto);
  writer.writeString(offsets[6], object.fuenteUrl);
  writer.writeString(offsets[7], object.liquidez.name);
  writer.writeString(offsets[8], object.minimoTexto);
  writer.writeString(offsets[9], object.nombre);
  writer.writeString(offsets[10], object.nota);
  writer.writeString(offsets[11], object.pais);
  writer.writeString(offsets[12], object.proveedores);
  writer.writeLong(offsets[13], object.retornoMaxBps);
  writer.writeLong(offsets[14], object.retornoMinBps);
  writer.writeString(offsets[15], object.retornoTexto);
  writer.writeLong(offsets[16], object.riesgo);
  writer.writeString(offsets[17], object.supervisor);
  writer.writeString(offsets[18], object.tipo.name);
}

RetirementProduct _retirementProductDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RetirementProduct(
    activo: reader.readBoolOrNull(offsets[0]) ?? true,
    beneficioFiscal: reader.readBoolOrNull(offsets[2]) ?? false,
    beneficioFiscalTexto: reader.readStringOrNull(offsets[3]) ?? '',
    comisionBps: reader.readLongOrNull(offsets[4]),
    comisionTexto: reader.readStringOrNull(offsets[5]) ?? '',
    fuenteUrl: reader.readStringOrNull(offsets[6]),
    liquidez:
        _RetirementProductliquidezValueEnumMap[reader.readStringOrNull(
          offsets[7],
        )] ??
        RetirementLiquidity.media,
    minimoTexto: reader.readStringOrNull(offsets[8]) ?? '',
    nombre: reader.readStringOrNull(offsets[9]) ?? '',
    nota: reader.readStringOrNull(offsets[10]) ?? '',
    pais: reader.readStringOrNull(offsets[11]) ?? 'PA',
    proveedores: reader.readStringOrNull(offsets[12]) ?? '',
    retornoMaxBps: reader.readLongOrNull(offsets[13]) ?? 0,
    retornoMinBps: reader.readLongOrNull(offsets[14]) ?? 0,
    retornoTexto: reader.readStringOrNull(offsets[15]) ?? '',
    riesgo: reader.readLongOrNull(offsets[16]) ?? 3,
    supervisor: reader.readStringOrNull(offsets[17]) ?? '',
    tipo:
        _RetirementProducttipoValueEnumMap[reader.readStringOrNull(
          offsets[18],
        )] ??
        RetirementProductType.pjp,
  );
  object.actualizadoEl = reader.readDateTime(offsets[1]);
  object.id = id;
  return object;
}

P _retirementProductDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBoolOrNull(offset) ?? true) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 3:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 4:
      return (reader.readLongOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (_RetirementProductliquidezValueEnumMap[reader.readStringOrNull(
                offset,
              )] ??
              RetirementLiquidity.media)
          as P;
    case 8:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 9:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 10:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 11:
      return (reader.readStringOrNull(offset) ?? 'PA') as P;
    case 12:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 13:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 14:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 15:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 16:
      return (reader.readLongOrNull(offset) ?? 3) as P;
    case 17:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 18:
      return (_RetirementProducttipoValueEnumMap[reader.readStringOrNull(
                offset,
              )] ??
              RetirementProductType.pjp)
          as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _RetirementProductliquidezEnumValueMap = {
  r'muyBaja': r'muyBaja',
  r'baja': r'baja',
  r'media': r'media',
  r'alta': r'alta',
  r'muyAlta': r'muyAlta',
};
const _RetirementProductliquidezValueEnumMap = {
  r'muyBaja': RetirementLiquidity.muyBaja,
  r'baja': RetirementLiquidity.baja,
  r'media': RetirementLiquidity.media,
  r'alta': RetirementLiquidity.alta,
  r'muyAlta': RetirementLiquidity.muyAlta,
};
const _RetirementProducttipoEnumValueMap = {
  r'pjp': r'pjp',
  r'rentaVitalicia': r'rentaVitalicia',
  r'fondoConservador': r'fondoConservador',
  r'fondoBalanceado': r'fondoBalanceado',
  r'depositoPlazo': r'depositoPlazo',
  r'cuentaAhorro': r'cuentaAhorro',
  r'etfInternacional': r'etfInternacional',
};
const _RetirementProducttipoValueEnumMap = {
  r'pjp': RetirementProductType.pjp,
  r'rentaVitalicia': RetirementProductType.rentaVitalicia,
  r'fondoConservador': RetirementProductType.fondoConservador,
  r'fondoBalanceado': RetirementProductType.fondoBalanceado,
  r'depositoPlazo': RetirementProductType.depositoPlazo,
  r'cuentaAhorro': RetirementProductType.cuentaAhorro,
  r'etfInternacional': RetirementProductType.etfInternacional,
};

Id _retirementProductGetId(RetirementProduct object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _retirementProductGetLinks(
  RetirementProduct object,
) {
  return [];
}

void _retirementProductAttach(
  IsarCollection<dynamic> col,
  Id id,
  RetirementProduct object,
) {
  object.id = id;
}

extension RetirementProductQueryWhereSort
    on QueryBuilder<RetirementProduct, RetirementProduct, QWhere> {
  QueryBuilder<RetirementProduct, RetirementProduct, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension RetirementProductQueryWhere
    on QueryBuilder<RetirementProduct, RetirementProduct, QWhereClause> {
  QueryBuilder<RetirementProduct, RetirementProduct, QAfterWhereClause>
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterWhereClause>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterWhereClause>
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

extension RetirementProductQueryFilter
    on QueryBuilder<RetirementProduct, RetirementProduct, QFilterCondition> {
  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  activoEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'activo', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  actualizadoElEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'actualizadoEl', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  actualizadoElGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'actualizadoEl',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  actualizadoElLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'actualizadoEl',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  actualizadoElBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'actualizadoEl',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'beneficioFiscal', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'beneficioFiscalTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'beneficioFiscalTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'beneficioFiscalTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'beneficioFiscalTexto',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'beneficioFiscalTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'beneficioFiscalTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'beneficioFiscalTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'beneficioFiscalTexto',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'beneficioFiscalTexto', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  beneficioFiscalTextoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'beneficioFiscalTexto',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'comisionBps'),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'comisionBps'),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'comisionBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionBpsGreaterThan(int? value, {bool include = false}) {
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionBpsLessThan(int? value, {bool include = false}) {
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionBpsBetween(
    int? lower,
    int? upper, {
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'comisionTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'comisionTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'comisionTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'comisionTexto',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'comisionTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'comisionTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'comisionTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'comisionTexto',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'comisionTexto', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  comisionTextoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'comisionTexto', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fuenteUrl'),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fuenteUrl'),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'fuenteUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fuenteUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fuenteUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fuenteUrl',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'fuenteUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'fuenteUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'fuenteUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'fuenteUrl',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fuenteUrl', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  fuenteUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'fuenteUrl', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezEqualTo(RetirementLiquidity value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'liquidez',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezGreaterThan(
    RetirementLiquidity value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'liquidez',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezLessThan(
    RetirementLiquidity value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'liquidez',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezBetween(
    RetirementLiquidity lower,
    RetirementLiquidity upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'liquidez',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'liquidez',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'liquidez',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'liquidez',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'liquidez',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'liquidez', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  liquidezIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'liquidez', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'minimoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'minimoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'minimoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'minimoTexto',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'minimoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'minimoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'minimoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'minimoTexto',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'minimoTexto', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  minimoTextoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'minimoTexto', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  nombreEqualTo(String value, {bool caseSensitive = true}) {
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  nombreLessThan(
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  nombreBetween(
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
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

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  nombreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  nombreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'nota',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nota',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nota',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nota',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'nota',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'nota',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'nota',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'nota',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nota', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  notaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nota', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'pais',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'pais',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'pais',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'pais',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'pais',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'pais',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'pais',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'pais',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pais', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  paisIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'pais', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'proveedores',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'proveedores',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'proveedores',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'proveedores',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'proveedores',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'proveedores',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'proveedores',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'proveedores',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'proveedores', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  proveedoresIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'proveedores', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMaxBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'retornoMaxBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMaxBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'retornoMaxBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMaxBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'retornoMaxBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMaxBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'retornoMaxBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMinBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'retornoMinBps', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMinBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'retornoMinBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMinBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'retornoMinBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoMinBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'retornoMinBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'retornoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'retornoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'retornoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'retornoTexto',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'retornoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'retornoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'retornoTexto',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'retornoTexto',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'retornoTexto', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  retornoTextoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'retornoTexto', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  riesgoEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'riesgo', value: value),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  riesgoGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'riesgo',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  riesgoLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'riesgo',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  riesgoBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'riesgo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'supervisor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'supervisor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'supervisor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'supervisor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'supervisor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'supervisor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'supervisor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'supervisor',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'supervisor', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  supervisorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'supervisor', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoEqualTo(RetirementProductType value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'tipo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoGreaterThan(
    RetirementProductType value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'tipo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoLessThan(
    RetirementProductType value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'tipo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoBetween(
    RetirementProductType lower,
    RetirementProductType upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tipo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'tipo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'tipo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'tipo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'tipo',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tipo', value: ''),
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterFilterCondition>
  tipoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'tipo', value: ''),
      );
    });
  }
}

extension RetirementProductQueryObject
    on QueryBuilder<RetirementProduct, RetirementProduct, QFilterCondition> {}

extension RetirementProductQueryLinks
    on QueryBuilder<RetirementProduct, RetirementProduct, QFilterCondition> {}

extension RetirementProductQuerySortBy
    on QueryBuilder<RetirementProduct, RetirementProduct, QSortBy> {
  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByActivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activo', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByActivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activo', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByActualizadoEl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualizadoEl', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByActualizadoElDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualizadoEl', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByBeneficioFiscal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscal', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByBeneficioFiscalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscal', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByBeneficioFiscalTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscalTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByBeneficioFiscalTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscalTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByComisionTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByComisionTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByFuenteUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteUrl', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByFuenteUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteUrl', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByLiquidez() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'liquidez', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByLiquidezDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'liquidez', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByMinimoTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minimoTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByMinimoTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minimoTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByNota() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nota', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByNotaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nota', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByPais() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pais', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByPaisDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pais', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByProveedores() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proveedores', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByProveedoresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proveedores', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRetornoMaxBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMaxBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRetornoMaxBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMaxBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRetornoMinBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMinBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRetornoMinBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMinBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRetornoTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRetornoTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRiesgo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'riesgo', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByRiesgoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'riesgo', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortBySupervisor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supervisor', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortBySupervisorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supervisor', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByTipo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  sortByTipoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.desc);
    });
  }
}

extension RetirementProductQuerySortThenBy
    on QueryBuilder<RetirementProduct, RetirementProduct, QSortThenBy> {
  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByActivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activo', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByActivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activo', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByActualizadoEl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualizadoEl', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByActualizadoElDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actualizadoEl', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByBeneficioFiscal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscal', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByBeneficioFiscalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscal', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByBeneficioFiscalTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscalTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByBeneficioFiscalTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'beneficioFiscalTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByComisionTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByComisionTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByFuenteUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteUrl', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByFuenteUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteUrl', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByLiquidez() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'liquidez', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByLiquidezDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'liquidez', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByMinimoTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minimoTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByMinimoTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minimoTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByNota() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nota', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByNotaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nota', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByPais() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pais', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByPaisDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pais', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByProveedores() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proveedores', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByProveedoresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proveedores', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRetornoMaxBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMaxBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRetornoMaxBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMaxBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRetornoMinBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMinBps', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRetornoMinBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoMinBps', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRetornoTexto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoTexto', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRetornoTextoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retornoTexto', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRiesgo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'riesgo', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByRiesgoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'riesgo', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenBySupervisor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supervisor', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenBySupervisorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supervisor', Sort.desc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByTipo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.asc);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QAfterSortBy>
  thenByTipoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.desc);
    });
  }
}

extension RetirementProductQueryWhereDistinct
    on QueryBuilder<RetirementProduct, RetirementProduct, QDistinct> {
  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByActivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activo');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByActualizadoEl() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actualizadoEl');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByBeneficioFiscal() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'beneficioFiscal');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByBeneficioFiscalTexto({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'beneficioFiscalTexto',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'comisionBps');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByComisionTexto({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'comisionTexto',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByFuenteUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fuenteUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByLiquidez({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'liquidez', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByMinimoTexto({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'minimoTexto', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByNombre({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nombre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct> distinctByNota({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nota', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct> distinctByPais({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pais', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByProveedores({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'proveedores', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByRetornoMaxBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'retornoMaxBps');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByRetornoMinBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'retornoMinBps');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByRetornoTexto({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'retornoTexto', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctByRiesgo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'riesgo');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct>
  distinctBySupervisor({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'supervisor', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RetirementProduct, RetirementProduct, QDistinct> distinctByTipo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tipo', caseSensitive: caseSensitive);
    });
  }
}

extension RetirementProductQueryProperty
    on QueryBuilder<RetirementProduct, RetirementProduct, QQueryProperty> {
  QueryBuilder<RetirementProduct, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<RetirementProduct, bool, QQueryOperations> activoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activo');
    });
  }

  QueryBuilder<RetirementProduct, DateTime, QQueryOperations>
  actualizadoElProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actualizadoEl');
    });
  }

  QueryBuilder<RetirementProduct, bool, QQueryOperations>
  beneficioFiscalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'beneficioFiscal');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations>
  beneficioFiscalTextoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'beneficioFiscalTexto');
    });
  }

  QueryBuilder<RetirementProduct, int?, QQueryOperations>
  comisionBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comisionBps');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations>
  comisionTextoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comisionTexto');
    });
  }

  QueryBuilder<RetirementProduct, String?, QQueryOperations>
  fuenteUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fuenteUrl');
    });
  }

  QueryBuilder<RetirementProduct, RetirementLiquidity, QQueryOperations>
  liquidezProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'liquidez');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations>
  minimoTextoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'minimoTexto');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations> nombreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nombre');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations> notaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nota');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations> paisProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pais');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations>
  proveedoresProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'proveedores');
    });
  }

  QueryBuilder<RetirementProduct, int, QQueryOperations>
  retornoMaxBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'retornoMaxBps');
    });
  }

  QueryBuilder<RetirementProduct, int, QQueryOperations>
  retornoMinBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'retornoMinBps');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations>
  retornoTextoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'retornoTexto');
    });
  }

  QueryBuilder<RetirementProduct, int, QQueryOperations> riesgoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'riesgo');
    });
  }

  QueryBuilder<RetirementProduct, String, QQueryOperations>
  supervisorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'supervisor');
    });
  }

  QueryBuilder<RetirementProduct, RetirementProductType, QQueryOperations>
  tipoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tipo');
    });
  }
}
