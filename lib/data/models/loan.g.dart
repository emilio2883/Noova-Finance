// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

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
    r'banco': PropertySchema(
      id: 1,
      name: r'banco',
      type: IsarType.string,
    ),
    r'baseAnual': PropertySchema(
      id: 2,
      name: r'baseAnual',
      type: IsarType.long,
    ),
    r'convencion': PropertySchema(
      id: 3,
      name: r'convencion',
      type: IsarType.string,
      enumMap: _LoanconvencionEnumValueMap,
    ),
    r'createdAt': PropertySchema(
      id: 4,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'diaPago': PropertySchema(
      id: 5,
      name: r'diaPago',
      type: IsarType.long,
    ),
    r'estado': PropertySchema(
      id: 6,
      name: r'estado',
      type: IsarType.string,
      enumMap: _LoanestadoEnumValueMap,
    ),
    r'fechaCulminacion': PropertySchema(
      id: 7,
      name: r'fechaCulminacion',
      type: IsarType.dateTime,
    ),
    r'fechaEmision': PropertySchema(
      id: 8,
      name: r'fechaEmision',
      type: IsarType.dateTime,
    ),
    r'feciBps': PropertySchema(
      id: 9,
      name: r'feciBps',
      type: IsarType.long,
    ),
    r'modo': PropertySchema(
      id: 10,
      name: r'modo',
      type: IsarType.string,
      enumMap: _LoanmodoEnumValueMap,
    ),
    r'moneda': PropertySchema(
      id: 11,
      name: r'moneda',
      type: IsarType.string,
    ),
    r'nombre': PropertySchema(
      id: 12,
      name: r'nombre',
      type: IsarType.string,
    ),
    r'notas': PropertySchema(
      id: 13,
      name: r'notas',
      type: IsarType.string,
    ),
    r'principalBps': PropertySchema(
      id: 14,
      name: r'principalBps',
      type: IsarType.long,
    ),
    r'saldoBancoBps': PropertySchema(
      id: 15,
      name: r'saldoBancoBps',
      type: IsarType.long,
    ),
    r'saldoBancoFecha': PropertySchema(
      id: 16,
      name: r'saldoBancoFecha',
      type: IsarType.dateTime,
    ),
    r'saldoInicialBps': PropertySchema(
      id: 17,
      name: r'saldoInicialBps',
      type: IsarType.long,
    )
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
  version: '3.1.0+1',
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
  bytesCount += 3 + object.modo.name.length * 3;
  bytesCount += 3 + object.moneda.length * 3;
  bytesCount += 3 + object.nombre.length * 3;
  {
    final value = object.notas;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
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
  writer.writeString(offsets[3], object.convencion.name);
  writer.writeDateTime(offsets[4], object.createdAt);
  writer.writeLong(offsets[5], object.diaPago);
  writer.writeString(offsets[6], object.estado.name);
  writer.writeDateTime(offsets[7], object.fechaCulminacion);
  writer.writeDateTime(offsets[8], object.fechaEmision);
  writer.writeLong(offsets[9], object.feciBps);
  writer.writeString(offsets[10], object.modo.name);
  writer.writeString(offsets[11], object.moneda);
  writer.writeString(offsets[12], object.nombre);
  writer.writeString(offsets[13], object.notas);
  writer.writeLong(offsets[14], object.principalBps);
  writer.writeLong(offsets[15], object.saldoBancoBps);
  writer.writeDateTime(offsets[16], object.saldoBancoFecha);
  writer.writeLong(offsets[17], object.saldoInicialBps);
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
    convencion:
        _LoanconvencionValueEnumMap[reader.readStringOrNull(offsets[3])] ??
            Convencion.conv30360,
    diaPago: reader.readLongOrNull(offsets[5]) ?? 1,
    estado: _LoanestadoValueEnumMap[reader.readStringOrNull(offsets[6])] ??
        EstadoPrestamo.activo,
    fechaCulminacion: reader.readDateTimeOrNull(offsets[7]),
    feciBps: reader.readLongOrNull(offsets[9]) ?? 0,
    modo: _LoanmodoValueEnumMap[reader.readStringOrNull(offsets[10])] ??
        ModoPrestamo.calc,
    moneda: reader.readStringOrNull(offsets[11]) ?? 'USD',
    nombre: reader.readStringOrNull(offsets[12]) ?? '',
    notas: reader.readStringOrNull(offsets[13]),
    principalBps: reader.readLongOrNull(offsets[14]) ?? 0,
    saldoBancoBps: reader.readLongOrNull(offsets[15]),
    saldoBancoFecha: reader.readDateTimeOrNull(offsets[16]),
    saldoInicialBps: reader.readLongOrNull(offsets[17]),
  );
  object.createdAt = reader.readDateTime(offsets[4]);
  object.fechaEmision = reader.readDateTime(offsets[8]);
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
      return (_LoanconvencionValueEnumMap[reader.readStringOrNull(offset)] ??
          Convencion.conv30360) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 1) as P;
    case 6:
      return (_LoanestadoValueEnumMap[reader.readStringOrNull(offset)] ??
          EstadoPrestamo.activo) as P;
    case 7:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 8:
      return (reader.readDateTime(offset)) as P;
    case 9:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 10:
      return (_LoanmodoValueEnumMap[reader.readStringOrNull(offset)] ??
          ModoPrestamo.calc) as P;
    case 11:
      return (reader.readStringOrNull(offset) ?? 'USD') as P;
    case 12:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 15:
      return (reader.readLongOrNull(offset)) as P;
    case 16:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 17:
      return (reader.readLongOrNull(offset)) as P;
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
const _LoanmodoEnumValueMap = {
  r'real': r'real',
  r'calc': r'calc',
};
const _LoanmodoValueEnumMap = {
  r'real': ModoPrestamo.real,
  r'calc': ModoPrestamo.calc,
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
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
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

  QueryBuilder<Loan, Loan, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Loan, Loan, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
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
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension LoanQueryFilter on QueryBuilder<Loan, Loan, QFilterCondition> {
  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ajusteInicialBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ajusteInicialBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ajusteInicialBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> ajusteInicialBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ajusteInicialBps',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'banco',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'banco',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'banco',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'banco',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'banco',
        value: value,
        caseSensitive: caseSensitive,
      ));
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
      return query.addFilterCondition(FilterCondition.between(
        property: r'banco',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'banco',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'banco',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'banco',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'banco',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'banco',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> bancoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'banco',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'baseAnual',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'baseAnual',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'baseAnual',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> baseAnualBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'baseAnual',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionEqualTo(
    Convencion value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'convencion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionGreaterThan(
    Convencion value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'convencion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionLessThan(
    Convencion value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'convencion',
        value: value,
        caseSensitive: caseSensitive,
      ));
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
      return query.addFilterCondition(FilterCondition.between(
        property: r'convencion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'convencion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'convencion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'convencion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'convencion',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'convencion',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> convencionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'convencion',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'diaPago',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'diaPago',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'diaPago',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> diaPagoBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'diaPago',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoEqualTo(
    EstadoPrestamo value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoGreaterThan(
    EstadoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoLessThan(
    EstadoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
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
      return query.addFilterCondition(FilterCondition.between(
        property: r'estado',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'estado',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'estado',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estado',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> estadoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'estado',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'fechaCulminacion',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'fechaCulminacion',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionEqualTo(
      DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fechaCulminacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fechaCulminacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fechaCulminacion',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaCulminacionBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fechaCulminacion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fechaEmision',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fechaEmision',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fechaEmision',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> fechaEmisionBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fechaEmision',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'feciBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'feciBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'feciBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> feciBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'feciBps',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoEqualTo(
    ModoPrestamo value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'modo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoGreaterThan(
    ModoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'modo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoLessThan(
    ModoPrestamo value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'modo',
        value: value,
        caseSensitive: caseSensitive,
      ));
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
      return query.addFilterCondition(FilterCondition.between(
        property: r'modo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'modo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'modo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'modo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'modo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'modo',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> modoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'modo',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneda',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'moneda',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'moneda',
        value: value,
        caseSensitive: caseSensitive,
      ));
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
      return query.addFilterCondition(FilterCondition.between(
        property: r'moneda',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'moneda',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'moneda',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'moneda',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'moneda',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneda',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> monedaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'moneda',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nombre',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nombre',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nombre',
        value: value,
        caseSensitive: caseSensitive,
      ));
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
      return query.addFilterCondition(FilterCondition.between(
        property: r'nombre',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'nombre',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'nombre',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nombre',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nombre',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nombre',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> nombreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nombre',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notas',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notas',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'notas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'notas',
        value: value,
        caseSensitive: caseSensitive,
      ));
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
      return query.addFilterCondition(FilterCondition.between(
        property: r'notas',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'notas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'notas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'notas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'notas',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notas',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> notasIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'notas',
        value: '',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'principalBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'principalBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'principalBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> principalBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'principalBps',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'saldoBancoBps',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'saldoBancoBps',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saldoBancoBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saldoBancoBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saldoBancoBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saldoBancoBps',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'saldoBancoFecha',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'saldoBancoFecha',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaEqualTo(
      DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saldoBancoFecha',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saldoBancoFecha',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saldoBancoFecha',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoBancoFechaBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saldoBancoFecha',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'saldoInicialBps',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'saldoInicialBps',
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'saldoInicialBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'saldoInicialBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'saldoInicialBps',
        value: value,
      ));
    });
  }

  QueryBuilder<Loan, Loan, QAfterFilterCondition> saldoInicialBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'saldoInicialBps',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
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
}

extension LoanQueryWhereDistinct on QueryBuilder<Loan, Loan, QDistinct> {
  QueryBuilder<Loan, Loan, QDistinct> distinctByAjusteInicialBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ajusteInicialBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByBanco(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'banco', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByBaseAnual() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'baseAnual');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByConvencion(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'convencion', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByDiaPago() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'diaPago');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByEstado(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estado', caseSensitive: caseSensitive);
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

  QueryBuilder<Loan, Loan, QDistinct> distinctByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feciBps');
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByModo(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'modo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByMoneda(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moneda', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByNombre(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nombre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByNotas(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notas', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Loan, Loan, QDistinct> distinctByPrincipalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'principalBps');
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

  QueryBuilder<Loan, int, QQueryOperations> feciBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feciBps');
    });
  }

  QueryBuilder<Loan, ModoPrestamo, QQueryOperations> modoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'modo');
    });
  }

  QueryBuilder<Loan, String, QQueryOperations> monedaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moneda');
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

  QueryBuilder<Loan, int, QQueryOperations> principalBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'principalBps');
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
}
