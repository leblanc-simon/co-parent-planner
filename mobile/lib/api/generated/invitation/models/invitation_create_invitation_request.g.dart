// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_create_invitation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationCreateInvitationRequest _$InvitationCreateInvitationRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['email', 'role'],
    disallowNullValues: const ['role'],
  );
  return InvitationCreateInvitationRequest(
    email: json['email'] as String?,
    role: InvitationCreateInvitationRequest._read_role(json['role']),
    rights: (json['rights'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    isAdmin: json['isAdmin'] as bool?,
    additionalProperties:
        InvitationCreateInvitationRequest._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : InvitationCreateInvitationRequest._readExtras(
            InvitationCreateInvitationRequest._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationCreateInvitationRequestToJson(
  InvitationCreateInvitationRequest instance,
) => <String, dynamic>{
  'email': instance.email,
  'role': ?InvitationCreateInvitationRequest._write_role(instance.role),
  'rights': ?instance.rights,
  'isAdmin': ?instance.isAdmin,
};
