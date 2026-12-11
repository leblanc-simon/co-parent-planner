// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_and_accept_invitation_request_token_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterAndAcceptInvitationRequestTokenResponse
_$RegisterAndAcceptInvitationRequestTokenResponseFromJson(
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
  return RegisterAndAcceptInvitationRequestTokenResponse(
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn: RegisterAndAcceptInvitationRequestTokenResponse._read_expiresIn(
      json['expiresIn'],
    ),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        RegisterAndAcceptInvitationRequestTokenResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : RegisterAndAcceptInvitationRequestTokenResponse._readExtras(
            RegisterAndAcceptInvitationRequestTokenResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$RegisterAndAcceptInvitationRequestTokenResponseToJson(
  RegisterAndAcceptInvitationRequestTokenResponse instance,
) => <String, dynamic>{
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn':
      ?RegisterAndAcceptInvitationRequestTokenResponse._write_expiresIn(
        instance.expiresIn,
      ),
  'tokenType': ?instance.tokenType,
};
