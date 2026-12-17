// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetLoanCollection on Isar {
  IsarCollection<Loan> get loans => this.collection();
}

const LoanSchema = CollectionSchema(
  name: r'Loan',
  id: 3165146227223573679,
  properties: {
    r'ajusteInicialBps': PropertySchema(
      id: 0,
      name: r'ajusteInicialBps',
      type: IsarType.long,
    ),
    r'banco': PropertySchema(id: 1, name: r'banco', type: IsarType.string),
    r'baseAnual': PropertySchema(
      id: 2,
      name: r'baseAnual',
      type: IsarType.long,
    ),
    r'comisionActualBps': PropertySchema(
      id: 3,
      name: r'comisionActualBps',
      type: IsarType.long,
    ),
    r'convencion': PropertySchema(
      id: 4,
      name: r'convencion',
      type: IsarType.string,
      enumMap: _LoanconvencionEnumValueMap,
    ),
    r'createdAt': PropertySchema(
      id: 5,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'cuotaActualBps': PropertySchema(
      id: 6,
      name: r'cuotaActualBps',
      type: IsarType.long,
    ),
    r'diaPago': PropertySchema(id: 7, name: r'diaPago', type: IsarType.long),
    r'estado': PropertySchema(
      id: 8,
      name: r'estado',
      type: IsarType.string,
      enumMap: _LoanestadoEnumValueMap,
    ),
    r'fechaCorte': PropertySchema(
      id: 9,
      name: r'fechaCorte',
      type: IsarType.dateTime,
    ),
    r'fechaCulminacion': PropertySchema(
      id: 10,
      name: r'fechaCulminacion',
      type: IsarType.dateTime,
    ),
    r'fechaEmision': PropertySchema(
      id: 11,
      name: r'fechaEmision',
      type: IsarType.dateTime,
    ),
    r'fechaPrimerPago': PropertySchema(
      id: 12,
      name: r'fechaPrimerPago',
      type: IsarType.dateTime,
    ),
    r'fechaProximoPago': PropertySchema(
      id: 13,
      name: r'fechaProximoPago',
      type: IsarType.dateTime,
    ),
    r'fechaVencimiento': PropertySchema(
      id: 14,
      name: r'fechaVencimiento',
      type: IsarType.dateTime,
    ),
    r'feciActualBps': PropertySchema(
      id: 15,
      name: r'feciActualBps',
      type: IsarType.long,
    ),
    r'feciBps': PropertySchema(id: 16, name: r'feciBps', type: IsarType.long),
    r'loanStatus': PropertySchema(
      id: 17,
      name: r'loanStatus',
      type: IsarType.string,
      enumMap: _LoanloanStatusEnumValueMap,
    ),
    r'modo': PropertySchema(
      id: 18,
      name: r'modo',
      type: IsarType.string,
      enumMap: _LoanmodoEnumValueMap,
    ),
    r'modoInicio': PropertySchema(
      id: 19,
      name: r'modoInicio',
      type: IsarType.string,
      enumMap: _LoanmodoInicioEnumValueMap,
    ),
    r'moneda': PropertySchema(id: 20, name: r'moneda', type: IsarType.string),
    r'montoOriginalBps': PropertySchema(
      id: 21,
      name: r'montoOriginalBps',
      type: IsarType.long,
    ),
    r'nombre': PropertySchema(id: 22, name: r'nombre', type: IsarType.string),
    r'notas': PropertySchema(id: 23, name: r'notas', type: IsarType.string),
    r'plazoRestanteMeses': PropertySchema(
      id: 24,
      name: r'plazoRestanteMeses',
      type: IsarType.long,
    ),
    r'principalBps': PropertySchema(
      id: 25,
      name: r'principalBps',
      type: IsarType.long,
    ),
    r'proposito': PropertySchema(
      id: 26,
      name: r'proposito',
      type: IsarType.string,
      enumMap: _LoanpropositoEnumValueMap,
    ),
    r'saldoActualBps': PropertySchema(
      id: 27,
      name: r'saldoActualBps',
      type: IsarType.long,
    ),
    r'saldoBancoBps': PropertySchema(
      id: 28,
      name: r'saldoBancoBps',
      type: IsarType.long,
    ),
    r'saldoBancoFecha': PropertySchema(
      id: 29,
      name: r'saldoBancoFecha',
      type: IsarType.dateTime,
    ),
    r'saldoInicialBps': PropertySchema(
      id: 30,
      name: r'saldoInicialBps',
      type: IsarType.long,
    ),
    r'seguroActualBps': PropertySchema(
      id: 31,
      name: r'seguroActualBps',
      type: IsarType.long,
    ),
    r'tasaActualBps': PropertySchema(
      id: 32,
      name: r'tasaActualBps',
      type: IsarType.long,
    ),
    r'tasaOriginalBps': PropertySchema(
      id: 33,
      name: r'tasaOriginalBps',
      type: IsarType.long,
    ),
    r'tipo': PropertySchema(
      id: 34,
      name: r'tipo',
      type: IsarType.string,
      enumMap: _LoantipoEnumValueMap,
    ),
  },

  estimateSize: _loanEstimateSize,
  serialize: _loanSerialize,
  deserialize: _loanDeserialize,
  deserializeProp: _loanDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _loanGetId,
  getLinks: _loanGetLinks,
  attach: _loanAttach,
  version: '3.4.1',
);

int _loanEstimateSize(
  Loan object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.banco;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.convencion.name.length * 3;
  bytesCount += 3 + object.estado.name.length * 3;
  bytesCount += 3 + object.loanStatus.name.length * 3;
  bytesCount += 3 + object.modo.name.length * 3;
  bytesCount += 3 + object.modoInicio.name.length * 3;
  bytesCount += 3 + object.moneda.length * 3;
  bytesCount += 3 + object.nombre.length * 3;
  {
    final value = object.notas;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.proposito;
    if (value != null) {
      bytesCount += 3 + value.name.length * 3;
    }
  }
  bytesCount += 3 + object.tipo.name.length * 3;
  return bytesCount;
}

void _loanSerialize(
  Loan object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.ajusteInicialBps);
  writer.writeString(offsets[1], object.banco);
  writer.writeLong(offsets[2], object.baseAnual);
  writer.writeLong(offsets[3], object.comisionActualBps);
  writer.writeString(offsets[4], object.convencion.name);
  writer.writeDateTime(offsets[5], object.createdAt);
  writer.writeLong(offsets[6], object.cuotaActualBps);
  writer.writeLong(offsets[7], object.diaPago);
  writer.writeString(offsets[8], object.estado.name);
  writer.writeDateTime(offsets[9], object.fechaCorte);
  writer.writeDateTime(offsets[10], object.fechaCulminacion);
  writer.writeDateTime(offsets[11], object.fechaEmision);
  writer.writeDateTime(offsets[12], object.fechaPrimerPago);
  writer.writeDateTime(offsets[13], object.fechaProximoPago);
  writer.writeDateTime(offsets[14], object.fechaVencimiento);
  writer.writeLong(offsets[15], object.feciActualBps);
  writer.writeLong(offsets[16], object.feciBps);
  writer.writeString(offsets[17], object.loanStatus.name);
  writer.writeString(offsets[18], object.modo.name);
  writer.writeString(offsets[19], object.modoInicio.name);
  writer.writeString(offsets[20], object.moneda);
  writer.writeLong(offsets[21], object.montoOriginalBps);
  writer.writeString(offsets[22], object.nombre);
  writer.writeString(offsets[23], object.notas);
  writer.writeLong(offsets[24], object.plazoRestanteMeses);
  writer.writeLong(offsets[25], object.principalBps);
  writer.writeString(offsets[26], object.proposito?.name);
  writer.writeLong(offsets[27], object.saldoActualBps);
  writer.writeLong(offsets[28], object.saldoBancoBps);
  writer.writeDateTime(offsets[29], object.saldoBancoFecha);
  writer.writeLong(offsets[30], object.saldoInicialBps);
  writer.writeLong(offsets[31], object.seguroActualBps);
  writer.writeLong(offsets[32], object.tasaActualBps);
  writer.writeLong(offsets[33], object.tasaOriginalBps);
  writer.writeString(offsets[34], object.tipo.name);
}

