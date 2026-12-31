// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_constraint_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayConstraintJsonld _$HolidayConstraintJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'holidayId',
      'kind',
      'label',
      'startDate',
      'endDate',
      'needsCustody',
    ],
  );
  return HolidayConstraintJsonld(
    context: !json.containsKey('@context')
        ? null
        : HolidayConstraintJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: HolidayConstraintJsonld._presentValue(json, 'id') == null
        ? ""
        : HolidayConstraintJsonld._read_id2(
            HolidayConstraintJsonld._presentValue(json, 'id') as Object,
          ),
    holidayId: HolidayConstraintJsonld._presentValue(json, 'holidayId') == null
        ? ""
        : HolidayConstraintJsonld._read_holidayId(
            HolidayConstraintJsonld._presentValue(json, 'holidayId') as Object,
          ),
    authorMembershipId: json['authorMembershipId'] as String?,
    childId: json['childId'] as String?,
    kind: HolidayConstraintJsonld._presentValue(json, 'kind') == null
        ? "other"
        : HolidayConstraintJsonld._read_kind(
            HolidayConstraintJsonld._presentValue(json, 'kind') as Object,
          ),
    label: HolidayConstraintJsonld._presentValue(json, 'label') == null
        ? ""
        : HolidayConstraintJsonld._read_label(
            HolidayConstraintJsonld._presentValue(json, 'label') as Object,
          ),
    startDate: HolidayConstraintJsonld._presentValue(json, 'startDate') == null
        ? ""
        : HolidayConstraintJsonld._read_startDate(
            HolidayConstraintJsonld._presentValue(json, 'startDate') as Object,
          ),
    endDate: HolidayConstraintJsonld._presentValue(json, 'endDate') == null
        ? ""
        : HolidayConstraintJsonld._read_endDate(
            HolidayConstraintJsonld._presentValue(json, 'endDate') as Object,
          ),
    needsCustody:
        HolidayConstraintJsonld._presentValue(json, 'needsCustody') == null
        ? false
        : HolidayConstraintJsonld._read_needsCustody(
            HolidayConstraintJsonld._presentValue(json, 'needsCustody')
                as Object,
          ),
    additionalProperties:
        HolidayConstraintJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : HolidayConstraintJsonld._readExtras(
            HolidayConstraintJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HolidayConstraintJsonldToJson(
  HolidayConstraintJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': HolidayConstraintJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?HolidayConstraintJsonld._write_id2(instance.id2),
  'holidayId': ?HolidayConstraintJsonld._write_holidayId(instance.holidayId),
  'authorMembershipId': ?instance.authorMembershipId,
  'childId': ?instance.childId,
  'kind': ?HolidayConstraintJsonld._write_kind(instance.kind),
  'label': ?HolidayConstraintJsonld._write_label(instance.label),
  'startDate': ?HolidayConstraintJsonld._write_startDate(instance.startDate),
  'endDate': ?HolidayConstraintJsonld._write_endDate(instance.endDate),
  'needsCustody': ?HolidayConstraintJsonld._write_needsCustody(
    instance.needsCustody,
  ),
};
