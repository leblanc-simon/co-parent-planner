// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_access.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildAccess _$ChildAccessFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'membershipId',
      'name',
      'role',
      'level',
      'isOwnProfile',
    ],
  );
  return ChildAccess(
    membershipId: ChildAccess._presentValue(json, 'membershipId') == null
        ? ""
        : ChildAccess._read_membershipId(
            ChildAccess._presentValue(json, 'membershipId') as Object,
          ),
    name: ChildAccess._presentValue(json, 'name') == null
        ? ""
        : ChildAccess._read_name(
            ChildAccess._presentValue(json, 'name') as Object,
          ),
    role: ChildAccess._presentValue(json, 'role') == null
        ? ""
        : ChildAccess._read_role(
            ChildAccess._presentValue(json, 'role') as Object,
          ),
    level: ChildAccess._presentValue(json, 'level') == null
        ? ""
        : ChildAccess._read_level(
            ChildAccess._presentValue(json, 'level') as Object,
          ),
    isOwnProfile: ChildAccess._presentValue(json, 'isOwnProfile') == null
        ? false
        : ChildAccess._read_isOwnProfile(
            ChildAccess._presentValue(json, 'isOwnProfile') as Object,
          ),
    displayColor: json['displayColor'] as String?,
    additionalProperties:
        ChildAccess._extras(json, 'additionalProperties') == null
        ? const {}
        : ChildAccess._readExtras(
            ChildAccess._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChildAccessToJson(ChildAccess instance) =>
    <String, dynamic>{
      'membershipId': ?ChildAccess._write_membershipId(instance.membershipId),
      'name': ?ChildAccess._write_name(instance.name),
      'role': ?ChildAccess._write_role(instance.role),
      'level': ?ChildAccess._write_level(instance.level),
      'isOwnProfile': ?ChildAccess._write_isOwnProfile(instance.isOwnProfile),
      'displayColor': ?instance.displayColor,
    };
