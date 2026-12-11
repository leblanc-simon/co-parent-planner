// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_update_membership_request_json_merge_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberUpdateMembershipRequestJsonMergePatch
_$MemberUpdateMembershipRequestJsonMergePatchFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['role']);
  return MemberUpdateMembershipRequestJsonMergePatch(
    role: MemberUpdateMembershipRequestJsonMergePatch._read_role(json['role']),
    isAdmin: json['isAdmin'] as bool?,
    rights: (json['rights'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    displayColor: json['displayColor'] as String?,
    partnerMembershipId: json['partnerMembershipId'] as String?,
    additionalProperties:
        MemberUpdateMembershipRequestJsonMergePatch._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : MemberUpdateMembershipRequestJsonMergePatch._readExtras(
            MemberUpdateMembershipRequestJsonMergePatch._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$MemberUpdateMembershipRequestJsonMergePatchToJson(
  MemberUpdateMembershipRequestJsonMergePatch instance,
) => <String, dynamic>{
  'role': ?MemberUpdateMembershipRequestJsonMergePatch._write_role(
    instance.role,
  ),
  'isAdmin': ?instance.isAdmin,
  'rights': ?instance.rights,
  'displayColor': ?instance.displayColor,
  'partnerMembershipId': ?instance.partnerMembershipId,
};
