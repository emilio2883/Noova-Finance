// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_capture.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetPendingCaptureCollection on Isar {
  IsarCollection<PendingCapture> get pendingCaptures => this.collection();
}

const PendingCaptureSchema = CollectionSchema(
  name: r'PendingCapture',
  id: 3264891585162046035,
  properties: {
    r'amountBps': PropertySchema(
      id: 0,
      name: r'amountBps',
      type: IsarType.long,
    ),
    r'capturedAt': PropertySchema(
      id: 1,
      name: r'capturedAt',
      type: IsarType.dateTime,
    ),
    r'cardLast4': PropertySchema(
      id: 2,
      name: r'cardLast4',
      type: IsarType.string,
    ),
    r'confidence': PropertySchema(
      id: 3,
      name: r'confidence',
      type: IsarType.double,
    ),
    r'currency': PropertySchema(
      id: 4,
      name: r'currency',
      type: IsarType.string,
    ),
    r'dedupeHash': PropertySchema(
      id: 5,
      name: r'dedupeHash',
      type: IsarType.string,
    ),
    r'matchedRuleId': PropertySchema(
      id: 6,
      name: r'matchedRuleId',
      type: IsarType.long,
    ),
    r'merchant': PropertySchema(
      id: 7,
      name: r'merchant',
      type: IsarType.string,
    ),
    r'note': PropertySchema(id: 8, name: r'note', type: IsarType.string),
    r'packageName': PropertySchema(
      id: 9,
      name: r'packageName',
      type: IsarType.string,
    ),
    r'rawText': PropertySchema(id: 10, name: r'rawText', type: IsarType.string),
    r'rawTitle': PropertySchema(
      id: 11,
      name: r'rawTitle',
      type: IsarType.string,
    ),
    r'source': PropertySchema(
      id: 12,
      name: r'source',
      type: IsarType.string,
      enumMap: _PendingCapturesourceEnumValueMap,
    ),
    r'status': PropertySchema(
      id: 13,
      name: r'status',
      type: IsarType.string,
      enumMap: _PendingCapturestatusEnumValueMap,
    ),
    r'suggestedCategoryId': PropertySchema(
      id: 14,
      name: r'suggestedCategoryId',
      type: IsarType.long,
    ),
  },

  estimateSize: _pendingCaptureEstimateSize,
  serialize: _pendingCaptureSerialize,
  deserialize: _pendingCaptureDeserialize,
  deserializeProp: _pendingCaptureDeserializeProp,
  idName: r'id',
  indexes: {
    r'dedupeHash': IndexSchema(
      id: 4271178953704618860,
      name: r'dedupeHash',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'dedupeHash',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _pendingCaptureGetId,
  getLinks: _pendingCaptureGetLinks,
  attach: _pendingCaptureAttach,
  version: '3.4.1',
);

int _pendingCaptureEstimateSize(
  PendingCapture object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.cardLast4;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.currency.length * 3;
  bytesCount += 3 + object.dedupeHash.length * 3;
  {
    final value = object.merchant;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.note;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.packageName.length * 3;
  bytesCount += 3 + object.rawText.length * 3;
  bytesCount += 3 + object.rawTitle.length * 3;
  bytesCount += 3 + object.source.name.length * 3;
  bytesCount += 3 + object.status.name.length * 3;
  return bytesCount;
}

void _pendingCaptureSerialize(
  PendingCapture object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.amountBps);
  writer.writeDateTime(offsets[1], object.capturedAt);
  writer.writeString(offsets[2], object.cardLast4);
  writer.writeDouble(offsets[3], object.confidence);
  writer.writeString(offsets[4], object.currency);
  writer.writeString(offsets[5], object.dedupeHash);
  writer.writeLong(offsets[6], object.matchedRuleId);
  writer.writeString(offsets[7], object.merchant);
  writer.writeString(offsets[8], object.note);
  writer.writeString(offsets[9], object.packageName);
  writer.writeString(offsets[10], object.rawText);
  writer.writeString(offsets[11], object.rawTitle);
  writer.writeString(offsets[12], object.source.name);
  writer.writeString(offsets[13], object.status.name);
  writer.writeLong(offsets[14], object.suggestedCategoryId);
}

PendingCapture _pendingCaptureDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PendingCapture(
    amountBps: reader.readLongOrNull(offsets[0]),
    cardLast4: reader.readStringOrNull(offsets[2]),
    confidence: reader.readDoubleOrNull(offsets[3]) ?? 0,
    currency: reader.readStringOrNull(offsets[4]) ?? 'USD',
    dedupeHash: reader.readStringOrNull(offsets[5]) ?? '',
    matchedRuleId: reader.readLongOrNull(offsets[6]),
    merchant: reader.readStringOrNull(offsets[7]),
    note: reader.readStringOrNull(offsets[8]),
    packageName: reader.readStringOrNull(offsets[9]) ?? '',
    rawText: reader.readStringOrNull(offsets[10]) ?? '',
    rawTitle: reader.readStringOrNull(offsets[11]) ?? '',
    source:
        _PendingCapturesourceValueEnumMap[reader.readStringOrNull(
          offsets[12],
        )] ??
        CaptureSource.walletNotification,
    status:
        _PendingCapturestatusValueEnumMap[reader.readStringOrNull(
          offsets[13],
        )] ??
        CaptureStatus.pending,
    suggestedCategoryId: reader.readLongOrNull(offsets[14]),
  );
  object.capturedAt = reader.readDateTime(offsets[1]);
  object.id = id;
  return object;
}

P _pendingCaptureDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readDoubleOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readStringOrNull(offset) ?? 'USD') as P;
    case 5:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 6:
      return (reader.readLongOrNull(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 10:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 11:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 12:
      return (_PendingCapturesourceValueEnumMap[reader.readStringOrNull(
                offset,
              )] ??
              CaptureSource.walletNotification)
          as P;
    case 13:
      return (_PendingCapturestatusValueEnumMap[reader.readStringOrNull(
                offset,
              )] ??
              CaptureStatus.pending)
          as P;
    case 14:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _PendingCapturesourceEnumValueMap = {
  r'walletNotification': r'walletNotification',
};
const _PendingCapturesourceValueEnumMap = {
  r'walletNotification': CaptureSource.walletNotification,
};
const _PendingCapturestatusEnumValueMap = {
  r'pending': r'pending',
  r'approved': r'approved',
  r'discarded': r'discarded',
};
const _PendingCapturestatusValueEnumMap = {
  r'pending': CaptureStatus.pending,
  r'approved': CaptureStatus.approved,
  r'discarded': CaptureStatus.discarded,
};

Id _pendingCaptureGetId(PendingCapture object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _pendingCaptureGetLinks(PendingCapture object) {
  return [];
}

void _pendingCaptureAttach(
  IsarCollection<dynamic> col,
  Id id,
  PendingCapture object,
) {
  object.id = id;
}

extension PendingCaptureByIndex on IsarCollection<PendingCapture> {
  Future<PendingCapture?> getByDedupeHash(String dedupeHash) {
    return getByIndex(r'dedupeHash', [dedupeHash]);
  }

  PendingCapture? getByDedupeHashSync(String dedupeHash) {
    return getByIndexSync(r'dedupeHash', [dedupeHash]);
  }

  Future<bool> deleteByDedupeHash(String dedupeHash) {
    return deleteByIndex(r'dedupeHash', [dedupeHash]);
  }

  bool deleteByDedupeHashSync(String dedupeHash) {
    return deleteByIndexSync(r'dedupeHash', [dedupeHash]);
  }

  Future<List<PendingCapture?>> getAllByDedupeHash(
    List<String> dedupeHashValues,
  ) {
    final values = dedupeHashValues.map((e) => [e]).toList();
    return getAllByIndex(r'dedupeHash', values);
  }

  List<PendingCapture?> getAllByDedupeHashSync(List<String> dedupeHashValues) {
    final values = dedupeHashValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'dedupeHash', values);
  }

  Future<int> deleteAllByDedupeHash(List<String> dedupeHashValues) {
    final values = dedupeHashValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'dedupeHash', values);
  }

  int deleteAllByDedupeHashSync(List<String> dedupeHashValues) {
    final values = dedupeHashValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'dedupeHash', values);
  }

  Future<Id> putByDedupeHash(PendingCapture object) {
    return putByIndex(r'dedupeHash', object);
  }

  Id putByDedupeHashSync(PendingCapture object, {bool saveLinks = true}) {
    return putByIndexSync(r'dedupeHash', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDedupeHash(List<PendingCapture> objects) {
    return putAllByIndex(r'dedupeHash', objects);
  }

  List<Id> putAllByDedupeHashSync(
    List<PendingCapture> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'dedupeHash', objects, saveLinks: saveLinks);
  }
}

extension PendingCaptureQueryWhereSort
    on QueryBuilder<PendingCapture, PendingCapture, QWhere> {
  QueryBuilder<PendingCapture, PendingCapture, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PendingCaptureQueryWhere
    on QueryBuilder<PendingCapture, PendingCapture, QWhereClause> {
  QueryBuilder<PendingCapture, PendingCapture, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterWhereClause> idBetween(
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterWhereClause>
  dedupeHashEqualTo(String dedupeHash) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'dedupeHash', value: [dedupeHash]),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterWhereClause>
  dedupeHashNotEqualTo(String dedupeHash) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dedupeHash',
                lower: [],
                upper: [dedupeHash],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dedupeHash',
                lower: [dedupeHash],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dedupeHash',
                lower: [dedupeHash],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'dedupeHash',
                lower: [],
                upper: [dedupeHash],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension PendingCaptureQueryFilter
    on QueryBuilder<PendingCapture, PendingCapture, QFilterCondition> {
  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  amountBpsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'amountBps'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  amountBpsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'amountBps'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  amountBpsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'amountBps', value: value),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  amountBpsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'amountBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  amountBpsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'amountBps',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  amountBpsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'amountBps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  capturedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'capturedAt', value: value),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  capturedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'capturedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  capturedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'capturedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  capturedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'capturedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4IsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'cardLast4'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4IsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'cardLast4'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4EqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'cardLast4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4GreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cardLast4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4LessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cardLast4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4Between(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cardLast4',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4StartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'cardLast4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4EndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'cardLast4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4Contains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'cardLast4',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4Matches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'cardLast4',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4IsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cardLast4', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  cardLast4IsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'cardLast4', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  confidenceEqualTo(double value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'confidence',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  confidenceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'confidence',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  confidenceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'confidence',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  confidenceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'confidence',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  currencyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  currencyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'currency', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'dedupeHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dedupeHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dedupeHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dedupeHash',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'dedupeHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'dedupeHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'dedupeHash',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'dedupeHash',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dedupeHash', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  dedupeHashIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'dedupeHash', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition> idBetween(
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

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  matchedRuleIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'matchedRuleId'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  matchedRuleIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'matchedRuleId'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  matchedRuleIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'matchedRuleId', value: value),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  matchedRuleIdGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'matchedRuleId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  matchedRuleIdLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'matchedRuleId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  matchedRuleIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'matchedRuleId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'merchant'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'merchant'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'merchant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'merchant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'merchant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'merchant',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'merchant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'merchant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'merchant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'merchant',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'merchant', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  merchantIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'merchant', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'note'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'note'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'note',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'note',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'note', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  noteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'note', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'packageName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'packageName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'packageName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'packageName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'packageName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'packageName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'packageName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'packageName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'packageName', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  packageNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'packageName', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rawText',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'rawText',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'rawText',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rawText', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTextIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'rawText', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'rawTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rawTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rawTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rawTitle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'rawTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'rawTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'rawTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'rawTitle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rawTitle', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  rawTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'rawTitle', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceEqualTo(CaptureSource value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceGreaterThan(
    CaptureSource value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceLessThan(
    CaptureSource value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceBetween(
    CaptureSource lower,
    CaptureSource upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'source',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'source',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'source', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  sourceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'source', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusEqualTo(CaptureStatus value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusGreaterThan(
    CaptureStatus value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusLessThan(
    CaptureStatus value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusBetween(
    CaptureStatus lower,
    CaptureStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'status',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'status',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'status', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'status', value: ''),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  suggestedCategoryIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'suggestedCategoryId'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  suggestedCategoryIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'suggestedCategoryId'),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  suggestedCategoryIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'suggestedCategoryId', value: value),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  suggestedCategoryIdGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'suggestedCategoryId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  suggestedCategoryIdLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'suggestedCategoryId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterFilterCondition>
  suggestedCategoryIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'suggestedCategoryId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension PendingCaptureQueryObject
    on QueryBuilder<PendingCapture, PendingCapture, QFilterCondition> {}

extension PendingCaptureQueryLinks
    on QueryBuilder<PendingCapture, PendingCapture, QFilterCondition> {}

extension PendingCaptureQuerySortBy
    on QueryBuilder<PendingCapture, PendingCapture, QSortBy> {
  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByAmountBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByCapturedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capturedAt', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByCapturedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capturedAt', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByCardLast4() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardLast4', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByCardLast4Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardLast4', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByConfidence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidence', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByConfidenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidence', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByDedupeHash() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dedupeHash', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByDedupeHashDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dedupeHash', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByMatchedRuleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchedRuleId', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByMatchedRuleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchedRuleId', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByMerchant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'merchant', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByMerchantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'merchant', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByPackageName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packageName', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByPackageNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packageName', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByRawText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByRawTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByRawTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawTitle', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByRawTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawTitle', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortBySuggestedCategoryId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'suggestedCategoryId', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  sortBySuggestedCategoryIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'suggestedCategoryId', Sort.desc);
    });
  }
}

extension PendingCaptureQuerySortThenBy
    on QueryBuilder<PendingCapture, PendingCapture, QSortThenBy> {
  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByAmountBpsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'amountBps', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByCapturedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capturedAt', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByCapturedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'capturedAt', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByCardLast4() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardLast4', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByCardLast4Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardLast4', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByConfidence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidence', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByConfidenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidence', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByCurrency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByCurrencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currency', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByDedupeHash() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dedupeHash', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByDedupeHashDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dedupeHash', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByMatchedRuleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchedRuleId', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByMatchedRuleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchedRuleId', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByMerchant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'merchant', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByMerchantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'merchant', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByPackageName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packageName', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByPackageNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packageName', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByRawText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByRawTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawText', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByRawTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawTitle', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByRawTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rawTitle', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenBySuggestedCategoryId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'suggestedCategoryId', Sort.asc);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QAfterSortBy>
  thenBySuggestedCategoryIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'suggestedCategoryId', Sort.desc);
    });
  }
}

