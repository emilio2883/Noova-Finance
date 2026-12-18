// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'investment_lot.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetInvestmentLotCollection on Isar {
  IsarCollection<InvestmentLot> get investmentLots => this.collection();
}

const InvestmentLotSchema = CollectionSchema(
  name: r'InvestmentLot',
  id: -2770359873363965443,
  properties: {
    r'commissionBps': PropertySchema(
      id: 0,
      name: r'commissionBps',
      type: IsarType.long,
    ),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'currency': PropertySchema(
      id: 2,
      name: r'currency',
      type: IsarType.string,
    ),
    r'holdingId': PropertySchema(
      id: 3,
      name: r'holdingId',
      type: IsarType.long,
    ),
    r'origin': PropertySchema(id: 4, name: r'origin', type: IsarType.string),
    r'pricePerShareBps': PropertySchema(
      id: 5,
      name: r'pricePerShareBps',
      type: IsarType.long,
    ),
    r'purchaseDate': PropertySchema(
      id: 6,
      name: r'purchaseDate',
      type: IsarType.dateTime,
    ),
    r'quantityBps': PropertySchema(
      id: 7,
      name: r'quantityBps',
      type: IsarType.long,
    ),
    r'remainingQtyBps': PropertySchema(
      id: 8,
      name: r'remainingQtyBps',
      type: IsarType.long,
    ),
    r'ticker': PropertySchema(id: 9, name: r'ticker', type: IsarType.string),
  },

  estimateSize: _investmentLotEstimateSize,
  serialize: _investmentLotSerialize,
  deserialize: _investmentLotDeserialize,
  deserializeProp: _investmentLotDeserializeProp,
  idName: r'id',
  indexes: {
    r'holdingId_purchaseDate': IndexSchema(
      id: 2656941662390510279,
      name: r'holdingId_purchaseDate',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'holdingId',
          type: IndexType.value,
          caseSensitive: false,
        ),
        IndexPropertySchema(
          name: r'purchaseDate',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _investmentLotGetId,
  getLinks: _investmentLotGetLinks,
  attach: _investmentLotAttach,
  version: '3.4.1',
);

int _investmentLotEstimateSize(
  InvestmentLot object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.currency.length * 3;
  bytesCount += 3 + object.origin.length * 3;
  bytesCount += 3 + object.ticker.length * 3;
  return bytesCount;
}

void _investmentLotSerialize(
  InvestmentLot object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.commissionBps);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeString(offsets[2], object.currency);
  writer.writeLong(offsets[3], object.holdingId);
  writer.writeString(offsets[4], object.origin);
  writer.writeLong(offsets[5], object.pricePerShareBps);
  writer.writeDateTime(offsets[6], object.purchaseDate);
  writer.writeLong(offsets[7], object.quantityBps);
  writer.writeLong(offsets[8], object.remainingQtyBps);
  writer.writeString(offsets[9], object.ticker);
}

InvestmentLot _investmentLotDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = InvestmentLot(
    commissionBps: reader.readLongOrNull(offsets[0]) ?? 0,
    currency: reader.readStringOrNull(offsets[2]) ?? 'USD',
    holdingId: reader.readLongOrNull(offsets[3]) ?? 0,
    origin: reader.readStringOrNull(offsets[4]) ?? 'manual',
    pricePerShareBps: reader.readLongOrNull(offsets[5]) ?? 0,
    quantityBps: reader.readLongOrNull(offsets[7]) ?? 0,
    remainingQtyBps: reader.readLongOrNull(offsets[8]) ?? 0,
    ticker: reader.readStringOrNull(offsets[9]) ?? '',
  );
  object.createdAt = reader.readDateTime(offsets[1]);
  object.id = id;
  object.purchaseDate = reader.readDateTime(offsets[6]);
  return object;
}

