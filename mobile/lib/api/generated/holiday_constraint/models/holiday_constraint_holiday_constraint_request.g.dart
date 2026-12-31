// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_constraint_holiday_constraint_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayConstraintHolidayConstraintRequest
_$HolidayConstraintHolidayConstraintRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['kind', 'needsCustody']);
  return HolidayConstraintHolidayConstraintRequest(
    label: json['label'] as String?,
    kind:
        HolidayConstraintHolidayConstraintRequest._presentValue(json, 'kind') ==
            null
        ? "other"
        : HolidayConstraintHolidayConstraintRequest._read_kind(
            HolidayConstraintHolidayConstraintRequest._presentValue(
              json,
              'kind',
            ) as Object,
          ),
    childId: json['childId'] as String?,
    startDate: json['startDate'] as String?,
    endDate: json['endDate'] as String?,
    needsCustody:
        HolidayConstraintHolidayConstraintRequest._presentValue(
              json,
              'needsCustody',
            ) ==
            null
        ? false
        : HolidayConstraintHolidayConstraintRequest._read_needsCustody(
            HolidayConstraintHolidayConstraintRequest._presentValue(
              json,
              'needsCustody',
            ) as Object,
          ),
    additionalProperties:
        HolidayConstraintHolidayConstraintRequest._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : HolidayConstraintHolidayConstraintRequest._readExtras(
            HolidayConstraintHolidayConstraintRequest._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$HolidayConstraintHolidayConstraintRequestToJson(
  HolidayConstraintHolidayConstraintRequest instance,
) => <String, dynamic>{
  'label': ?instance.label,
  'kind': ?HolidayConstraintHolidayConstraintRequest._write_kind(instance.kind),
  'childId': ?instance.childId,
  'startDate': ?instance.startDate,
  'endDate': ?instance.endDate,
  'needsCustody':
      ?HolidayConstraintHolidayConstraintRequest._write_needsCustody(
        instance.needsCustody,
      ),
};
