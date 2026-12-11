// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_update_family_request_json_merge_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilyUpdateFamilyRequestJsonMergePatch
_$FamilyUpdateFamilyRequestJsonMergePatchFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['type', 'schoolZone']);
  return FamilyUpdateFamilyRequestJsonMergePatch(
    name: json['name'] as String?,
    type: FamilyUpdateFamilyRequestJsonMergePatch._read_type(json['type']),
    timezone: json['timezone'] as String?,
    schoolZone: FamilyUpdateFamilyRequestJsonMergePatch._read_schoolZone(
      json['schoolZone'],
    ),
    academy: json['academy'] as String?,
    expensesEnabled: json['expensesEnabled'] as bool?,
    handoverWeekday:
        FamilyUpdateFamilyRequestJsonMergePatch._read_handoverWeekday(
          json['handoverWeekday'],
        ),
    handoverTime: json['handoverTime'] as String?,
    additionalProperties:
        FamilyUpdateFamilyRequestJsonMergePatch._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : FamilyUpdateFamilyRequestJsonMergePatch._readExtras(
            FamilyUpdateFamilyRequestJsonMergePatch._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$FamilyUpdateFamilyRequestJsonMergePatchToJson(
  FamilyUpdateFamilyRequestJsonMergePatch instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'type': ?FamilyUpdateFamilyRequestJsonMergePatch._write_type(instance.type),
  'timezone': ?instance.timezone,
  'schoolZone': ?FamilyUpdateFamilyRequestJsonMergePatch._write_schoolZone(
    instance.schoolZone,
  ),
  'academy': ?instance.academy,
  'expensesEnabled': ?instance.expensesEnabled,
  'handoverWeekday':
      ?FamilyUpdateFamilyRequestJsonMergePatch._write_handoverWeekday(
        instance.handoverWeekday,
      ),
  'handoverTime': ?instance.handoverTime,
};
