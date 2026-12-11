// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_access_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildAccessJsonld _$ChildAccessJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'membershipId',
      'name',
      'role',
      'level',
      'isOwnProfile',
    ],
  );
  return ChildAccessJsonld(
    context: !json.containsKey('@context')
        ? null
        : ChildAccessJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    membershipId: ChildAccessJsonld._presentValue(json, 'membershipId') == null
        ? ""
        : ChildAccessJsonld._read_membershipId(
            ChildAccessJsonld._presentValue(json, 'membershipId') as Object,
          ),
    name: ChildAccessJsonld._presentValue(json, 'name') == null
        ? ""
        : ChildAccessJsonld._read_name(
            ChildAccessJsonld._presentValue(json, 'name') as Object,
          ),
    role: ChildAccessJsonld._presentValue(json, 'role') == null
        ? ""
        : ChildAccessJsonld._read_role(
            ChildAccessJsonld._presentValue(json, 'role') as Object,
          ),
    level: ChildAccessJsonld._presentValue(json, 'level') == null
        ? ""
        : ChildAccessJsonld._read_level(
            ChildAccessJsonld._presentValue(json, 'level') as Object,
          ),
    isOwnProfile: ChildAccessJsonld._presentValue(json, 'isOwnProfile') == null
        ? false
        : ChildAccessJsonld._read_isOwnProfile(
            ChildAccessJsonld._presentValue(json, 'isOwnProfile') as Object,
          ),
    displayColor: json['displayColor'] as String?,
    additionalProperties:
        ChildAccessJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : ChildAccessJsonld._readExtras(
            ChildAccessJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChildAccessJsonldToJson(
  ChildAccessJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ChildAccessJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'membershipId': ?ChildAccessJsonld._write_membershipId(instance.membershipId),
  'name': ?ChildAccessJsonld._write_name(instance.name),
  'role': ?ChildAccessJsonld._write_role(instance.role),
  'level': ?ChildAccessJsonld._write_level(instance.level),
  'isOwnProfile': ?ChildAccessJsonld._write_isOwnProfile(instance.isOwnProfile),
  'displayColor': ?instance.displayColor,
};
