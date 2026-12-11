// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_onboarding_token_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationOnboardingTokenResponse _$InvitationOnboardingTokenResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'accessToken',
      'refreshToken',
      'expiresIn',
      'tokenType',
    ],
  );
  return InvitationOnboardingTokenResponse(
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn: InvitationOnboardingTokenResponse._read_expiresIn(
      json['expiresIn'],
    ),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        InvitationOnboardingTokenResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : InvitationOnboardingTokenResponse._readExtras(
            InvitationOnboardingTokenResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationOnboardingTokenResponseToJson(
  InvitationOnboardingTokenResponse instance,
) => <String, dynamic>{
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn': ?InvitationOnboardingTokenResponse._write_expiresIn(
    instance.expiresIn,
  ),
  'tokenType': ?instance.tokenType,
};
