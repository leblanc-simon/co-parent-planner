// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_pattern.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyPattern _$CustodyPatternFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'kind',
      'handoverWeekday',
      'handoverTime',
      'dayStartTime',
      'settings',
    ],
  );
  return CustodyPattern(
    id: CustodyPattern._presentValue(json, 'id') == null
        ? ""
        : CustodyPattern._read_id(
            CustodyPattern._presentValue(json, 'id') as Object,
          ),
    kind: CustodyPattern._presentValue(json, 'kind') == null
        ? ""
        : CustodyPattern._read_kind(
            CustodyPattern._presentValue(json, 'kind') as Object,
          ),
    anchorDate: json['anchorDate'] as String?,
    handoverWeekday:
        CustodyPattern._presentValue(json, 'handoverWeekday') == null
        ? 0
        : CustodyPattern._read_handoverWeekday(
            CustodyPattern._presentValue(json, 'handoverWeekday') as Object,
          ),
    handoverTime: CustodyPattern._presentValue(json, 'handoverTime') == null
        ? ""
        : CustodyPattern._read_handoverTime(
            CustodyPattern._presentValue(json, 'handoverTime') as Object,
          ),
    dayStartTime: CustodyPattern._presentValue(json, 'dayStartTime') == null
        ? ""
        : CustodyPattern._read_dayStartTime(
            CustodyPattern._presentValue(json, 'dayStartTime') as Object,
          ),
    customPattern: (json['customPattern'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    settings: json['settings'] as Map<String, dynamic>?,
    parentAMembershipId: json['parentAMembershipId'] as String?,
    parentBMembershipId: json['parentBMembershipId'] as String?,
    additionalProperties:
        CustodyPattern._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyPattern._readExtras(
            CustodyPattern._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyPatternToJson(
  CustodyPattern instance,
) => <String, dynamic>{
  'id': ?CustodyPattern._write_id(instance.id),
  'kind': ?CustodyPattern._write_kind(instance.kind),
  'anchorDate': ?instance.anchorDate,
  'handoverWeekday': ?CustodyPattern._write_handoverWeekday(
    instance.handoverWeekday,
  ),
  'handoverTime': ?CustodyPattern._write_handoverTime(instance.handoverTime),
  'dayStartTime': ?CustodyPattern._write_dayStartTime(instance.dayStartTime),
  'customPattern': ?instance.customPattern,
  'settings': ?instance.settings,
  'parentAMembershipId': ?instance.parentAMembershipId,
  'parentBMembershipId': ?instance.parentBMembershipId,
};
