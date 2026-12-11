// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_and_accept_invitation_request_token_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterAndAcceptInvitationRequestTokenResponseJsonld
_$RegisterAndAcceptInvitationRequestTokenResponseJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'accessToken',
      'refreshToken',
      'expiresIn',
      'tokenType',
    ],
  );
  return RegisterAndAcceptInvitationRequestTokenResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : RegisterAndAcceptInvitationRequestTokenResponseJsonld._read_context(
            json['@context'],
          ),
    id: json['@id'] as String,
    type: json['@type'] as String,
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn:
        RegisterAndAcceptInvitationRequestTokenResponseJsonld._read_expiresIn(
          json['expiresIn'],
        ),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        RegisterAndAcceptInvitationRequestTokenResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : RegisterAndAcceptInvitationRequestTokenResponseJsonld._readExtras(
            RegisterAndAcceptInvitationRequestTokenResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$RegisterAndAcceptInvitationRequestTokenResponseJsonldToJson(
  RegisterAndAcceptInvitationRequestTokenResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context':
        RegisterAndAcceptInvitationRequestTokenResponseJsonld._write_context(
          $value,
        ),
  '@id': instance.id,
  '@type': instance.type,
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn':
      ?RegisterAndAcceptInvitationRequestTokenResponseJsonld._write_expiresIn(
        instance.expiresIn,
      ),
  'tokenType': ?instance.tokenType,
};