Loan _loanDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Loan(
    ajusteInicialBps: reader.readLongOrNull(offsets[0]) ?? 0,
    banco: reader.readStringOrNull(offsets[1]),
    baseAnual: reader.readLongOrNull(offsets[2]) ?? 360,
    comisionActualBps: reader.readLongOrNull(offsets[3]) ?? 0,
    convencion:
        _LoanconvencionValueEnumMap[reader.readStringOrNull(offsets[4])] ??
        Convencion.conv30360,
    cuotaActualBps: reader.readLongOrNull(offsets[6]) ?? 0,
    diaPago: reader.readLongOrNull(offsets[7]) ?? 1,
    estado:
        _LoanestadoValueEnumMap[reader.readStringOrNull(offsets[8])] ??
        EstadoPrestamo.activo,
    fechaCorte: reader.readDateTimeOrNull(offsets[9]),
    fechaCulminacion: reader.readDateTimeOrNull(offsets[10]),
    fechaPrimerPago: reader.readDateTimeOrNull(offsets[12]),
    fechaProximoPago: reader.readDateTimeOrNull(offsets[13]),
    fechaVencimiento: reader.readDateTimeOrNull(offsets[14]),
    feciActualBps: reader.readLongOrNull(offsets[15]) ?? 0,
    feciBps: reader.readLongOrNull(offsets[16]) ?? 0,
    loanStatus:
        _LoanloanStatusValueEnumMap[reader.readStringOrNull(offsets[17])] ??
        LoanStatus.activo,
    modo:
        _LoanmodoValueEnumMap[reader.readStringOrNull(offsets[18])] ??
        ModoPrestamo.calc,
    modoInicio:
        _LoanmodoInicioValueEnumMap[reader.readStringOrNull(offsets[19])] ??
        LoanStartMode.originacion,
    moneda: reader.readStringOrNull(offsets[20]) ?? 'USD',
    montoOriginalBps: reader.readLongOrNull(offsets[21]),
    nombre: reader.readStringOrNull(offsets[22]) ?? '',
    notas: reader.readStringOrNull(offsets[23]),
    plazoRestanteMeses: reader.readLongOrNull(offsets[24]),
    principalBps: reader.readLongOrNull(offsets[25]) ?? 0,
    proposito: _LoanpropositoValueEnumMap[reader.readStringOrNull(offsets[26])],
    saldoActualBps: reader.readLongOrNull(offsets[27]),
    saldoBancoBps: reader.readLongOrNull(offsets[28]),
    saldoBancoFecha: reader.readDateTimeOrNull(offsets[29]),
    saldoInicialBps: reader.readLongOrNull(offsets[30]),
    seguroActualBps: reader.readLongOrNull(offsets[31]) ?? 0,
    tasaActualBps: reader.readLongOrNull(offsets[32]) ?? 0,
    tasaOriginalBps: reader.readLongOrNull(offsets[33]),
    tipo:
        _LoantipoValueEnumMap[reader.readStringOrNull(offsets[34])] ??
        LoanType.otro,
  );
  object.createdAt = reader.readDateTime(offsets[5]);
  object.fechaEmision = reader.readDateTime(offsets[11]);
  object.id = id;
  return object;
}

