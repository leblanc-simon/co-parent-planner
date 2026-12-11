// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyStats _$CustodyStatsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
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
  return CustodyStats(
    id: CustodyStats._presentValue(json, 'id') == null
        ? "stats"
        : CustodyStats._read_id(
            CustodyStats._presentValue(json, 'id') as Object,
          ),
    parentACount: CustodyStats._presentValue(json, 'parentACount') == null
        ? 0
        : CustodyStats._read_parentACount(
            CustodyStats._presentValue(json, 'parentACount') as Object,
          ),
    parentBCount: CustodyStats._presentValue(json, 'parentBCount') == null
        ? 0
        : CustodyStats._read_parentBCount(
            CustodyStats._presentValue(json, 'parentBCount') as Object,
          ),
    otherCount: CustodyStats._presentValue(json, 'otherCount') == null
        ? 0
        : CustodyStats._read_otherCount(
            CustodyStats._presentValue(json, 'otherCount') as Object,
          ),
    total: CustodyStats._presentValue(json, 'total') == null
        ? 0
        : CustodyStats._read_total(
            CustodyStats._presentValue(json, 'total') as Object,
          ),
    daysInWindow: CustodyStats._presentValue(json, 'daysInWindow') == null
        ? 0
        : CustodyStats._read_daysInWindow(
            CustodyStats._presentValue(json, 'daysInWindow') as Object,
          ),
    pctA: CustodyStats._presentValue(json, 'pctA') == null
        ? 0
        : CustodyStats._read_pctA(
            CustodyStats._presentValue(json, 'pctA') as Object,
          ),
    pctB: CustodyStats._presentValue(json, 'pctB') == null
        ? 0
        : CustodyStats._read_pctB(
            CustodyStats._presentValue(json, 'pctB') as Object,
          ),
    from: json['from'] as String?,
    to: json['to'] as String?,
    additionalProperties:
        CustodyStats._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyStats._readExtras(
            CustodyStats._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyStatsToJson(CustodyStats instance) =>
    <String, dynamic>{
      'id': ?CustodyStats._write_id(instance.id),
      'parentACount': ?CustodyStats._write_parentACount(instance.parentACount),
      'parentBCount': ?CustodyStats._write_parentBCount(instance.parentBCount),
      'otherCount': ?CustodyStats._write_otherCount(instance.otherCount),
      'total': ?CustodyStats._write_total(instance.total),
      'daysInWindow': ?CustodyStats._write_daysInWindow(instance.daysInWindow),
      'pctA': ?CustodyStats._write_pctA(instance.pctA),
      'pctB': ?CustodyStats._write_pctB(instance.pctB),
      'from': ?instance.from,
      'to': ?instance.to,
    };
