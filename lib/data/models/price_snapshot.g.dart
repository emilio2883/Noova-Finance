// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_snapshot.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetPriceSnapshotCollection on Isar {
  IsarCollection<PriceSnapshot> get priceSnapshots => this.collection();
}

const PriceSnapshotSchema = CollectionSchema(
  name: r'PriceSnapshot',
  id: -6732704072822832147,
  properties: {
    r'asOf': PropertySchema(id: 0, name: r'asOf', type: IsarType.dateTime),
    r'changePctBps': PropertySchema(
      id: 1,
      name: r'changePctBps',
      type: IsarType.long,
    ),
    r'currency': PropertySchema(
      id: 2,
      name: r'currency',
      type: IsarType.string,
    ),
    r'priceBps': PropertySchema(id: 3, name: r'priceBps', type: IsarType.long),
    r'ticker': PropertySchema(id: 4, name: r'ticker', type: IsarType.string),
  },

  estimateSize: _priceSnapshotEstimateSize,
  serialize: _priceSnapshotSerialize,
  deserialize: _priceSnapshotDeserialize,
  deserializeProp: _priceSnapshotDeserializeProp,
  idName: r'id',
  indexes: {
    r'ticker': IndexSchema(
      id: -8264639257510259247,
      name: r'ticker',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'ticker',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _priceSnapshotGetId,
  getLinks: _priceSnapshotGetLinks,
  attach: _priceSnapshotAttach,
  version: '3.4.1',
);

int _priceSnapshotEstimateSize(
  PriceSnapshot object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.currency.length * 3;
  bytesCount += 3 + object.ticker.length * 3;
  return bytesCount;
}

void _priceSnapshotSerialize(
  PriceSnapshot object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.asOf);
  writer.writeLong(offsets[1], object.changePctBps);
  writer.writeString(offsets[2], object.currency);
  writer.writeLong(offsets[3], object.priceBps);
  writer.writeString(offsets[4], object.ticker);
}

PriceSnapshot _priceSnapshotDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PriceSnapshot(
    changePctBps: reader.readLongOrNull(offsets[1]) ?? 0,
    currency: reader.readStringOrNull(offsets[2]) ?? 'USD',
    priceBps: reader.readLongOrNull(offsets[3]) ?? 0,
    ticker: reader.readStringOrNull(offsets[4]) ?? '',
  );
  object.asOf = reader.readDateTime(offsets[0]);
  object.id = id;
  return object;
}

P _priceSnapshotDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? 'USD') as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _priceSnapshotGetId(PriceSnapshot object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _priceSnapshotGetLinks(PriceSnapshot object) {
  return [];
}

void _priceSnapshotAttach(
  IsarCollection<dynamic> col,
  Id id,
  PriceSnapshot object,
) {
  object.id = id;
}

extension PriceSnapshotQueryWhereSort
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QWhere> {
  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PriceSnapshotQueryWhere
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QWhereClause> {
  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhereClause> idBetween(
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

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhereClause> tickerEqualTo(
    String ticker,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'ticker', value: [ticker]),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterWhereClause>
  tickerNotEqualTo(String ticker) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ticker',
                lower: [],
                upper: [ticker],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ticker',
                lower: [ticker],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ticker',
                lower: [ticker],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ticker',
                lower: [],
                upper: [ticker],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension PriceSnapshotQueryFilter
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QFilterCondition> {
  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition> asOfEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'asOf', value: value),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  asOfGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'asOf',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  asOfLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'asOf',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition> asOfBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'asOf',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  changePctBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'changePctBps', value: value),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  changePctBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'changePctBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  changePctBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'changePctBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  changePctBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'changePctBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'currency',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'currency',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'currency',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  currencyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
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

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition> idBetween(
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

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  priceBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'priceBps', value: value),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  priceBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'priceBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  priceBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'priceBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  priceBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'priceBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ticker',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ticker',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ticker',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ticker', value: ''),
      );
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterFilterCondition>
  tickerIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ticker', value: ''),
      );
    });
  }
}

extension PriceSnapshotQueryObject
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QFilterCondition> {}

extension PriceSnapshotQueryLinks
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QFilterCondition> {}

extension PriceSnapshotQuerySortBy
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QSortBy> {
  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> sortByAsOf() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'asOf', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> sortByAsOfDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'asOf', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  sortByChangePctBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changePctBps', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  sortByChangePctBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changePctBps', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> sortByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  sortByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> sortByPriceBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceBps', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  sortByPriceBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceBps', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> sortByTicker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> sortByTickerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.desc);
    });
  }
}

extension PriceSnapshotQuerySortThenBy
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QSortThenBy> {
  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenByAsOf() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'asOf', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenByAsOfDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'asOf', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  thenByChangePctBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changePctBps', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  thenByChangePctBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changePctBps', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  thenByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenByPriceBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceBps', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy>
  thenByPriceBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priceBps', Sort.desc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenByTicker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.asc);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QAfterSortBy> thenByTickerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.desc);
    });
  }
}

extension PriceSnapshotQueryWhereDistinct
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QDistinct> {
  QueryBuilder<PriceSnapshot, PriceSnapshot, QDistinct> distinctByAsOf() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'asOf');
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QDistinct>
  distinctByChangePctBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'changePctBps');
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QDistinct> distinctByCurrency({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currency', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QDistinct> distinctByPriceBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priceBps');
    });
  }

  QueryBuilder<PriceSnapshot, PriceSnapshot, QDistinct> distinctByTicker({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ticker', caseSensitive: caseSensitive);
    });
  }
}

extension PriceSnapshotQueryProperty
    on QueryBuilder<PriceSnapshot, PriceSnapshot, QQueryProperty> {
  QueryBuilder<PriceSnapshot, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PriceSnapshot, DateTime, QQueryOperations> asOfProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'asOf');
    });
  }

  QueryBuilder<PriceSnapshot, int, QQueryOperations> changePctBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'changePctBps');
    });
  }

  QueryBuilder<PriceSnapshot, String, QQueryOperations> currencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currency');
    });
  }

  QueryBuilder<PriceSnapshot, int, QQueryOperations> priceBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priceBps');
    });
  }

  QueryBuilder<PriceSnapshot, String, QQueryOperations> tickerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ticker');
    });
  }
}
