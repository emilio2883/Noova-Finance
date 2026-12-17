// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_valuation.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetLoanValuationCollection on Isar {
  IsarCollection<LoanValuation> get loanValuations => this.collection();
}

const LoanValuationSchema = CollectionSchema(
  name: r'LoanValuation',
  id: -2438805785236608570,
  properties: {
    r'fecha': PropertySchema(id: 0, name: r'fecha', type: IsarType.dateTime),
    r'fuente': PropertySchema(
      id: 1,
      name: r'fuente',
      type: IsarType.string,
      enumMap: _LoanValuationfuenteEnumValueMap,
    ),
    r'loanId': PropertySchema(id: 2, name: r'loanId', type: IsarType.long),
    r'notas': PropertySchema(id: 3, name: r'notas', type: IsarType.string),
    r'valorBps': PropertySchema(id: 4, name: r'valorBps', type: IsarType.long),
  },

  estimateSize: _loanValuationEstimateSize,
  serialize: _loanValuationSerialize,
  deserialize: _loanValuationDeserialize,
  deserializeProp: _loanValuationDeserializeProp,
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

  getId: _loanValuationGetId,
  getLinks: _loanValuationGetLinks,
  attach: _loanValuationAttach,
  version: '3.4.1',
);

int _loanValuationEstimateSize(
  LoanValuation object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.fuente.name.length * 3;
  {
    final value = object.notas;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _loanValuationSerialize(
  LoanValuation object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.fecha);
  writer.writeString(offsets[1], object.fuente.name);
  writer.writeLong(offsets[2], object.loanId);
  writer.writeString(offsets[3], object.notas);
  writer.writeLong(offsets[4], object.valorBps);
}

LoanValuation _loanValuationDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = LoanValuation(
    fuente:
        _LoanValuationfuenteValueEnumMap[reader.readStringOrNull(offsets[1])] ??
        ValuationSource.propio,
    loanId: reader.readLongOrNull(offsets[2]) ?? 0,
    notas: reader.readStringOrNull(offsets[3]),
    valorBps: reader.readLongOrNull(offsets[4]) ?? 0,
  );
  object.fecha = reader.readDateTime(offsets[0]);
  object.id = id;
  return object;
}

P _loanValuationDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (_LoanValuationfuenteValueEnumMap[reader.readStringOrNull(
                offset,
              )] ??
              ValuationSource.propio)
          as P;
    case 2:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _LoanValuationfuenteEnumValueMap = {
  r'avaluoBanco': r'avaluoBanco',
  r'mercado': r'mercado',
  r'portal': r'portal',
  r'tasacion': r'tasacion',
  r'propio': r'propio',
};
const _LoanValuationfuenteValueEnumMap = {
  r'avaluoBanco': ValuationSource.avaluoBanco,
  r'mercado': ValuationSource.mercado,
  r'portal': ValuationSource.portal,
  r'tasacion': ValuationSource.tasacion,
  r'propio': ValuationSource.propio,
};

Id _loanValuationGetId(LoanValuation object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _loanValuationGetLinks(LoanValuation object) {
  return [];
}

void _loanValuationAttach(
  IsarCollection<dynamic> col,
  Id id,
  LoanValuation object,
) {
  object.id = id;
}

extension LoanValuationQueryWhereSort
    on QueryBuilder<LoanValuation, LoanValuation, QWhere> {
  QueryBuilder<LoanValuation, LoanValuation, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhere> anyLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'loanId'),
      );
    });
  }
}

extension LoanValuationQueryWhere
    on QueryBuilder<LoanValuation, LoanValuation, QWhereClause> {
  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> idBetween(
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> loanIdEqualTo(
    int loanId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'loanId', value: [loanId]),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> loanIdLessThan(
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterWhereClause> loanIdBetween(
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

extension LoanValuationQueryFilter
    on QueryBuilder<LoanValuation, LoanValuation, QFilterCondition> {
  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fechaEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fecha', value: value),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fechaLessThan(DateTime value, {bool include = false}) {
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fechaBetween(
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteEqualTo(ValuationSource value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'fuente',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteGreaterThan(
    ValuationSource value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fuente',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteLessThan(
    ValuationSource value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fuente',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteBetween(
    ValuationSource lower,
    ValuationSource upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fuente',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'fuente',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'fuente',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'fuente',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'fuente',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fuente', value: ''),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  fuenteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'fuente', value: ''),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition> idBetween(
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  loanIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'loanId', value: value),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  notasIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'notas'),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  notasIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'notas'),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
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

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  notasIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'notas', value: ''),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  notasIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'notas', value: ''),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  valorBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'valorBps', value: value),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  valorBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'valorBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  valorBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'valorBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterFilterCondition>
  valorBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'valorBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension LoanValuationQueryObject
    on QueryBuilder<LoanValuation, LoanValuation, QFilterCondition> {}

extension LoanValuationQueryLinks
    on QueryBuilder<LoanValuation, LoanValuation, QFilterCondition> {}

extension LoanValuationQuerySortBy
    on QueryBuilder<LoanValuation, LoanValuation, QSortBy> {
  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByFechaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByFuente() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuente', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByFuenteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuente', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByNotas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByNotasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> sortByValorBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBps', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy>
  sortByValorBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBps', Sort.desc);
    });
  }
}

extension LoanValuationQuerySortThenBy
    on QueryBuilder<LoanValuation, LoanValuation, QSortThenBy> {
  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByFechaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fecha', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByFuente() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuente', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByFuenteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fuente', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByLoanIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loanId', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByNotas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByNotasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notas', Sort.desc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy> thenByValorBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBps', Sort.asc);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QAfterSortBy>
  thenByValorBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'valorBps', Sort.desc);
    });
  }
}

extension LoanValuationQueryWhereDistinct
    on QueryBuilder<LoanValuation, LoanValuation, QDistinct> {
  QueryBuilder<LoanValuation, LoanValuation, QDistinct> distinctByFecha() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fecha');
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QDistinct> distinctByFuente({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fuente', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QDistinct> distinctByLoanId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'loanId');
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QDistinct> distinctByNotas({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notas', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LoanValuation, LoanValuation, QDistinct> distinctByValorBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'valorBps');
    });
  }
}

extension LoanValuationQueryProperty
    on QueryBuilder<LoanValuation, LoanValuation, QQueryProperty> {
  QueryBuilder<LoanValuation, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<LoanValuation, DateTime, QQueryOperations> fechaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fecha');
    });
  }

  QueryBuilder<LoanValuation, ValuationSource, QQueryOperations>
  fuenteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fuente');
    });
  }

  QueryBuilder<LoanValuation, int, QQueryOperations> loanIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'loanId');
    });
  }

  QueryBuilder<LoanValuation, String?, QQueryOperations> notasProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notas');
    });
  }

  QueryBuilder<LoanValuation, int, QQueryOperations> valorBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'valorBps');
    });
  }
}