P _investmentLotDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? 'USD') as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readStringOrNull(offset) ?? 'manual') as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 8:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 9:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _investmentLotGetId(InvestmentLot object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _investmentLotGetLinks(InvestmentLot object) {
  return [];
}

void _investmentLotAttach(
  IsarCollection<dynamic> col,
  Id id,
  InvestmentLot object,
) {
  object.id = id;
}

extension InvestmentLotQueryWhereSort
    on QueryBuilder<InvestmentLot, InvestmentLot, QWhere> {
  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhere>
  anyHoldingIdPurchaseDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'holdingId_purchaseDate'),
      );
    });
  }
}

extension InvestmentLotQueryWhere
    on QueryBuilder<InvestmentLot, InvestmentLot, QWhereClause> {
  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause> idBetween(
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdEqualToAnyPurchaseDate(int holdingId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'holdingId_purchaseDate',
          value: [holdingId],
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdNotEqualToAnyPurchaseDate(int holdingId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [],
                upper: [holdingId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [holdingId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [holdingId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [],
                upper: [holdingId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdGreaterThanAnyPurchaseDate(int holdingId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId_purchaseDate',
          lower: [holdingId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdLessThanAnyPurchaseDate(int holdingId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId_purchaseDate',
          lower: [],
          upper: [holdingId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdBetweenAnyPurchaseDate(
    int lowerHoldingId,
    int upperHoldingId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId_purchaseDate',
          lower: [lowerHoldingId],
          includeLower: includeLower,
          upper: [upperHoldingId],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdPurchaseDateEqualTo(int holdingId, DateTime purchaseDate) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'holdingId_purchaseDate',
          value: [holdingId, purchaseDate],
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdEqualToPurchaseDateNotEqualTo(int holdingId, DateTime purchaseDate) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [holdingId],
                upper: [holdingId, purchaseDate],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [holdingId, purchaseDate],
                includeLower: false,
                upper: [holdingId],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [holdingId, purchaseDate],
                includeLower: false,
                upper: [holdingId],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'holdingId_purchaseDate',
                lower: [holdingId],
                upper: [holdingId, purchaseDate],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdEqualToPurchaseDateGreaterThan(
    int holdingId,
    DateTime purchaseDate, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId_purchaseDate',
          lower: [holdingId, purchaseDate],
          includeLower: include,
          upper: [holdingId],
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdEqualToPurchaseDateLessThan(
    int holdingId,
    DateTime purchaseDate, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId_purchaseDate',
          lower: [holdingId],
          upper: [holdingId, purchaseDate],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterWhereClause>
  holdingIdEqualToPurchaseDateBetween(
    int holdingId,
    DateTime lowerPurchaseDate,
    DateTime upperPurchaseDate, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'holdingId_purchaseDate',
          lower: [holdingId, lowerPurchaseDate],
          includeLower: includeLower,
          upper: [holdingId, upperPurchaseDate],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension InvestmentLotQueryFilter
    on QueryBuilder<InvestmentLot, InvestmentLot, QFilterCondition> {
  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  commissionBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'commissionBps', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  commissionBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'commissionBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  commissionBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'commissionBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  commissionBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'commissionBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  currencyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  currencyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  holdingIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'holdingId', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  holdingIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'holdingId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  holdingIdLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'holdingId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  holdingIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'holdingId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition> idBetween(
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'origin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'origin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'origin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'origin',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'origin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'origin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'origin',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'origin',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'origin', value: ''),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  originIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'origin', value: ''),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  pricePerShareBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pricePerShareBps', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  pricePerShareBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'pricePerShareBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  pricePerShareBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'pricePerShareBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  pricePerShareBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'pricePerShareBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  purchaseDateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'purchaseDate', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  purchaseDateGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'purchaseDate',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  purchaseDateLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'purchaseDate',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  purchaseDateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'purchaseDate',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  quantityBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'quantityBps', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  quantityBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'quantityBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  quantityBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'quantityBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  quantityBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'quantityBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  remainingQtyBpsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'remainingQtyBps', value: value),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  remainingQtyBpsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'remainingQtyBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  remainingQtyBpsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'remainingQtyBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  remainingQtyBpsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'remainingQtyBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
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

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  tickerIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ticker', value: ''),
      );
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterFilterCondition>
  tickerIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ticker', value: ''),
      );
    });
  }
}

extension InvestmentLotQueryObject
    on QueryBuilder<InvestmentLot, InvestmentLot, QFilterCondition> {}

extension InvestmentLotQueryLinks
    on QueryBuilder<InvestmentLot, InvestmentLot, QFilterCondition> {}

extension InvestmentLotQuerySortBy
    on QueryBuilder<InvestmentLot, InvestmentLot, QSortBy> {
  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByCommissionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commissionBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByCommissionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commissionBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByHoldingIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByOrigin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origin', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByOriginDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origin', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByPricePerShareBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pricePerShareBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByPricePerShareBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pricePerShareBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByPurchaseDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'purchaseDate', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByPurchaseDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'purchaseDate', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByQuantityBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByQuantityBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByRemainingQtyBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQtyBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  sortByRemainingQtyBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQtyBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByTicker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> sortByTickerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.desc);
    });
  }
}

extension InvestmentLotQuerySortThenBy
    on QueryBuilder<InvestmentLot, InvestmentLot, QSortThenBy> {
  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByCommissionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commissionBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByCommissionBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commissionBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByHoldingIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdingId', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByOrigin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origin', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByOriginDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'origin', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByPricePerShareBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pricePerShareBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByPricePerShareBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pricePerShareBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByPurchaseDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'purchaseDate', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByPurchaseDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'purchaseDate', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByQuantityBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByQuantityBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantityBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByRemainingQtyBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQtyBps', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy>
  thenByRemainingQtyBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remainingQtyBps', Sort.desc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByTicker() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.asc);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QAfterSortBy> thenByTickerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticker', Sort.desc);
    });
  }
}

extension InvestmentLotQueryWhereDistinct
    on QueryBuilder<InvestmentLot, InvestmentLot, QDistinct> {
  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct>
  distinctByCommissionBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'commissionBps');
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct> distinctByCurrency({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currency', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct> distinctByHoldingId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'holdingId');
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct> distinctByOrigin({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'origin', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct>
  distinctByPricePerShareBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pricePerShareBps');
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct>
  distinctByPurchaseDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'purchaseDate');
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct>
  distinctByQuantityBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantityBps');
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct>
  distinctByRemainingQtyBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'remainingQtyBps');
    });
  }

  QueryBuilder<InvestmentLot, InvestmentLot, QDistinct> distinctByTicker({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ticker', caseSensitive: caseSensitive);
    });
  }
}

extension InvestmentLotQueryProperty
    on QueryBuilder<InvestmentLot, InvestmentLot, QQueryProperty> {
  QueryBuilder<InvestmentLot, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<InvestmentLot, int, QQueryOperations> commissionBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'commissionBps');
    });
  }

  QueryBuilder<InvestmentLot, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<InvestmentLot, String, QQueryOperations> currencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currency');
    });
  }

  QueryBuilder<InvestmentLot, int, QQueryOperations> holdingIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'holdingId');
    });
  }

  QueryBuilder<InvestmentLot, String, QQueryOperations> originProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'origin');
    });
  }

  QueryBuilder<InvestmentLot, int, QQueryOperations>
  pricePerShareBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pricePerShareBps');
    });
  }

  QueryBuilder<InvestmentLot, DateTime, QQueryOperations>
  purchaseDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'purchaseDate');
    });
  }

  QueryBuilder<InvestmentLot, int, QQueryOperations> quantityBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantityBps');
    });
  }

  QueryBuilder<InvestmentLot, int, QQueryOperations> remainingQtyBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'remainingQtyBps');
    });
  }

  QueryBuilder<InvestmentLot, String, QQueryOperations> tickerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ticker');
    });
  }
}