extension PendingCaptureQueryWhereDistinct
    on QueryBuilder<PendingCapture, PendingCapture, QDistinct> {
  QueryBuilder<PendingCapture, PendingCapture, QDistinct>
  distinctByAmountBps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'amountBps');
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct>
  distinctByCapturedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'capturedAt');
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByCardLast4({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardLast4', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct>
  distinctByConfidence() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'confidence');
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByCurrency({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currency', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByDedupeHash({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dedupeHash', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct>
  distinctByMatchedRuleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'matchedRuleId');
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByMerchant({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'merchant', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByNote({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'note', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct>
  distinctByPackageName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'packageName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByRawText({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rawText', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByRawTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rawTitle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctBySource({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'source', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct> distinctByStatus({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingCapture, PendingCapture, QDistinct>
  distinctBySuggestedCategoryId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'suggestedCategoryId');
    });
  }
}

extension PendingCaptureQueryProperty
    on QueryBuilder<PendingCapture, PendingCapture, QQueryProperty> {
  QueryBuilder<PendingCapture, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PendingCapture, int?, QQueryOperations> amountBpsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'amountBps');
    });
  }

  QueryBuilder<PendingCapture, DateTime, QQueryOperations>
  capturedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'capturedAt');
    });
  }

  QueryBuilder<PendingCapture, String?, QQueryOperations> cardLast4Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardLast4');
    });
  }

  QueryBuilder<PendingCapture, double, QQueryOperations> confidenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'confidence');
    });
  }

  QueryBuilder<PendingCapture, String, QQueryOperations> currencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currency');
    });
  }

  QueryBuilder<PendingCapture, String, QQueryOperations> dedupeHashProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dedupeHash');
    });
  }

  QueryBuilder<PendingCapture, int?, QQueryOperations> matchedRuleIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'matchedRuleId');
    });
  }

  QueryBuilder<PendingCapture, String?, QQueryOperations> merchantProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'merchant');
    });
  }

  QueryBuilder<PendingCapture, String?, QQueryOperations> noteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'note');
    });
  }

  QueryBuilder<PendingCapture, String, QQueryOperations> packageNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'packageName');
    });
  }

  QueryBuilder<PendingCapture, String, QQueryOperations> rawTextProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rawText');
    });
  }

  QueryBuilder<PendingCapture, String, QQueryOperations> rawTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rawTitle');
    });
  }

  QueryBuilder<PendingCapture, CaptureSource, QQueryOperations>
  sourceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'source');
    });
  }

  QueryBuilder<PendingCapture, CaptureStatus, QQueryOperations>
  statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<PendingCapture, int?, QQueryOperations>
  suggestedCategoryIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'suggestedCategoryId');
    });
  }
}