P _loanDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset) ?? 360) as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 4:
      return (_LoanconvencionValueEnumMap[reader.readStringOrNull(offset)] ??
              Convencion.conv30360)
          as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 7:
      return (reader.readLongOrNull(offset) ?? 1) as P;
    case 8:
      return (_LoanestadoValueEnumMap[reader.readStringOrNull(offset)] ??
              EstadoPrestamo.activo)
          as P;
    case 9:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 10:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 11:
      return (reader.readDateTime(offset)) as P;
    case 12:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 13:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 14:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 15:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 16:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 17:
      return (_LoanloanStatusValueEnumMap[reader.readStringOrNull(offset)] ??
              LoanStatus.activo)
          as P;
    case 18:
      return (_LoanmodoValueEnumMap[reader.readStringOrNull(offset)] ??
              ModoPrestamo.calc)
          as P;
    case 19:
      return (_LoanmodoInicioValueEnumMap[reader.readStringOrNull(offset)] ??
              LoanStartMode.originacion)
          as P;
    case 20:
      return (reader.readStringOrNull(offset) ?? 'USD') as P;
    case 21:
      return (reader.readLongOrNull(offset)) as P;
    case 22:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 23:
      return (reader.readStringOrNull(offset)) as P;
    case 24:
      return (reader.readLongOrNull(offset)) as P;
    case 25:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 26:
      return (_LoanpropositoValueEnumMap[reader.readStringOrNull(offset)]) as P;
    case 27:
      return (reader.readLongOrNull(offset)) as P;
    case 28:
      return (reader.readLongOrNull(offset)) as P;
    case 29:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 30:
      return (reader.readLongOrNull(offset)) as P;
    case 31:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 32:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 33:
      return (reader.readLongOrNull(offset)) as P;
    case 34:
      return (_LoantipoValueEnumMap[reader.readStringOrNull(offset)] ??
              LoanType.otro)
          as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _LoanconvencionEnumValueMap = {
  r'conv30360': r'conv30360',
  r'actual360': r'actual360',
  r'actual365': r'actual365',
};
const _LoanconvencionValueEnumMap = {
  r'conv30360': Convencion.conv30360,
  r'actual360': Convencion.actual360,
  r'actual365': Convencion.actual365,
};
const _LoanestadoEnumValueMap = {
  r'activo': r'activo',
  r'liquidado': r'liquidado',
};
const _LoanestadoValueEnumMap = {
  r'activo': EstadoPrestamo.activo,
  r'liquidado': EstadoPrestamo.liquidado,
};
const _LoanloanStatusEnumValueMap = {
  r'activo': r'activo',
  r'liquidado': r'liquidado',
};
const _LoanloanStatusValueEnumMap = {
  r'activo': LoanStatus.activo,
  r'liquidado': LoanStatus.liquidado,
};
const _LoanmodoEnumValueMap = {r'real': r'real', r'calc': r'calc'};
const _LoanmodoValueEnumMap = {
  r'real': ModoPrestamo.real,
  r'calc': ModoPrestamo.calc,
};
const _LoanmodoInicioEnumValueMap = {
  r'originacion': r'originacion',
  r'saldoActual': r'saldoActual',
};
const _LoanmodoInicioValueEnumMap = {
  r'originacion': LoanStartMode.originacion,
  r'saldoActual': LoanStartMode.saldoActual,
};
const _LoanpropositoEnumValueMap = {
  r'compraVivienda': r'compraVivienda',
  r'construccion': r'construccion',
  r'remodelacion': r'remodelacion',
  r'trasladoHipoteca': r'trasladoHipoteca',
  r'consolidacionDeuda': r'consolidacionDeuda',
  r'compraVehiculo': r'compraVehiculo',
  r'capitalTrabajo': r'capitalTrabajo',
  r'otro': r'otro',
};
const _LoanpropositoValueEnumMap = {
  r'compraVivienda': LoanPurpose.compraVivienda,
  r'construccion': LoanPurpose.construccion,
  r'remodelacion': LoanPurpose.remodelacion,
  r'trasladoHipoteca': LoanPurpose.trasladoHipoteca,
  r'consolidacionDeuda': LoanPurpose.consolidacionDeuda,
  r'compraVehiculo': LoanPurpose.compraVehiculo,
  r'capitalTrabajo': LoanPurpose.capitalTrabajo,
  r'otro': LoanPurpose.otro,
};
const _LoantipoEnumValueMap = {
  r'hipotecarioVivienda': r'hipotecarioVivienda',
  r'hipotecarioInversion': r'hipotecarioInversion',
  r'autoNuevo': r'autoNuevo',
  r'autoUsado': r'autoUsado',
  r'personal': r'personal',
  r'lineaCredito': r'lineaCredito',
  r'educativo': r'educativo',
  r'comercial': r'comercial',
  r'leasing': r'leasing',
  r'otro': r'otro',
};
const _LoantipoValueEnumMap = {
  r'hipotecarioVivienda': LoanType.hipotecarioVivienda,
  r'hipotecarioInversion': LoanType.hipotecarioInversion,
  r'autoNuevo': LoanType.autoNuevo,
  r'autoUsado': LoanType.autoUsado,
  r'personal': LoanType.personal,
  r'lineaCredito': LoanType.lineaCredito,
  r'educativo': LoanType.educativo,
  r'comercial': LoanType.comercial,
  r'leasing': LoanType.leasing,
  r'otro': LoanType.otro,
};

