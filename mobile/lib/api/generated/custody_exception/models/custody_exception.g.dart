// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_exception.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyException _$CustodyExceptionFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['id', 'startDate', 'endDate']);
  return CustodyException(
    id: CustodyException._presentValue(json, 'id') == null
        ? ""
        : CustodyException._read_id(
            CustodyException._presentValue(json, 'id') as Object,
          ),
    startDate: CustodyException._presentValue(json, 'startDate') == null
        ? ""
        : CustodyException._read_startDate(
            CustodyException._presentValue(json, 'startDate') as Object,
          ),
    endDate: CustodyException._presentValue(json, 'endDate') == null
        ? ""
        : CustodyException._read_endDate(
            CustodyException._presentValue(json, 'endDate') as Object,
          ),
    startTime: json['startTime'] as String?,
    endTime: json['endTime'] as String?,
    parentMembershipId: json['parentMembershipId'] as String?,
    reason: json['reason'] as String?,
    additionalProperties:
        CustodyException._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyException._readExtras(
            CustodyException._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyExceptionToJson(CustodyException instance) =>
    <String, dynamic>{
      'id': ?CustodyException._write_id(instance.id),
      'startDate': ?CustodyException._write_startDate(instance.startDate),
      'endDate': ?CustodyException._write_endDate(instance.endDate),
      'startTime': ?instance.startTime,
      'endTime': ?instance.endTime,
      'parentMembershipId': ?instance.parentMembershipId,
      'reason': ?instance.reason,
    };
