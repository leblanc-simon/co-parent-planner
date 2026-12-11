// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Family _$FamilyFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'name',
      'type',
      'timezone',
      'expensesEnabled',
      'hasCustody',
      'role',
      'isAdmin',
    ],
  );
  return Family(
    id: Family._presentValue(json, 'id') == null
        ? ""
        : Family._read_id(Family._presentValue(json, 'id') as Object),
    name: Family._presentValue(json, 'name') == null
        ? ""
        : Family._read_name(Family._presentValue(json, 'name') as Object),
    type: Family._presentValue(json, 'type') == null
        ? ""
        : Family._read_type(Family._presentValue(json, 'type') as Object),
    timezone: Family._presentValue(json, 'timezone') == null
        ? ""
        : Family._read_timezone(
            Family._presentValue(json, 'timezone') as Object,
          ),
    schoolZone: json['schoolZone'] as String?,
    academy: json['academy'] as String?,
    expensesEnabled: Family._presentValue(json, 'expensesEnabled') == null
        ? false
        : Family._read_expensesEnabled(
            Family._presentValue(json, 'expensesEnabled') as Object,
          ),
    hasCustody: Family._presentValue(json, 'hasCustody') == null
        ? false
        : Family._read_hasCustody(
            Family._presentValue(json, 'hasCustody') as Object,
          ),
    handoverWeekday: Family._read_handoverWeekday(json['handoverWeekday']),
    handoverTime: json['handoverTime'] as String?,
    role: Family._presentValue(json, 'role') == null
        ? ""
        : Family._read_role(Family._presentValue(json, 'role') as Object),
    isAdmin: Family._presentValue(json, 'isAdmin') == null
        ? false
        : Family._read_isAdmin(Family._presentValue(json, 'isAdmin') as Object),
    additionalProperties: Family._extras(json, 'additionalProperties') == null
        ? const {}
        : Family._readExtras(Family._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$FamilyToJson(Family instance) => <String, dynamic>{
  'id': ?Family._write_id(instance.id),
  'name': ?Family._write_name(instance.name),
  'type': ?Family._write_type(instance.type),
  'timezone': ?Family._write_timezone(instance.timezone),
  'schoolZone': ?instance.schoolZone,
  'academy': ?instance.academy,
  'expensesEnabled': ?Family._write_expensesEnabled(instance.expensesEnabled),
  'hasCustody': ?Family._write_hasCustody(instance.hasCustody),
  'handoverWeekday': ?Family._write_handoverWeekday(instance.handoverWeekday),
  'handoverTime': ?instance.handoverTime,
  'role': ?Family._write_role(instance.role),
  'isAdmin': ?Family._write_isAdmin(instance.isAdmin),
};
