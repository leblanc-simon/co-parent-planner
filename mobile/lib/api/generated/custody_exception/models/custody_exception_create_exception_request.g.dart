// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_exception_create_exception_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyExceptionCreateExceptionRequest
_$CustodyExceptionCreateExceptionRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['startDate', 'endDate', 'parentMembershipId'],
  );
  return CustodyExceptionCreateExceptionRequest(
    startDate: json['startDate'] as String?,
    endDate: json['endDate'] as String?,
    startTime: json['startTime'] as String?,
    endTime: json['endTime'] as String?,
    parentMembershipId: json['parentMembershipId'] as String?,
    reason: json['reason'] as String?,
    additionalProperties:
        CustodyExceptionCreateExceptionRequest._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : CustodyExceptionCreateExceptionRequest._readExtras(
            CustodyExceptionCreateExceptionRequest._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$CustodyExceptionCreateExceptionRequestToJson(
  CustodyExceptionCreateExceptionRequest instance,
) => <String, dynamic>{
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'startTime': ?instance.startTime,
  'endTime': ?instance.endTime,
  'parentMembershipId': instance.parentMembershipId,
  'reason': ?instance.reason,
};