Id _loanGetId(Loan object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _loanGetLinks(Loan object) {
  return [];
}

void _loanAttach(IsarCollection<dynamic> col, Id id, Loan object) {
  object.id = id;
}

extension LoanQueryWhereSort on QueryBuilder<Loan, Loan, QWhere> {
  QueryBuilder<Loan, Loan, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension LoanQueryWhere on QueryBuilder<Loan, Loan, QWhereClause> {
  QueryBuilder<Loan, Loan, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Loan, Loan, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Loan, Loan, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterWhereClause> idBetween(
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

extension LoanQueryFilter on QueryBuilder<Loan, Loan, QFilterCondition> {
  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ajusteInicialBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ajusteInicialBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ajusteInicialBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ajusteInicialBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'banco'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'banco'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'banco',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'banco',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'banco',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'banco',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'banco',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'banco',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'banco',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'banco',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'banco', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'banco', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'baseAnual', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'baseAnual',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'baseAnual',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'baseAnual',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> comisionActualBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'comisionActualBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> comisionActualBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'comisionActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> comisionActualBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'comisionActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> comisionActualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'comisionActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionEqualTo(
    Convencion value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'convencion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionGreaterThan(
    Convencion value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'convencion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionLessThan(
    Convencion value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'convencion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionBetween(
    Convencion lower,
    Convencion upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'convencion',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'convencion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'convencion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'convencion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'convencion',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'convencion', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'convencion', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtGreaterThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtLessThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtBetween(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> cuotaActualBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cuotaActualBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> cuotaActualBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cuotaActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> cuotaActualBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cuotaActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> cuotaActualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cuotaActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'diaPago', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'diaPago',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'diaPago',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'diaPago',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoEqualTo(
    EstadoPrestamo value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'estado',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoGreaterThan(
    EstadoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'estado',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoLessThan(
    EstadoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'estado',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoBetween(
    EstadoPrestamo lower,
    EstadoPrestamo upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'estado',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'estado',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'estado',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'estado',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'estado',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'estado', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'estado', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCorteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fechaCorte'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCorteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fechaCorte'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCorteEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaCorte', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCorteGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaCorte',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCorteLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaCorte',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCorteBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaCorte',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fechaCulminacion'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fechaCulminacion'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaCulminacion', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaCulminacion',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaCulminacion',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaCulminacion',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaEmision', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaEmision',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaEmision',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaEmision',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaPrimerPagoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fechaPrimerPago'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaPrimerPagoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fechaPrimerPago'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaPrimerPagoEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaPrimerPago', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaPrimerPagoGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaPrimerPago',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaPrimerPagoLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaPrimerPago',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaPrimerPagoBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaPrimerPago',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaProximoPagoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fechaProximoPago'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaProximoPagoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fechaProximoPago'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaProximoPagoEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaProximoPago', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaProximoPagoGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaProximoPago',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaProximoPagoLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaProximoPago',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaProximoPagoBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaProximoPago',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaVencimientoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'fechaVencimiento'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaVencimientoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'fechaVencimiento'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaVencimientoEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fechaVencimiento', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaVencimientoGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fechaVencimiento',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaVencimientoLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fechaVencimiento',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaVencimientoBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fechaVencimiento',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciActualBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'feciActualBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciActualBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'feciActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciActualBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'feciActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciActualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'feciActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'feciBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsLessThan(
    int value, {
    bool include = false,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsBetween(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusEqualTo(
    LoanStatus value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'loanStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusGreaterThan(
    LoanStatus value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'loanStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusLessThan(
    LoanStatus value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'loanStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusBetween(
    LoanStatus lower,
    LoanStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'loanStatus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'loanStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'loanStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'loanStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'loanStatus',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'loanStatus', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> loanStatusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'loanStatus', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoEqualTo(
    ModoPrestamo value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'modo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoGreaterThan(
    ModoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'modo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoLessThan(
    ModoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'modo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoBetween(
    ModoPrestamo lower,
    ModoPrestamo upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'modo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'modo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'modo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'modo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'modo',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'modo', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'modo', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioEqualTo(
    LoanStartMode value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'modoInicio',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioGreaterThan(
    LoanStartMode value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'modoInicio',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioLessThan(
    LoanStartMode value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'modoInicio',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioBetween(
    LoanStartMode lower,
    LoanStartMode upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'modoInicio',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'modoInicio',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'modoInicio',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'modoInicio',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'modoInicio',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'modoInicio', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoInicioIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'modoInicio', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'moneda',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'moneda',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'moneda',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'moneda',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'moneda',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'moneda',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'moneda',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'moneda',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'moneda', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'moneda', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> montoOriginalBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'montoOriginalBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> montoOriginalBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'montoOriginalBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> montoOriginalBpsEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'montoOriginalBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> montoOriginalBpsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'montoOriginalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> montoOriginalBpsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'montoOriginalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> montoOriginalBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'montoOriginalBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreEqualTo(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreGreaterThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreLessThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreBetween(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreEndsWith(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreContains(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreMatches(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'notas'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'notas'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasGreaterThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasLessThan(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasBetween(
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasContains(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'notas', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'notas', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> plazoRestanteMesesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'plazoRestanteMeses'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition>
  plazoRestanteMesesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'plazoRestanteMeses'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> plazoRestanteMesesEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'plazoRestanteMeses', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> plazoRestanteMesesGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'plazoRestanteMeses',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> plazoRestanteMesesLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'plazoRestanteMeses',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> plazoRestanteMesesBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'plazoRestanteMeses',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'principalBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'principalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'principalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'principalBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'proposito'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'proposito'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoEqualTo(
    LoanPurpose? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'proposito',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoGreaterThan(
    LoanPurpose? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'proposito',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoLessThan(
    LoanPurpose? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'proposito',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoBetween(
    LoanPurpose? lower,
    LoanPurpose? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'proposito',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'proposito',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'proposito',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'proposito',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'proposito',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'proposito', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> propositoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'proposito', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoActualBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'saldoActualBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoActualBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'saldoActualBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoActualBpsEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'saldoActualBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoActualBpsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'saldoActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoActualBpsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'saldoActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoActualBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'saldoActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'saldoBancoBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'saldoBancoBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'saldoBancoBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'saldoBancoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'saldoBancoBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'saldoBancoBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'saldoBancoFecha'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'saldoBancoFecha'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'saldoBancoFecha', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'saldoBancoFecha',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'saldoBancoFecha',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'saldoBancoFecha',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'saldoInicialBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'saldoInicialBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'saldoInicialBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'saldoInicialBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'saldoInicialBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'saldoInicialBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> seguroActualBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'seguroActualBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> seguroActualBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'seguroActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> seguroActualBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'seguroActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> seguroActualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'seguroActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaActualBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tasaActualBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaActualBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'tasaActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaActualBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'tasaActualBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaActualBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tasaActualBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaOriginalBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'tasaOriginalBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaOriginalBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'tasaOriginalBps'),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaOriginalBpsEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tasaOriginalBps', value: value),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaOriginalBpsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'tasaOriginalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaOriginalBpsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'tasaOriginalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tasaOriginalBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tasaOriginalBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoEqualTo(
    LoanType value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoGreaterThan(
    LoanType value, {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoLessThan(
    LoanType value, {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoBetween(
    LoanType lower,
    LoanType upper, {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoContains(
    String value, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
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

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tipo', value: ''),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> tipoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'tipo', value: ''),
      );
    });
  }
}

extension LoanQueryObject on QueryBuilder<Loan, Loan, QFilterCondition> {}

extension LoanQueryLinks on QueryBuilder<Loan, Loan, QFilterCondition> {}

extension LoanQuerySortBy on QueryBuilder<Loan, Loan, QSortBy> {
  QueryBuilder<Loan, Loan, QAfterSortBy> sortByAjusteInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ajusteInicialBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByAjusteInicialBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ajusteInicialBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByBanco() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'banco', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByBancoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'banco', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByBaseAnual() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'baseAnual', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByBaseAnualDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'baseAnual', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByComisionActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByComisionActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByConvencion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'convencion', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByConvencionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'convencion', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByCuotaActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByCuotaActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByDiaPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diaPago', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByDiaPagoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diaPago', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByEstado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByEstadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaCorte() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCorte', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaCorteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCorte', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaCulminacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCulminacion', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaCulminacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCulminacion', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaEmision() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaEmision', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaEmisionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaEmision', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaPrimerPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrimerPago', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaPrimerPagoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrimerPago', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaProximoPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaProximoPago', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaProximoPagoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaProximoPago', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaVencimiento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFechaVencimientoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFeciActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFeciActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByFeciBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByLoanStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanStatus', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByLoanStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanStatus', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByModo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modo', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByModoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modo', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByModoInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modoInicio', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByModoInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modoInicio', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByMoneda() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneda', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByMonedaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneda', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByMontoOriginalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montoOriginalBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByMontoOriginalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montoOriginalBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByNotas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByNotasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByPlazoRestanteMeses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'plazoRestanteMeses', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByPlazoRestanteMesesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'plazoRestanteMeses', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByPrincipalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'principalBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByPrincipalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'principalBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByProposito() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proposito', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByPropositoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proposito', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoBancoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoBancoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoBancoFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoFecha', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoBancoFechaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoFecha', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoInicialBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySaldoInicialBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoInicialBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySeguroActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortBySeguroActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByTasaActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByTasaActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByTasaOriginalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaOriginalBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByTasaOriginalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaOriginalBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByTipo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> sortByTipoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.desc);
    });
  }
}

extension LoanQuerySortThenBy on QueryBuilder<Loan, Loan, QSortThenBy> {
  QueryBuilder<Loan, Loan, QAfterSortBy> thenByAjusteInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ajusteInicialBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByAjusteInicialBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ajusteInicialBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByBanco() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'banco', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByBancoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'banco', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByBaseAnual() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'baseAnual', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByBaseAnualDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'baseAnual', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByComisionActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByComisionActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByConvencion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'convencion', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByConvencionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'convencion', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByCuotaActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByCuotaActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByDiaPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diaPago', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByDiaPagoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'diaPago', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByEstado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByEstadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estado', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaCorte() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCorte', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaCorteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCorte', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaCulminacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCulminacion', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaCulminacionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaCulminacion', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaEmision() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaEmision', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaEmisionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaEmision', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaPrimerPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrimerPago', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaPrimerPagoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaPrimerPago', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaProximoPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaProximoPago', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaProximoPagoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaProximoPago', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaVencimiento() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFechaVencimientoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fechaVencimiento', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFeciActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFeciActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByFeciBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByLoanStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanStatus', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByLoanStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanStatus', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByModo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modo', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByModoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modo', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByModoInicio() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modoInicio', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByModoInicioDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modoInicio', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByMoneda() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneda', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByMonedaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneda', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByMontoOriginalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montoOriginalBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByMontoOriginalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montoOriginalBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByNotas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByNotasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByPlazoRestanteMeses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'plazoRestanteMeses', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByPlazoRestanteMesesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'plazoRestanteMeses', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByPrincipalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'principalBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByPrincipalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'principalBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByProposito() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proposito', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByPropositoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'proposito', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoBancoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoBancoBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoBancoFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoFecha', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoBancoFechaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoBancoFecha', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoInicialBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySaldoInicialBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'saldoInicialBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySeguroActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenBySeguroActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByTasaActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaActualBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByTasaActualBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaActualBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByTasaOriginalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaOriginalBps', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByTasaOriginalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tasaOriginalBps', Sort.desc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByTipo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.asc);
    });
  }

  QueryBuilder<Loan, Loan, QAfterSortBy> thenByTipoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo', Sort.desc);
    });
  }
}

extension LoanQueryWhereDistinct on QueryBuilder<Loan, Loan, QDistinct> {
  QueryBuilder<Loan, Loan, QDistinct> distinctByAjusteInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ajusteInicialBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByBanco({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'banco', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByBaseAnual() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'baseAnual');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByComisionActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'comisionActualBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByConvencion({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'convencion', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByCuotaActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cuotaActualBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByDiaPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'diaPago');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByEstado({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estado', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFechaCorte() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaCorte');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFechaCulminacion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaCulminacion');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFechaEmision() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaEmision');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFechaPrimerPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaPrimerPago');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFechaProximoPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaProximoPago');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFechaVencimiento() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fechaVencimiento');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFeciActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feciActualBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feciBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByLoanStatus({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'loanStatus', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByModo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'modo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByModoInicio({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'modoInicio', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByMoneda({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moneda', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByMontoOriginalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'montoOriginalBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByNombre({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nombre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByNotas({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notas', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByPlazoRestanteMeses() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'plazoRestanteMeses');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByPrincipalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'principalBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByProposito({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'proposito', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctBySaldoActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoActualBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctBySaldoBancoBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoBancoBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctBySaldoBancoFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoBancoFecha');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctBySaldoInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'saldoInicialBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctBySeguroActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'seguroActualBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByTasaActualBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tasaActualBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByTasaOriginalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tasaOriginalBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByTipo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tipo', caseSensitive: caseSensitive);
    });
  }
}

extension LoanQueryProperty on QueryBuilder<Loan, Loan, QQueryProperty> {
  QueryBuilder<Loan, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> ajusteInicialBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ajusteInicialBps');
    });
  }

  QueryBuilder<Loan, String?, QQueryOperations> bancoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'banco');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> baseAnualProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'baseAnual');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> comisionActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comisionActualBps');
    });
  }

  QueryBuilder<Loan, Convencion, QQueryOperations> convencionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'convencion');
    });
  }

  QueryBuilder<Loan, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> cuotaActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cuotaActualBps');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> diaPagoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'diaPago');
    });
  }

  QueryBuilder<Loan, EstadoPrestamo, QQueryOperations> estadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estado');
    });
  }

  QueryBuilder<Loan, DateTime?, QQueryOperations> fechaCorteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaCorte');
    });
  }

  QueryBuilder<Loan, DateTime?, QQueryOperations> fechaCulminacionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaCulminacion');
    });
  }

  QueryBuilder<Loan, DateTime, QQueryOperations> fechaEmisionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaEmision');
    });
  }

  QueryBuilder<Loan, DateTime?, QQueryOperations> fechaPrimerPagoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaPrimerPago');
    });
  }

  QueryBuilder<Loan, DateTime?, QQueryOperations> fechaProximoPagoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaProximoPago');
    });
  }

  QueryBuilder<Loan, DateTime?, QQueryOperations> fechaVencimientoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fechaVencimiento');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> feciActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feciActualBps');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> feciBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feciBps');
    });
  }

  QueryBuilder<Loan, LoanStatus, QQueryOperations> loanStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'loanStatus');
    });
  }

  QueryBuilder<Loan, ModoPrestamo, QQueryOperations> modoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'modo');
    });
  }

  QueryBuilder<Loan, LoanStartMode, QQueryOperations> modoInicioProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'modoInicio');
    });
  }

  QueryBuilder<Loan, String, QQueryOperations> monedaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moneda');
    });
  }

  QueryBuilder<Loan, int?, QQueryOperations> montoOriginalBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'montoOriginalBps');
    });
  }

  QueryBuilder<Loan, String, QQueryOperations> nombreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nombre');
    });
  }

  QueryBuilder<Loan, String?, QQueryOperations> notasProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notas');
    });
  }

  QueryBuilder<Loan, int?, QQueryOperations> plazoRestanteMesesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'plazoRestanteMeses');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> principalBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'principalBps');
    });
  }

  QueryBuilder<Loan, LoanPurpose?, QQueryOperations> propositoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'proposito');
    });
  }

  QueryBuilder<Loan, int?, QQueryOperations> saldoActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoActualBps');
    });
  }

  QueryBuilder<Loan, int?, QQueryOperations> saldoBancoBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoBancoBps');
    });
  }

  QueryBuilder<Loan, DateTime?, QQueryOperations> saldoBancoFechaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoBancoFecha');
    });
  }

  QueryBuilder<Loan, int?, QQueryOperations> saldoInicialBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'saldoInicialBps');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> seguroActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'seguroActualBps');
    });
  }

  QueryBuilder<Loan, int, QQueryOperations> tasaActualBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tasaActualBps');
    });
  }

  QueryBuilder<Loan, int?, QQueryOperations> tasaOriginalBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tasaOriginalBps');
    });
  }

  QueryBuilder<Loan, LoanType, QQueryOperations> tipoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tipo');
    });
  }
}
