// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_payment.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetLoanPaymentCollection on Isar {
  IsarCollection<LoanPayment> get loanPayments => this.collection();
}

const LoanPaymentSchema = CollectionSchema(
  name: r'LoanPayment',
  id: 3229124891131089002,
  properties: {
    r'comisionBps': PropertySchema(
      id: 0,
      name: r'comisionBps',
      type: IsarType.long,
    ),
    r'cuotaBps': PropertySchema(id: 1, name: r'cuotaBps', type: IsarType.long),
    r'fecha': PropertySchema(id: 2, name: r'fecha', type: IsarType.dateTime),
    r'feciBps': PropertySchema(id: 3, name: r'feciBps', type: IsarType.long),
    r'importHash': PropertySchema(
      id: 4,
      name: r'importHash',
      type: IsarType.string,
    ),
    r'interesRealBps': PropertySchema(
      id: 5,
      name: r'interesRealBps',
      type: IsarType.long,
    ),
    r'loanId': PropertySchema(id: 6, name: r'loanId', type: IsarType.long),
    r'origen': PropertySchema(
      id: 7,
      name: r'origen',
      type: IsarType.string,
      enumMap: _LoanPaymentorigenEnumValueMap,
    ),
    r'recurringRuleId': PropertySchema(
      id: 8,
      name: r'recurringRuleId',
      type: IsarType.long,
    ),
    r'seguroBps': PropertySchema(
      id: 9,
      name: r'seguroBps',
      type: IsarType.long,
    ),
    r'zAbonoCapitalBps': PropertySchema(
      id: 10,
      name: r'zAbonoCapitalBps',
      type: IsarType.long,
    ),
  },

  estimateSize: _loanPaymentEstimateSize,
  serialize: _loanPaymentSerialize,
  deserialize: _loanPaymentDeserialize,
  deserializeProp: _loanPaymentDeserializeProp,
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
    r'importHash': IndexSchema(
      id: 5472907037066395791,
      name: r'importHash',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'importHash',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _loanPaymentGetId,
  getLinks: _loanPaymentGetLinks,
  attach: _loanPaymentAttach,
  version: '3.4.1',
);

int _loanPaymentEstimateSize(
  LoanPayment object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.importHash;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.origen.name.length * 3;
  return bytesCount;
}

void _loanPaymentSerialize(
  LoanPayment object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.comisionBps);
  writer.writeLong(offsets[1], object.cuotaBps);
  writer.writeDateTime(offsets[2], object.fecha);
  writer.writeLong(offsets[3], object.feciBps);
  writer.writeString(offsets[4], object.importHash);
  writer.writeLong(offsets[5], object.interesRealBps);
  writer.writeLong(offsets[6], object.loanId);
  writer.writeString(offsets[7], object.origen.name);
  writer.writeLong(offsets[8], object.recurringRuleId);
  writer.writeLong(offsets[9], object.seguroBps);
  writer.writeLong(offsets[10], object.zAbonoCapitalBps);
}

LoanPayment _loanPaymentDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = LoanPayment(
    comisionBps: reader.readLongOrNull(offsets[0]) ?? 0,
    cuotaBps: reader.readLongOrNull(offsets[1]) ?? 0,
    fecha: reader.readDateTime(offsets[2]),
    feciBps: reader.readLongOrNull(offsets[3]) ?? 0,
    importHash: reader.readStringOrNull(offsets[4]),
    interesRealBps: reader.readLongOrNull(offsets[5]) ?? 0,
    loanId: reader.readLongOrNull(offsets[6]) ?? 0,
    origen:
        _LoanPaymentorigenValueEnumMap[reader.readStringOrNull(offsets[7])] ??
        OrigenPago.manual,
    recurringRuleId: reader.readLongOrNull(offsets[8]),
    seguroBps: reader.readLongOrNull(offsets[9]) ?? 0,
    zAbonoCapitalBps: reader.readLongOrNull(offsets[10]) ?? 0,
  );
  object.id = id;
  return object;
}

