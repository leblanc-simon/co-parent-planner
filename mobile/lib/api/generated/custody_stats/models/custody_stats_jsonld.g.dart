// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_stats_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyStatsJsonld _$CustodyStatsJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'parentACount',
      'parentBCount',
      'otherCount',
      'total',
      'daysInWindow',
      'pctA',
      'pctB',
    ],
  );
  return CustodyStatsJsonld(
    context: !json.containsKey('@context')
        ? null
        : CustodyStatsJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: CustodyStatsJsonld._presentValue(json, 'id') == null
        ? "stats"
        : CustodyStatsJsonld._read_id2(
            CustodyStatsJsonld._presentValue(json, 'id') as Object,
          ),
    parentACount: CustodyStatsJsonld._presentValue(json, 'parentACount') == null
        ? 0
        : CustodyStatsJsonld._read_parentACount(
            CustodyStatsJsonld._presentValue(json, 'parentACount') as Object,
          ),
    parentBCount: CustodyStatsJsonld._presentValue(json, 'parentBCount') == null
        ? 0
        : CustodyStatsJsonld._read_parentBCount(
            CustodyStatsJsonld._presentValue(json, 'parentBCount') as Object,
          ),
    otherCount: CustodyStatsJsonld._presentValue(json, 'otherCount') == null
        ? 0
        : CustodyStatsJsonld._read_otherCount(
            CustodyStatsJsonld._presentValue(json, 'otherCount') as Object,
          ),
    total: CustodyStatsJsonld._presentValue(json, 'total') == null
        ? 0
        : CustodyStatsJsonld._read_total(
            CustodyStatsJsonld._presentValue(json, 'total') as Object,
          ),
    daysInWindow: CustodyStatsJsonld._presentValue(json, 'daysInWindow') == null
        ? 0
        : CustodyStatsJsonld._read_daysInWindow(
            CustodyStatsJsonld._presentValue(json, 'daysInWindow') as Object,
          ),
    pctA: CustodyStatsJsonld._presentValue(json, 'pctA') == null
        ? 0
        : CustodyStatsJsonld._read_pctA(
            CustodyStatsJsonld._presentValue(json, 'pctA') as Object,
          ),
    pctB: CustodyStatsJsonld._presentValue(json, 'pctB') == null
        ? 0
        : CustodyStatsJsonld._read_pctB(
            CustodyStatsJsonld._presentValue(json, 'pctB') as Object,
          ),
    from: json['from'] as String?,
    to: json['to'] as String?,
    additionalProperties:
        CustodyStatsJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyStatsJsonld._readExtras(
            CustodyStatsJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyStatsJsonldToJson(CustodyStatsJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': CustodyStatsJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?CustodyStatsJsonld._write_id2(instance.id2),
      'parentACount': ?CustodyStatsJsonld._write_parentACount(
        instance.parentACount,
      ),
      'parentBCount': ?CustodyStatsJsonld._write_parentBCount(
        instance.parentBCount,
      ),
      'otherCount': ?CustodyStatsJsonld._write_otherCount(instance.otherCount),
      'total': ?CustodyStatsJsonld._write_total(instance.total),
      'daysInWindow': ?CustodyStatsJsonld._write_daysInWindow(
        instance.daysInWindow,
      ),
      'pctA': ?CustodyStatsJsonld._write_pctA(instance.pctA),
      'pctB': ?CustodyStatsJsonld._write_pctB(instance.pctB),
      'from': ?instance.from,
      'to': ?instance.to,
    };
