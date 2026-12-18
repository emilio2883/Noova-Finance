// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_collateral.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetLoanCollateralCollection on Isar {
  IsarCollection<LoanCollateral> get loanCollaterals => this.collection();
}

const LoanCollateralSchema = CollectionSchema(
  name: r'LoanCollateral',
  id: 8549013436189859427,
  properties: {
    r'abonoInicialBps': PropertySchema(
      id: 0,
      name: r'abonoInicialBps',
      type: IsarType.long,
    ),
    r'anio': PropertySchema(id: 1, name: r'anio', type: IsarType.long),
    r'avaluoBancoBps': PropertySchema(
      id: 2,
      name: r'avaluoBancoBps',
      type: IsarType.long,
    ),
    r'comisionBancariaBps': PropertySchema(
      id: 3,
      name: r'comisionBancariaBps',
      type: IsarType.long,
    ),
    r'descripcion': PropertySchema(
      id: 4,
      name: r'descripcion',
      type: IsarType.string,
    ),
    r'descuentoPromotorBps': PropertySchema(
      id: 5,
      name: r'descuentoPromotorBps',
      type: IsarType.long,
    ),
    r'direccion': PropertySchema(
      id: 6,
      name: r'direccion',
      type: IsarType.string,
    ),
    r'fechaValoracion': PropertySchema(
      id: 7,
      name: r'fechaValoracion',
      type: IsarType.dateTime,
    ),
    r'fuenteValoracion': PropertySchema(
      id: 8,
      name: r'fuenteValoracion',
      type: IsarType.string,
      enumMap: _LoanCollateralfuenteValoracionEnumValueMap,
    ),
    r'gastosCierreBps': PropertySchema(
      id: 9,
      name: r'gastosCierreBps',
      type: IsarType.long,
    ),
    r'loanId': PropertySchema(id: 10, name: r'loanId', type: IsarType.long),
    r'marca': PropertySchema(id: 11, name: r'marca', type: IsarType.string),
    r'modelo': PropertySchema(id: 12, name: r'modelo', type: IsarType.string),
    r'otrosGastosBps': PropertySchema(
      id: 13,
      name: r'otrosGastosBps',
      type: IsarType.long,
    ),
    r'tipoGarantia': PropertySchema(
      id: 14,
      name: r'tipoGarantia',
      type: IsarType.string,
      enumMap: _LoanCollateraltipoGarantiaEnumValueMap,
    ),
    r'valorCompraBps': PropertySchema(
      id: 15,
      name: r'valorCompraBps',
      type: IsarType.long,
    ),
    r'valorMercadoActualBps': PropertySchema(
      id: 16,
      name: r'valorMercadoActualBps',
      type: IsarType.long,
    ),
    r'vin': PropertySchema(id: 17, name: r'vin', type: IsarType.string),
    r'voucherBps': PropertySchema(
      id: 18,
      name: r'voucherBps',
      type: IsarType.long,
    ),
  },

  estimateSize: _loanCollateralEstimateSize,
  serialize: _loanCollateralSerialize,
  deserialize: _loanCollateralDeserialize,
  deserializeProp: _loanCollateralDeserializeProp,
  idName: r'id',
  indexes: {
    r'loanId': IndexSchema(
      id: -2433238998242736672,
      name: r'loanId',
      unique: true,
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

  getId: _loanCollateralGetId,
  getLinks: _loanCollateralGetLinks,
  attach: _loanCollateralAttach,
  version: '3.4.1',
);

int _loanCollateralEstimateSize(
  LoanCollateral object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.descripcion.length * 3;
  {
    final value = object.direccion;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.fuenteValoracion;
    if (value != null) {
      bytesCount += 3 + value.name.length * 3;
    }
  }
  {
    final value = object.marca;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.modelo;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.tipoGarantia.name.length * 3;
  {
    final value = object.vin;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _loanCollateralSerialize(
  LoanCollateral object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.abonoInicialBps);
  writer.writeLong(offsets[1], object.anio);
  writer.writeLong(offsets[2], object.avaluoBancoBps);
  writer.writeLong(offsets[3], object.comisionBancariaBps);
  writer.writeString(offsets[4], object.descripcion);
  writer.writeLong(offsets[5], object.descuentoPromotorBps);
  writer.writeString(offsets[6], object.direccion);
  writer.writeDateTime(offsets[7], object.fechaValoracion);
  writer.writeString(offsets[8], object.fuenteValoracion?.name);
  writer.writeLong(offsets[9], object.gastosCierreBps);
  writer.writeLong(offsets[10], object.loanId);
  writer.writeString(offsets[11], object.marca);
  writer.writeString(offsets[12], object.modelo);
  writer.writeLong(offsets[13], object.otrosGastosBps);
  writer.writeString(offsets[14], object.tipoGarantia.name);
  writer.writeLong(offsets[15], object.valorCompraBps);
  writer.writeLong(offsets[16], object.valorMercadoActualBps);
  writer.writeString(offsets[17], object.vin);
  writer.writeLong(offsets[18], object.voucherBps);
}

LoanCollateral _loanCollateralDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = LoanCollateral(
    abonoInicialBps: reader.readLongOrNull(offsets[0]),
    anio: reader.readLongOrNull(offsets[1]),
    avaluoBancoBps: reader.readLongOrNull(offsets[2]),
    comisionBancariaBps: reader.readLongOrNull(offsets[3]),
    descripcion: reader.readStringOrNull(offsets[4]) ?? '',
    descuentoPromotorBps: reader.readLongOrNull(offsets[5]),
    direccion: reader.readStringOrNull(offsets[6]),
    fechaValoracion: reader.readDateTimeOrNull(offsets[7]),
    fuenteValoracion:
        _LoanCollateralfuenteValoracionValueEnumMap[reader.readStringOrNull(
          offsets[8],
        )],
    gastosCierreBps: reader.readLongOrNull(offsets[9]),
    loanId: reader.readLongOrNull(offsets[10]) ?? 0,
    marca: reader.readStringOrNull(offsets[11]),
    modelo: reader.readStringOrNull(offsets[12]),
    otrosGastosBps: reader.readLongOrNull(offsets[13]),
    tipoGarantia:
        _LoanCollateraltipoGarantiaValueEnumMap[reader.readStringOrNull(
          offsets[14],
        )] ??
        CollateralType.otro,
    valorCompraBps: reader.readLongOrNull(offsets[15]) ?? 0,
    valorMercadoActualBps: reader.readLongOrNull(offsets[16]) ?? 0,
    vin: reader.readStringOrNull(offsets[17]),
    voucherBps: reader.readLongOrNull(offsets[18]),
  );
  object.id = id;
  return object;
}

P _loanCollateralDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readLongOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 5:
      return (reader.readLongOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 8:
      return (_LoanCollateralfuenteValoracionValueEnumMap[reader
              .readStringOrNull(offset)])
          as P;
    case 9:
      return (reader.readLongOrNull(offset)) as P;
    case 10:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readStringOrNull(offset)) as P;
    case 13:
      return (reader.readLongOrNull(offset)) as P;
    case 14:
      return (_LoanCollateraltipoGarantiaValueEnumMap[reader.readStringOrNull(
                offset,
              )] ??
              CollateralType.otro)
          as P;
    case 15:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 16:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 17:
      return (reader.readStringOrNull(offset)) as P;
    case 18:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _LoanCollateralfuenteValoracionEnumValueMap = {
  r'avaluoBanco': r'avaluoBanco',
  r'mercado': r'mercado',
  r'portal': r'portal',
  r'tasacion': r'tasacion',
  r'propio': r'propio',
};
const _LoanCollateralfuenteValoracionValueEnumMap = {
  r'avaluoBanco': ValuationSource.avaluoBanco,
  r'mercado': ValuationSource.mercado,
  r'portal': ValuationSource.portal,
  r'tasacion': ValuationSource.tasacion,
  r'propio': ValuationSource.propio,
};
const _LoanCollateraltipoGarantiaEnumValueMap = {
  r'inmueble': r'inmueble',
  r'vehiculo': r'vehiculo',
  r'otro': r'otro',
};
const _LoanCollateraltipoGarantiaValueEnumMap = {
  r'inmueble': CollateralType.inmueble,
  r'vehiculo': CollateralType.vehiculo,
  r'otro': CollateralType.otro,
};

Id _loanCollateralGetId(LoanCollateral object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _loanCollateralGetLinks(LoanCollateral object) {
  return [];
}

void _loanCollateralAttach(
  IsarCollection<dynamic> col,
  Id id,
  LoanCollateral object,
) {
  object.id = id;
}

extension LoanCollateralByIndex on IsarCollection<LoanCollateral> {
  Future<LoanCollateral?> getByLoanId(int loanId) {
    return getByIndex(r'loanId', [loanId]);
  }

  LoanCollateral? getByLoanIdSync(int loanId) {
    return getByIndexSync(r'loanId', [loanId]);
  }

  Future<bool> deleteByLoanId(int loanId) {
    return deleteByIndex(r'loanId', [loanId]);
  }

  bool deleteByLoanIdSync(int loanId) {
    return deleteByIndexSync(r'loanId', [loanId]);
  }

  Future<List<LoanCollateral?>> getAllByLoanId(List<int> loanIdValues) {
    final values = loanIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'loanId', values);
  }

  List<LoanCollateral?> getAllByLoanIdSync(List<int> loanIdValues) {
    final values = loanIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'loanId', values);
  }

  Future<int> deleteAllByLoanId(List<int> loanIdValues) {
    final values = loanIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'loanId', values);
  }

  int deleteAllByLoanIdSync(List<int> loanIdValues) {
    final values = loanIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'loanId', values);
  }

  Future<Id> putByLoanId(LoanCollateral object) {
    return putByIndex(r'loanId', object);
  }

  Id putByLoanIdSync(LoanCollateral object, {bool saveLinks = true}) {
    return putByIndexSync(r'loanId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByLoanId(List<LoanCollateral> objects) {
    return putAllByIndex(r'loanId', objects);
  }

  List<Id> putAllByLoanIdSync(
    List<LoanCollateral> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'loanId', objects, saveLinks: saveLinks);
  }
}

