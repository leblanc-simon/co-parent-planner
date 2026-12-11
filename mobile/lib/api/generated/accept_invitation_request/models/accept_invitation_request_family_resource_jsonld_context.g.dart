// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_invitation_request_family_resource_jsonld_context.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcceptInvitationRequestFamilyResourceJsonldContextObject
_$AcceptInvitationRequestFamilyResourceJsonldContextObjectFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@vocab', 'hydra'],
    disallowNullValues: const ['@vocab', 'hydra'],
  );
  return AcceptInvitationRequestFamilyResourceJsonldContextObject(
    vocab: json['@vocab'] as String,
    hydra: AcceptInvitationRequestFamilyResourceJsonldContextObject._read_hydra(
      json['hydra'],
    ),
    additionalProperties:
        AcceptInvitationRequestFamilyResourceJsonldContextObject._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : AcceptInvitationRequestFamilyResourceJsonldContextObject._readExtras(
            AcceptInvitationRequestFamilyResourceJsonldContextObject._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$AcceptInvitationRequestFamilyResourceJsonldContextObjectToJson(
  AcceptInvitationRequestFamilyResourceJsonldContextObject instance,
) => <String, dynamic>{
  '@vocab': instance.vocab,
  'hydra':
      ?AcceptInvitationRequestFamilyResourceJsonldContextObject._write_hydra(
        instance.hydra,
      ),
};