P _loanPaymentDeserializeProp<P>(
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
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 7:
      return (_LoanPaymentorigenValueEnumMap[reader.readStringOrNull(offset)] ??
              OrigenPago.manual)
          as P;
    case 8:
      return (reader.readLongOrNull(offset)) as P;
    case 9:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 10:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _LoanPaymentorigenEnumValueMap = {
  r'manual': r'manual',
  r'importado': r'importado',
  r'recurrente': r'recurrente',
};
const _LoanPaymentorigenValueEnumMap = {
  r'manual': OrigenPago.manual,
  r'importado': OrigenPago.importado,
  r'recurrente': OrigenPago.recurrente,
};

Id _loanPaymentGetId(LoanPayment object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _loanPaymentGetLinks(LoanPayment object) {
  return [];
}

void _loanPaymentAttach(
  IsarCollection<dynamic> col,
  Id id,
  LoanPayment object,
) {
  object.id = id;
}

extension LoanPaymentQueryWhereSort
    on QueryBuilder<LoanPayment, LoanPayment, QWhere> {
  QueryBuilder<LoanPayment, LoanPayment, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhere> anyLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'loanId'),
      );
    });
  }
}

extension LoanPaymentQueryWhere
    on QueryBuilder<LoanPayment, LoanPayment, QWhereClause> {
  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> idBetween(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> loanIdEqualTo(
    int loanId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'loanId', value: [loanId]),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> loanIdNotEqualTo(
    int loanId,
  ) {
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> loanIdGreaterThan(
    int loanId, {
    bool include = false,
  }) {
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> loanIdLessThan(
    int loanId, {
    bool include = false,
  }) {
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> loanIdBetween(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> importHashIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'importHash', value: [null]),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause>
  importHashIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'importHash',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause> importHashEqualTo(
    String? importHash,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'importHash', value: [importHash]),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterWhereClause>
  importHashNotEqualTo(String? importHash) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'importHash',
                lower: [],
                upper: [importHash],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'importHash',
                lower: [importHash],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'importHash',
                lower: [importHash],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'importHash',
                lower: [],
                upper: [importHash],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension LoanPaymentQueryFilter
    on QueryBuilder<LoanPayment, LoanPayment, QFilterCondition> {
  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  comisionBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'comisionBps', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> cuotaBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cuotaBps', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> cuotaBpsBetween(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> fechaEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fecha', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  fechaGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fecha',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> fechaLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fecha',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> fechaBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fecha',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> feciBpsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'feciBps', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> feciBpsLessThan(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> feciBpsBetween(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> idBetween(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'importHash'),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'importHash'),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'importHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'importHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'importHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'importHash',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'importHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'importHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'importHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'importHash',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'importHash', value: ''),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  importHashIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'importHash', value: ''),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  interesRealBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'interesRealBps', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  interesRealBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'interesRealBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  interesRealBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'interesRealBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  interesRealBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'interesRealBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> loanIdEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'loanId', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> loanIdLessThan(
    int value, {
    bool include = false,
  }) {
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> loanIdBetween(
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> origenEqualTo(
    OrigenPago value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'origen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  origenGreaterThan(
    OrigenPago value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'origen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> origenLessThan(
    OrigenPago value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'origen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> origenBetween(
    OrigenPago lower,
    OrigenPago upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'origen',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  origenStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'origen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> origenEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'origen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> origenContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'origen',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition> origenMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'origen',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  origenIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'origen', value: ''),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  origenIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'origen', value: ''),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  recurringRuleIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'recurringRuleId'),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  recurringRuleIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'recurringRuleId'),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  recurringRuleIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'recurringRuleId', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  recurringRuleIdGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'recurringRuleId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  recurringRuleIdLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'recurringRuleId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  recurringRuleIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'recurringRuleId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  seguroBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'seguroBps', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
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

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  zAbonoCapitalBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'zAbonoCapitalBps', value: value),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  zAbonoCapitalBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'zAbonoCapitalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  zAbonoCapitalBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'zAbonoCapitalBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterFilterCondition>
  zAbonoCapitalBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'zAbonoCapitalBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension LoanPaymentQueryObject
    on QueryBuilder<LoanPayment, LoanPayment, QFilterCondition> {}

extension LoanPaymentQueryLinks
    on QueryBuilder<LoanPayment, LoanPayment, QFilterCondition> {}

extension LoanPaymentQuerySortBy
    on QueryBuilder<LoanPayment, LoanPayment, QSortBy> {
  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByCuotaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByCuotaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByFechaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByFeciBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByImportHash() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'importHash', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByImportHashDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'importHash', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByInteresRealBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interesRealBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  sortByInteresRealBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interesRealBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByOrigen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origen', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByOrigenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origen', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortByRecurringRuleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'recurringRuleId', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  sortByRecurringRuleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'recurringRuleId', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortBySeguroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> sortBySeguroBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  sortByZAbonoCapitalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAbonoCapitalBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  sortByZAbonoCapitalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAbonoCapitalBps', Sort.desc);
    });
  }
}

extension LoanPaymentQuerySortThenBy
    on QueryBuilder<LoanPayment, LoanPayment, QSortThenBy> {
  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByComisionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comisionBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByCuotaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByCuotaBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cuotaBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByFechaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByFeciBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'feciBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByImportHash() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'importHash', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByImportHashDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'importHash', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByInteresRealBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interesRealBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  thenByInteresRealBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'interesRealBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByOrigen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origen', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByOrigenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origen', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenByRecurringRuleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'recurringRuleId', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  thenByRecurringRuleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'recurringRuleId', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenBySeguroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy> thenBySeguroBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'seguroBps', Sort.desc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  thenByZAbonoCapitalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAbonoCapitalBps', Sort.asc);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QAfterSortBy>
  thenByZAbonoCapitalBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'zAbonoCapitalBps', Sort.desc);
    });
  }
}

