// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyDay _$CustodyDayFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['date', 'source', 'segments']);
  return CustodyDay(
    date: CustodyDay._presentValue(json, 'date') == null
        ? ""
        : CustodyDay._read_date(
            CustodyDay._presentValue(json, 'date') as Object,
          ),
    parentMembershipId: json['parentMembershipId'] as String?,
    source: CustodyDay._presentValue(json, 'source') == null
        ? ""
        : CustodyDay._read_source(
            CustodyDay._presentValue(json, 'source') as Object,
          ),
    segments: (json['segments'] as List<dynamic>?)
        ?.map((e) => CustodyDaySegmentsItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        CustodyDay._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyDay._readExtras(
            CustodyDay._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyDayToJson(CustodyDay instance) =>
    <String, dynamic>{
      'date': ?CustodyDay._write_date(instance.date),
      'parentMembershipId': ?instance.parentMembershipId,
      'source': ?CustodyDay._write_source(instance.source),
      'segments': ?instance.segments?.map((e) => e.toJson()).toList(),
    };
