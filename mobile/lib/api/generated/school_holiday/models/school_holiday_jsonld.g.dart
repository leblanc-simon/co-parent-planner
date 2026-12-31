// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'school_holiday_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SchoolHolidayJsonld _$SchoolHolidayJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'label',
      'startDate',
      'endDate',
      'source',
    ],
  );
  return SchoolHolidayJsonld(
    context: !json.containsKey('@context')
        ? null
        : SchoolHolidayJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: SchoolHolidayJsonld._presentValue(json, 'id') == null
        ? ""
        : SchoolHolidayJsonld._read_id2(
            SchoolHolidayJsonld._presentValue(json, 'id') as Object,
          ),
    label: SchoolHolidayJsonld._presentValue(json, 'label') == null
        ? ""
        : SchoolHolidayJsonld._read_label(
            SchoolHolidayJsonld._presentValue(json, 'label') as Object,
          ),
    startDate: SchoolHolidayJsonld._presentValue(json, 'startDate') == null
        ? ""
        : SchoolHolidayJsonld._read_startDate(
            SchoolHolidayJsonld._presentValue(json, 'startDate') as Object,
          ),
    endDate: SchoolHolidayJsonld._presentValue(json, 'endDate') == null
        ? ""
        : SchoolHolidayJsonld._read_endDate(
            SchoolHolidayJsonld._presentValue(json, 'endDate') as Object,
          ),
    zone: json['zone'] as String?,
    academy: json['academy'] as String?,
    schoolYear: json['schoolYear'] as String?,
    source: SchoolHolidayJsonld._presentValue(json, 'source') == null
        ? ""
        : SchoolHolidayJsonld._read_source(
            SchoolHolidayJsonld._presentValue(json, 'source') as Object,
          ),
    ruleKind: json['ruleKind'] as String?,
    ruleParams: json['ruleParams'] as Map<String, dynamic>?,
    planState: json['planState'] as String?,
    additionalProperties:
        SchoolHolidayJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : SchoolHolidayJsonld._readExtras(
            SchoolHolidayJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SchoolHolidayJsonldToJson(
  SchoolHolidayJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': SchoolHolidayJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?SchoolHolidayJsonld._write_id2(instance.id2),
  'label': ?SchoolHolidayJsonld._write_label(instance.label),
  'startDate': ?SchoolHolidayJsonld._write_startDate(instance.startDate),
  'endDate': ?SchoolHolidayJsonld._write_endDate(instance.endDate),
  'zone': ?instance.zone,
  'academy': ?instance.academy,
  'schoolYear': ?instance.schoolYear,
  'source': ?SchoolHolidayJsonld._write_source(instance.source),
  'ruleKind': ?instance.ruleKind,
  'ruleParams': ?instance.ruleParams,
  'planState': ?instance.planState,
};
