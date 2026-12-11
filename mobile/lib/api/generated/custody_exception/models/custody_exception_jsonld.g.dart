// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_exception_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyExceptionJsonld _$CustodyExceptionJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'id', 'startDate', 'endDate'],
  );
  return CustodyExceptionJsonld(
    context: !json.containsKey('@context')
        ? null
        : CustodyExceptionJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: CustodyExceptionJsonld._presentValue(json, 'id') == null
        ? ""
        : CustodyExceptionJsonld._read_id2(
            CustodyExceptionJsonld._presentValue(json, 'id') as Object,
          ),
    startDate: CustodyExceptionJsonld._presentValue(json, 'startDate') == null
        ? ""
        : CustodyExceptionJsonld._read_startDate(
            CustodyExceptionJsonld._presentValue(json, 'startDate') as Object,
          ),
    endDate: CustodyExceptionJsonld._presentValue(json, 'endDate') == null
        ? ""
        : CustodyExceptionJsonld._read_endDate(
            CustodyExceptionJsonld._presentValue(json, 'endDate') as Object,
          ),
    startTime: json['startTime'] as String?,
    endTime: json['endTime'] as String?,
    parentMembershipId: json['parentMembershipId'] as String?,
    reason: json['reason'] as String?,
    additionalProperties:
        CustodyExceptionJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyExceptionJsonld._readExtras(
            CustodyExceptionJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyExceptionJsonldToJson(
  CustodyExceptionJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': CustodyExceptionJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?CustodyExceptionJsonld._write_id2(instance.id2),
  'startDate': ?CustodyExceptionJsonld._write_startDate(instance.startDate),
  'endDate': ?CustodyExceptionJsonld._write_endDate(instance.endDate),
  'startTime': ?instance.startTime,
  'endTime': ?instance.endTime,
  'parentMembershipId': ?instance.parentMembershipId,
  'reason': ?instance.reason,
};