extension LoanCollateralQueryWhereSort
    on QueryBuilder<LoanCollateral, LoanCollateral, QWhere> {
  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhere> anyLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'loanId'),
      );
    });
  }
}

extension LoanCollateralQueryWhere
    on QueryBuilder<LoanCollateral, LoanCollateral, QWhereClause> {
  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause> idBetween(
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause> loanIdEqualTo(
    int loanId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'loanId', value: [loanId]),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterWhereClause> loanIdBetween(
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

extension LoanCollateralQueryFilter
    on QueryBuilder<LoanCollateral, LoanCollateral, QFilterCondition> {
  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  abonoInicialBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'abonoInicialBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  abonoInicialBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'abonoInicialBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  abonoInicialBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'abonoInicialBps', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  abonoInicialBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'abonoInicialBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  abonoInicialBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'abonoInicialBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  abonoInicialBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'abonoInicialBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  anioIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'anio'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  anioIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'anio'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  anioEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'anio', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  anioGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'anio',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  anioLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'anio',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  anioBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'anio',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  avaluoBancoBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'avaluoBancoBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  avaluoBancoBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'avaluoBancoBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  avaluoBancoBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'avaluoBancoBps', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  avaluoBancoBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'avaluoBancoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  avaluoBancoBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'avaluoBancoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  avaluoBancoBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'avaluoBancoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  comisionBancariaBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'comisionBancariaBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  comisionBancariaBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'comisionBancariaBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  comisionBancariaBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'comisionBancariaBps', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  comisionBancariaBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'comisionBancariaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  comisionBancariaBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'comisionBancariaBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  comisionBancariaBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'comisionBancariaBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'descripcion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'descripcion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'descripcion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'descripcion',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'descripcion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'descripcion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'descripcion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'descripcion',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'descripcion', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descripcionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'descripcion', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descuentoPromotorBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'descuentoPromotorBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descuentoPromotorBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'descuentoPromotorBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descuentoPromotorBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'descuentoPromotorBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descuentoPromotorBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'descuentoPromotorBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descuentoPromotorBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'descuentoPromotorBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  descuentoPromotorBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'descuentoPromotorBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'direccion'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'direccion'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'direccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'direccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'direccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'direccion',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'direccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'direccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'direccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'direccion',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'direccion', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  direccionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'direccion', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fechaValoracionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fechaValoracion'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fechaValoracionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fechaValoracion'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fechaValoracionEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaValoracion', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fechaValoracionGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaValoracion',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fechaValoracionLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaValoracion',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fechaValoracionBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaValoracion',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fuenteValoracion'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fuenteValoracion'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionEqualTo(ValuationSource? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'fuenteValoracion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionGreaterThan(
    ValuationSource? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fuenteValoracion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionLessThan(
    ValuationSource? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fuenteValoracion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionBetween(
    ValuationSource? lower,
    ValuationSource? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fuenteValoracion',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'fuenteValoracion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'fuenteValoracion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'fuenteValoracion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'fuenteValoracion',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fuenteValoracion', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  fuenteValoracionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'fuenteValoracion', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  gastosCierreBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'gastosCierreBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  gastosCierreBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'gastosCierreBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  gastosCierreBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'gastosCierreBps', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  gastosCierreBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'gastosCierreBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  gastosCierreBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'gastosCierreBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  gastosCierreBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'gastosCierreBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition> idBetween(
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  loanIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'loanId', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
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

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'marca'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'marca'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'marca',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'marca',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'marca',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'marca',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'marca',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'marca',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'marca',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'marca',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'marca', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  marcaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'marca', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'modelo'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'modelo'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'modelo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'modelo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'modelo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'modelo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'modelo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'modelo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'modelo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'modelo',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'modelo', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  modeloIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'modelo', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  otrosGastosBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'otrosGastosBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  otrosGastosBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'otrosGastosBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  otrosGastosBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'otrosGastosBps', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  otrosGastosBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'otrosGastosBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  otrosGastosBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'otrosGastosBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  otrosGastosBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'otrosGastosBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaEqualTo(CollateralType value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'tipoGarantia',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaGreaterThan(
    CollateralType value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'tipoGarantia',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaLessThan(
    CollateralType value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'tipoGarantia',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaBetween(
    CollateralType lower,
    CollateralType upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tipoGarantia',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'tipoGarantia',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'tipoGarantia',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'tipoGarantia',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'tipoGarantia',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tipoGarantia', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  tipoGarantiaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'tipoGarantia', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorCompraBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'valorCompraBps', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorCompraBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'valorCompraBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorCompraBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'valorCompraBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorCompraBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'valorCompraBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorMercadoActualBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'valorMercadoActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorMercadoActualBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'valorMercadoActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorMercadoActualBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'valorMercadoActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  valorMercadoActualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'valorMercadoActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'vin'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'vin'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'vin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'vin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'vin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'vin',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'vin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'vin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'vin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'vin',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'vin', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  vinIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'vin', value: ''),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  voucherBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'voucherBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  voucherBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'voucherBps'),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  voucherBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'voucherBps', value: value),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  voucherBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'voucherBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  voucherBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'voucherBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterFilterCondition>
  voucherBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'voucherBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension LoanCollateralQueryObject
    on QueryBuilder<LoanCollateral, LoanCollateral, QFilterCondition> {}

extension LoanCollateralQueryLinks
    on QueryBuilder<LoanCollateral, LoanCollateral, QFilterCondition> {}

extension LoanCollateralQuerySortBy
    on QueryBuilder<LoanCollateral, LoanCollateral, QSortBy> {
  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByAbonoInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoInicialBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByAbonoInicialBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoInicialBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByAnio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anio', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByAnioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anio', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByAvaluoBancoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avaluoBancoBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByAvaluoBancoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avaluoBancoBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByComisionBancariaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBancariaBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByComisionBancariaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBancariaBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByDescripcion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descripcion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByDescripcionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descripcion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByDescuentoPromotorBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descuentoPromotorBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByDescuentoPromotorBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descuentoPromotorBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByDireccion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'direccion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByDireccionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'direccion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByFechaValoracion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaValoracion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByFechaValoracionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaValoracion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByFuenteValoracion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteValoracion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByFuenteValoracionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteValoracion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByGastosCierreBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gastosCierreBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByGastosCierreBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gastosCierreBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByMarca() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marca', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByMarcaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marca', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByModelo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByModeloDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByOtrosGastosBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'otrosGastosBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByOtrosGastosBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'otrosGastosBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByTipoGarantia() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoGarantia', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByTipoGarantiaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoGarantia', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByValorCompraBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorCompraBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByValorCompraBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorCompraBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByValorMercadoActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorMercadoActualBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByValorMercadoActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorMercadoActualBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByVin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vin', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> sortByVinDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vin', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByVoucherBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voucherBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  sortByVoucherBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voucherBps', Sort.desc);
    });
  }
}

extension LoanCollateralQuerySortThenBy
    on QueryBuilder<LoanCollateral, LoanCollateral, QSortThenBy> {
  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByAbonoInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoInicialBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByAbonoInicialBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'abonoInicialBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByAnio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anio', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByAnioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anio', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByAvaluoBancoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avaluoBancoBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByAvaluoBancoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avaluoBancoBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByComisionBancariaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBancariaBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByComisionBancariaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBancariaBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByDescripcion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descripcion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByDescripcionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descripcion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByDescuentoPromotorBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descuentoPromotorBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByDescuentoPromotorBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'descuentoPromotorBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByDireccion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'direccion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByDireccionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'direccion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByFechaValoracion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaValoracion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByFechaValoracionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaValoracion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByFuenteValoracion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteValoracion', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByFuenteValoracionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuenteValoracion', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByGastosCierreBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gastosCierreBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByGastosCierreBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gastosCierreBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByMarca() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marca', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByMarcaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marca', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByModelo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByModeloDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modelo', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByOtrosGastosBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'otrosGastosBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByOtrosGastosBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'otrosGastosBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByTipoGarantia() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoGarantia', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByTipoGarantiaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipoGarantia', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByValorCompraBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorCompraBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByValorCompraBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorCompraBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByValorMercadoActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorMercadoActualBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByValorMercadoActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorMercadoActualBps', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByVin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vin', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy> thenByVinDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vin', Sort.desc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByVoucherBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voucherBps', Sort.asc);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QAfterSortBy>
  thenByVoucherBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'voucherBps', Sort.desc);
    });
  }
}

extension LoanCollateralQueryWhereDistinct
    on QueryBuilder<LoanCollateral, LoanCollateral, QDistinct> {
  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByAbonoInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'abonoInicialBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct> distinctByAnio() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'anio');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByAvaluoBancoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avaluoBancoBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByComisionBancariaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'comisionBancariaBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByDescripcion({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'descripcion', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByDescuentoPromotorBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'descuentoPromotorBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct> distinctByDireccion({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'direccion', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByFechaValoracion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaValoracion');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByFuenteValoracion({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'fuenteValoracion',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByGastosCierreBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'gastosCierreBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct> distinctByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'loanId');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct> distinctByMarca({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'marca', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct> distinctByModelo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'modelo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByOtrosGastosBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'otrosGastosBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByTipoGarantia({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tipoGarantia', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByValorCompraBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorCompraBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByValorMercadoActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorMercadoActualBps');
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct> distinctByVin({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'vin', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanCollateral, LoanCollateral, QDistinct>
  distinctByVoucherBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'voucherBps');
    });
  }
}

extension LoanCollateralQueryProperty
    on QueryBuilder<LoanCollateral, LoanCollateral, QQueryProperty> {
  QueryBuilder<LoanCollateral, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations>
  abonoInicialBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'abonoInicialBps');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations> anioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'anio');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations>
  avaluoBancoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avaluoBancoBps');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations>
  comisionBancariaBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comisionBancariaBps');
    });
  }

  QueryBuilder<LoanCollateral, String, QQueryOperations> descripcionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'descripcion');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations>
  descuentoPromotorBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'descuentoPromotorBps');
    });
  }

  QueryBuilder<LoanCollateral, String?, QQueryOperations> direccionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'direccion');
    });
  }

  QueryBuilder<LoanCollateral, DateTime?, QQueryOperations>
  fechaValoracionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaValoracion');
    });
  }

  QueryBuilder<LoanCollateral, ValuationSource?, QQueryOperations>
  fuenteValoracionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fuenteValoracion');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations>
  gastosCierreBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'gastosCierreBps');
    });
  }

  QueryBuilder<LoanCollateral, int, QQueryOperations> loanIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'loanId');
    });
  }

  QueryBuilder<LoanCollateral, String?, QQueryOperations> marcaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'marca');
    });
  }

  QueryBuilder<LoanCollateral, String?, QQueryOperations> modeloProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'modelo');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations>
  otrosGastosBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'otrosGastosBps');
    });
  }

  QueryBuilder<LoanCollateral, CollateralType, QQueryOperations>
  tipoGarantiaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tipoGarantia');
    });
  }

  QueryBuilder<LoanCollateral, int, QQueryOperations> valorCompraBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorCompraBps');
    });
  }

  QueryBuilder<LoanCollateral, int, QQueryOperations>
  valorMercadoActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorMercadoActualBps');
    });
  }

  QueryBuilder<LoanCollateral, String?, QQueryOperations> vinProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'vin');
    });
  }

  QueryBuilder<LoanCollateral, int?, QQueryOperations> voucherBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'voucherBps');
    });
  }
}
