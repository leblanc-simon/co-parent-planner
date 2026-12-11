// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_onboarding_token_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationOnboardingTokenResponseJsonld
_$InvitationOnboardingTokenResponseJsonldFromJson(Map<String, dynamic> json) {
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
  return InvitationOnboardingTokenResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : InvitationOnboardingTokenResponseJsonld._read_context(
            json['@context'],
          ),
    id: json['@id'] as String,
    type: json['@type'] as String,
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn: InvitationOnboardingTokenResponseJsonld._read_expiresIn(
      json['expiresIn'],
    ),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        InvitationOnboardingTokenResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : InvitationOnboardingTokenResponseJsonld._readExtras(
            InvitationOnboardingTokenResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationOnboardingTokenResponseJsonldToJson(
  InvitationOnboardingTokenResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': InvitationOnboardingTokenResponseJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn': ?InvitationOnboardingTokenResponseJsonld._write_expiresIn(
    instance.expiresIn,
  ),
  'tokenType': ?instance.tokenType,
};
