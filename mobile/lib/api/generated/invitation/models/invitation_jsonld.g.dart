// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationJsonld _$InvitationJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'email',
      'role',
      'proposedRights',
      'proposedAdmin',
      'status',
    ],
  );
  return InvitationJsonld(
    context: !json.containsKey('@context')
        ? null
        : InvitationJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: InvitationJsonld._presentValue(json, 'id') == null
        ? ""
        : InvitationJsonld._read_id2(
            InvitationJsonld._presentValue(json, 'id') as Object,
          ),
    email: InvitationJsonld._presentValue(json, 'email') == null
        ? ""
        : InvitationJsonld._read_email(
            InvitationJsonld._presentValue(json, 'email') as Object,
          ),
    role: InvitationJsonld._presentValue(json, 'role') == null
        ? ""
        : InvitationJsonld._read_role(
            InvitationJsonld._presentValue(json, 'role') as Object,
          ),
    proposedRights: (json['proposedRights'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    proposedAdmin: InvitationJsonld._presentValue(json, 'proposedAdmin') == null
        ? false
        : InvitationJsonld._read_proposedAdmin(
            InvitationJsonld._presentValue(json, 'proposedAdmin') as Object,
          ),
    status: InvitationJsonld._presentValue(json, 'status') == null
        ? ""
        : InvitationJsonld._read_status(
            InvitationJsonld._presentValue(json, 'status') as Object,
          ),
    expiresAt: json['expiresAt'] as String?,
    createdAt: json['createdAt'] as String?,
    additionalProperties:
        InvitationJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : InvitationJsonld._readExtras(
            InvitationJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InvitationJsonldToJson(InvitationJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': InvitationJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?InvitationJsonld._write_id2(instance.id2),
      'email': ?InvitationJsonld._write_email(instance.email),
      'role': ?InvitationJsonld._write_role(instance.role),
      'proposedRights': ?instance.proposedRights,
      'proposedAdmin': ?InvitationJsonld._write_proposedAdmin(
        instance.proposedAdmin,
      ),
      'status': ?InvitationJsonld._write_status(instance.status),
      'expiresAt': ?instance.expiresAt,
      'createdAt': ?instance.createdAt,
    };
