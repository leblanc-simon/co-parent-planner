// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Invitation _$InvitationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'email',
      'role',
      'proposedRights',
      'proposedAdmin',
      'status',
    ],
  );
  return Invitation(
    id: Invitation._presentValue(json, 'id') == null
        ? ""
        : Invitation._read_id(Invitation._presentValue(json, 'id') as Object),
    email: Invitation._presentValue(json, 'email') == null
        ? ""
        : Invitation._read_email(
            Invitation._presentValue(json, 'email') as Object,
          ),
    role: Invitation._presentValue(json, 'role') == null
        ? ""
        : Invitation._read_role(
            Invitation._presentValue(json, 'role') as Object,
          ),
    proposedRights: (json['proposedRights'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    proposedAdmin: Invitation._presentValue(json, 'proposedAdmin') == null
        ? false
        : Invitation._read_proposedAdmin(
            Invitation._presentValue(json, 'proposedAdmin') as Object,
          ),
    status: Invitation._presentValue(json, 'status') == null
        ? ""
        : Invitation._read_status(
            Invitation._presentValue(json, 'status') as Object,
          ),
    expiresAt: json['expiresAt'] as String?,
    createdAt: json['createdAt'] as String?,
    additionalProperties:
        Invitation._extras(json, 'additionalProperties') == null
        ? const {}
        : Invitation._readExtras(
            Invitation._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InvitationToJson(Invitation instance) =>
    <String, dynamic>{
      'id': ?Invitation._write_id(instance.id),
      'email': ?Invitation._write_email(instance.email),
      'role': ?Invitation._write_role(instance.role),
      'proposedRights': ?instance.proposedRights,
      'proposedAdmin': ?Invitation._write_proposedAdmin(instance.proposedAdmin),
      'status': ?Invitation._write_status(instance.status),
      'expiresAt': ?instance.expiresAt,
      'createdAt': ?instance.createdAt,
    };