extension LoanPaymentQueryWhereDistinct
    on QueryBuilder<LoanPayment, LoanPayment, QDistinct> {
  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByComisionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'comisionBps');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByCuotaBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cuotaBps');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fecha');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByFeciBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'feciBps');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByImportHash({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'importHash', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByInteresRealBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'interesRealBps');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'loanId');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctByOrigen({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'origen', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct>
  distinctByRecurringRuleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'recurringRuleId');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct> distinctBySeguroBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'seguroBps');
    });
  }

  QueryBuilder<LoanPayment, LoanPayment, QDistinct>
  distinctByZAbonoCapitalBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'zAbonoCapitalBps');
    });
  }
}

extension LoanPaymentQueryProperty
    on QueryBuilder<LoanPayment, LoanPayment, QQueryProperty> {
  QueryBuilder<LoanPayment, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<LoanPayment, int, QQueryOperations> comisionBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comisionBps');
    });
  }

  QueryBuilder<LoanPayment, int, QQueryOperations> cuotaBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cuotaBps');
    });
  }

  QueryBuilder<LoanPayment, DateTime, QQueryOperations> fechaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fecha');
    });
  }

  QueryBuilder<LoanPayment, int, QQueryOperations> feciBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'feciBps');
    });
  }

  QueryBuilder<LoanPayment, String?, QQueryOperations> importHashProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'importHash');
    });
  }

  QueryBuilder<LoanPayment, int, QQueryOperations> interesRealBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'interesRealBps');
    });
  }

  QueryBuilder<LoanPayment, int, QQueryOperations> loanIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'loanId');
    });
  }

  QueryBuilder<LoanPayment, OrigenPago, QQueryOperations> origenProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'origen');
    });
  }

  QueryBuilder<LoanPayment, int?, QQueryOperations> recurringRuleIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'recurringRuleId');
    });
  }

  QueryBuilder<LoanPayment, int, QQueryOperations> seguroBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'seguroBps');
    });
  }

  QueryBuilder<LoanPayment, int, QQueryOperations> zAbonoCapitalBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'zAbonoCapitalBps');
    });
  }
}
