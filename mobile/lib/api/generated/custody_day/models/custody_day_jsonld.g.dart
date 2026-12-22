// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_day_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyDayJsonld _$CustodyDayJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'date', 'source', 'segments'],
  );
  return CustodyDayJsonld(
    context: !json.containsKey('@context')
        ? null
        : CustodyDayJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    date: CustodyDayJsonld._presentValue(json, 'date') == null
        ? ""
        : CustodyDayJsonld._read_date(
            CustodyDayJsonld._presentValue(json, 'date') as Object,
          ),
    parentMembershipId: json['parentMembershipId'] as String?,
    source: CustodyDayJsonld._presentValue(json, 'source') == null
        ? ""
        : CustodyDayJsonld._read_source(
            CustodyDayJsonld._presentValue(json, 'source') as Object,
          ),
    segments: (json['segments'] as List<dynamic>?)
        ?.map(
          (e) =>
              CustodyDayJsonldSegmentsItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    additionalProperties:
        CustodyDayJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyDayJsonld._readExtras(
            CustodyDayJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyDayJsonldToJson(CustodyDayJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': CustodyDayJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'date': ?CustodyDayJsonld._write_date(instance.date),
      'parentMembershipId': ?instance.parentMembershipId,
      'source': ?CustodyDayJsonld._write_source(instance.source),
      'segments': ?instance.segments?.map((e) => e.toJson()).toList(),
    };
