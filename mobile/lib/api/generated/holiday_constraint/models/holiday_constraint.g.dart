// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_constraint.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayConstraint _$HolidayConstraintFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'holidayId',
      'kind',
      'label',
      'startDate',
      'endDate',
      'needsCustody',
    ],
  );
  return HolidayConstraint(
    id: HolidayConstraint._presentValue(json, 'id') == null
        ? ""
        : HolidayConstraint._read_id(
            HolidayConstraint._presentValue(json, 'id') as Object,
          ),
    holidayId: HolidayConstraint._presentValue(json, 'holidayId') == null
        ? ""
        : HolidayConstraint._read_holidayId(
            HolidayConstraint._presentValue(json, 'holidayId') as Object,
          ),
    authorMembershipId: json['authorMembershipId'] as String?,
    childId: json['childId'] as String?,
    kind: HolidayConstraint._presentValue(json, 'kind') == null
        ? "other"
        : HolidayConstraint._read_kind(
            HolidayConstraint._presentValue(json, 'kind') as Object,
          ),
    label: HolidayConstraint._presentValue(json, 'label') == null
        ? ""
        : HolidayConstraint._read_label(
            HolidayConstraint._presentValue(json, 'label') as Object,
          ),
    startDate: HolidayConstraint._presentValue(json, 'startDate') == null
        ? ""
        : HolidayConstraint._read_startDate(
            HolidayConstraint._presentValue(json, 'startDate') as Object,
          ),
    endDate: HolidayConstraint._presentValue(json, 'endDate') == null
        ? ""
        : HolidayConstraint._read_endDate(
            HolidayConstraint._presentValue(json, 'endDate') as Object,
          ),
    needsCustody: HolidayConstraint._presentValue(json, 'needsCustody') == null
        ? false
        : HolidayConstraint._read_needsCustody(
            HolidayConstraint._presentValue(json, 'needsCustody') as Object,
          ),
    additionalProperties:
        HolidayConstraint._extras(json, 'additionalProperties') == null
        ? const {}
        : HolidayConstraint._readExtras(
            HolidayConstraint._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HolidayConstraintToJson(
  HolidayConstraint instance,
) => <String, dynamic>{
  'id': ?HolidayConstraint._write_id(instance.id),
  'holidayId': ?HolidayConstraint._write_holidayId(instance.holidayId),
  'authorMembershipId': ?instance.authorMembershipId,
  'childId': ?instance.childId,
  'kind': ?HolidayConstraint._write_kind(instance.kind),
  'label': ?HolidayConstraint._write_label(instance.label),
  'startDate': ?HolidayConstraint._write_startDate(instance.startDate),
  'endDate': ?HolidayConstraint._write_endDate(instance.endDate),
  'needsCustody': ?HolidayConstraint._write_needsCustody(instance.needsCustody),
};
