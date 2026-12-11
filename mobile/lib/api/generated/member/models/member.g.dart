// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Member _$MemberFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'userId',
      'role',
      'isAdmin',
      'rights',
      'self',
    ],
  );
  return Member(
    id: Member._presentValue(json, 'id') == null
        ? ""
        : Member._read_id(Member._presentValue(json, 'id') as Object),
    userId: Member._presentValue(json, 'userId') == null
        ? ""
        : Member._read_userId(Member._presentValue(json, 'userId') as Object),
    role: Member._presentValue(json, 'role') == null
        ? ""
        : Member._read_role(Member._presentValue(json, 'role') as Object),
    isAdmin: Member._presentValue(json, 'isAdmin') == null
        ? false
        : Member._read_isAdmin(Member._presentValue(json, 'isAdmin') as Object),
    displayColor: json['displayColor'] as String?,
    fullName: json['fullName'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    childId: json['childId'] as String?,
    rights: (json['rights'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    self: Member._presentValue(json, 'self') == null
        ? false
        : Member._read_self(Member._presentValue(json, 'self') as Object),
    partnerMembershipId: json['partnerMembershipId'] as String?,
    partnerName: json['partnerName'] as String?,
    additionalProperties: Member._extras(json, 'additionalProperties') == null
        ? const {}
        : Member._readExtras(Member._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'id': ?Member._write_id(instance.id),
  'userId': ?Member._write_userId(instance.userId),
  'role': ?Member._write_role(instance.role),
  'isAdmin': ?Member._write_isAdmin(instance.isAdmin),
  'displayColor': ?instance.displayColor,
  'fullName': ?instance.fullName,
  'email': ?instance.email,
  'phone': ?instance.phone,
  'childId': ?instance.childId,
  'rights': ?instance.rights,
  'self': ?Member._write_self(instance.self),
  'partnerMembershipId': ?instance.partnerMembershipId,
  'partnerName': ?instance.partnerName,
};
