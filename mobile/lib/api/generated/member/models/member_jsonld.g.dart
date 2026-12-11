// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberJsonld _$MemberJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'userId',
      'role',
      'isAdmin',
      'rights',
      'self',
    ],
  );
  return MemberJsonld(
    context: !json.containsKey('@context')
        ? null
        : MemberJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: MemberJsonld._presentValue(json, 'id') == null
        ? ""
        : MemberJsonld._read_id2(
            MemberJsonld._presentValue(json, 'id') as Object,
          ),
    userId: MemberJsonld._presentValue(json, 'userId') == null
        ? ""
        : MemberJsonld._read_userId(
            MemberJsonld._presentValue(json, 'userId') as Object,
          ),
    role: MemberJsonld._presentValue(json, 'role') == null
        ? ""
        : MemberJsonld._read_role(
            MemberJsonld._presentValue(json, 'role') as Object,
          ),
    isAdmin: MemberJsonld._presentValue(json, 'isAdmin') == null
        ? false
        : MemberJsonld._read_isAdmin(
            MemberJsonld._presentValue(json, 'isAdmin') as Object,
          ),
    displayColor: json['displayColor'] as String?,
    fullName: json['fullName'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    childId: json['childId'] as String?,
    rights: (json['rights'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    self: MemberJsonld._presentValue(json, 'self') == null
        ? false
        : MemberJsonld._read_self(
            MemberJsonld._presentValue(json, 'self') as Object,
          ),
    partnerMembershipId: json['partnerMembershipId'] as String?,
    partnerName: json['partnerName'] as String?,
    additionalProperties:
        MemberJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : MemberJsonld._readExtras(
            MemberJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MemberJsonldToJson(MemberJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': MemberJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?MemberJsonld._write_id2(instance.id2),
      'userId': ?MemberJsonld._write_userId(instance.userId),
      'role': ?MemberJsonld._write_role(instance.role),
      'isAdmin': ?MemberJsonld._write_isAdmin(instance.isAdmin),
      'displayColor': ?instance.displayColor,
      'fullName': ?instance.fullName,
      'email': ?instance.email,
      'phone': ?instance.phone,
      'childId': ?instance.childId,
      'rights': ?instance.rights,
      'self': ?MemberJsonld._write_self(instance.self),
      'partnerMembershipId': ?instance.partnerMembershipId,
      'partnerName': ?instance.partnerName,
    };
