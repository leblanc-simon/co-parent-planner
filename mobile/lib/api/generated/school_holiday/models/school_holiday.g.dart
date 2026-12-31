// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'school_holiday.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SchoolHoliday _$SchoolHolidayFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['id', 'label', 'startDate', 'endDate', 'source'],
  );
  return SchoolHoliday(
    id: SchoolHoliday._presentValue(json, 'id') == null
        ? ""
        : SchoolHoliday._read_id(
            SchoolHoliday._presentValue(json, 'id') as Object,
          ),
    label: SchoolHoliday._presentValue(json, 'label') == null
        ? ""
        : SchoolHoliday._read_label(
            SchoolHoliday._presentValue(json, 'label') as Object,
          ),
    startDate: SchoolHoliday._presentValue(json, 'startDate') == null
        ? ""
        : SchoolHoliday._read_startDate(
            SchoolHoliday._presentValue(json, 'startDate') as Object,
          ),
    endDate: SchoolHoliday._presentValue(json, 'endDate') == null
        ? ""
        : SchoolHoliday._read_endDate(
            SchoolHoliday._presentValue(json, 'endDate') as Object,
          ),
    zone: json['zone'] as String?,
    academy: json['academy'] as String?,
    schoolYear: json['schoolYear'] as String?,
    source: SchoolHoliday._presentValue(json, 'source') == null
        ? ""
        : SchoolHoliday._read_source(
            SchoolHoliday._presentValue(json, 'source') as Object,
          ),
    ruleKind: json['ruleKind'] as String?,
    ruleParams: json['ruleParams'] as Map<String, dynamic>?,
    planState: json['planState'] as String?,
    additionalProperties:
        SchoolHoliday._extras(json, 'additionalProperties') == null
        ? const {}
        : SchoolHoliday._readExtras(
            SchoolHoliday._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SchoolHolidayToJson(SchoolHoliday instance) =>
    <String, dynamic>{
      'id': ?SchoolHoliday._write_id(instance.id),
      'label': ?SchoolHoliday._write_label(instance.label),
      'startDate': ?SchoolHoliday._write_startDate(instance.startDate),
      'endDate': ?SchoolHoliday._write_endDate(instance.endDate),
      'zone': ?instance.zone,
      'academy': ?instance.academy,
      'schoolYear': ?instance.schoolYear,
      'source': ?SchoolHoliday._write_source(instance.source),
      'ruleKind': ?instance.ruleKind,
      'ruleParams': ?instance.ruleParams,
      'planState': ?instance.planState,
    };
