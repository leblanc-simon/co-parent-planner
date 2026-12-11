// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_pattern_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyPatternJsonld _$CustodyPatternJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'kind',
      'handoverWeekday',
      'handoverTime',
      'dayStartTime',
      'settings',
    ],
  );
  return CustodyPatternJsonld(
    context: !json.containsKey('@context')
        ? null
        : CustodyPatternJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: CustodyPatternJsonld._presentValue(json, 'id') == null
        ? ""
        : CustodyPatternJsonld._read_id2(
            CustodyPatternJsonld._presentValue(json, 'id') as Object,
          ),
    kind: CustodyPatternJsonld._presentValue(json, 'kind') == null
        ? ""
        : CustodyPatternJsonld._read_kind(
            CustodyPatternJsonld._presentValue(json, 'kind') as Object,
          ),
    anchorDate: json['anchorDate'] as String?,
    handoverWeekday:
        CustodyPatternJsonld._presentValue(json, 'handoverWeekday') == null
        ? 0
        : CustodyPatternJsonld._read_handoverWeekday(
            CustodyPatternJsonld._presentValue(json, 'handoverWeekday')
                as Object,
          ),
    handoverTime:
        CustodyPatternJsonld._presentValue(json, 'handoverTime') == null
        ? ""
        : CustodyPatternJsonld._read_handoverTime(
            CustodyPatternJsonld._presentValue(json, 'handoverTime') as Object,
          ),
    dayStartTime:
        CustodyPatternJsonld._presentValue(json, 'dayStartTime') == null
        ? ""
        : CustodyPatternJsonld._read_dayStartTime(
            CustodyPatternJsonld._presentValue(json, 'dayStartTime') as Object,
          ),
    customPattern: (json['customPattern'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    settings: json['settings'] as Map<String, dynamic>?,
    parentAMembershipId: json['parentAMembershipId'] as String?,
    parentBMembershipId: json['parentBMembershipId'] as String?,
    additionalProperties:
        CustodyPatternJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyPatternJsonld._readExtras(
            CustodyPatternJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyPatternJsonldToJson(
  CustodyPatternJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': CustodyPatternJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?CustodyPatternJsonld._write_id2(instance.id2),
  'kind': ?CustodyPatternJsonld._write_kind(instance.kind),
  'anchorDate': ?instance.anchorDate,
  'handoverWeekday': ?CustodyPatternJsonld._write_handoverWeekday(
    instance.handoverWeekday,
  ),
  'handoverTime': ?CustodyPatternJsonld._write_handoverTime(
    instance.handoverTime,
  ),
  'dayStartTime': ?CustodyPatternJsonld._write_dayStartTime(
    instance.dayStartTime,
  ),
  'customPattern': ?instance.customPattern,
  'settings': ?instance.settings,
  'parentAMembershipId': ?instance.parentAMembershipId,
  'parentBMembershipId': ?instance.parentBMembershipId,
};
