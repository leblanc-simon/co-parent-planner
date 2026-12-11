// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilyJsonld _$FamilyJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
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
  return FamilyJsonld(
    context: !json.containsKey('@context')
        ? null
        : FamilyJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: FamilyJsonld._presentValue(json, 'id') == null
        ? ""
        : FamilyJsonld._read_id2(
            FamilyJsonld._presentValue(json, 'id') as Object,
          ),
    name: FamilyJsonld._presentValue(json, 'name') == null
        ? ""
        : FamilyJsonld._read_name(
            FamilyJsonld._presentValue(json, 'name') as Object,
          ),
    type2: FamilyJsonld._presentValue(json, 'type') == null
        ? ""
        : FamilyJsonld._read_type2(
            FamilyJsonld._presentValue(json, 'type') as Object,
          ),
    timezone: FamilyJsonld._presentValue(json, 'timezone') == null
        ? ""
        : FamilyJsonld._read_timezone(
            FamilyJsonld._presentValue(json, 'timezone') as Object,
          ),
    schoolZone: json['schoolZone'] as String?,
    academy: json['academy'] as String?,
    expensesEnabled: FamilyJsonld._presentValue(json, 'expensesEnabled') == null
        ? false
        : FamilyJsonld._read_expensesEnabled(
            FamilyJsonld._presentValue(json, 'expensesEnabled') as Object,
          ),
    hasCustody: FamilyJsonld._presentValue(json, 'hasCustody') == null
        ? false
        : FamilyJsonld._read_hasCustody(
            FamilyJsonld._presentValue(json, 'hasCustody') as Object,
          ),
    handoverWeekday: FamilyJsonld._read_handoverWeekday(
      json['handoverWeekday'],
    ),
    handoverTime: json['handoverTime'] as String?,
    role: FamilyJsonld._presentValue(json, 'role') == null
        ? ""
        : FamilyJsonld._read_role(
            FamilyJsonld._presentValue(json, 'role') as Object,
          ),
    isAdmin: FamilyJsonld._presentValue(json, 'isAdmin') == null
        ? false
        : FamilyJsonld._read_isAdmin(
            FamilyJsonld._presentValue(json, 'isAdmin') as Object,
          ),
    additionalProperties:
        FamilyJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : FamilyJsonld._readExtras(
            FamilyJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FamilyJsonldToJson(FamilyJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': FamilyJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?FamilyJsonld._write_id2(instance.id2),
      'name': ?FamilyJsonld._write_name(instance.name),
      'type': ?FamilyJsonld._write_type2(instance.type2),
      'timezone': ?FamilyJsonld._write_timezone(instance.timezone),
      'schoolZone': ?instance.schoolZone,
      'academy': ?instance.academy,
      'expensesEnabled': ?FamilyJsonld._write_expensesEnabled(
        instance.expensesEnabled,
      ),
      'hasCustody': ?FamilyJsonld._write_hasCustody(instance.hasCustody),
      'handoverWeekday': ?FamilyJsonld._write_handoverWeekday(
        instance.handoverWeekday,
      ),
      'handoverTime': ?instance.handoverTime,
      'role': ?FamilyJsonld._write_role(instance.role),
      'isAdmin': ?FamilyJsonld._write_isAdmin(instance.isAdmin),
    };
