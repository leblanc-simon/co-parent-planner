// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_request_token_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginRequestTokenResponse _$LoginRequestTokenResponseFromJson(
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
  return LoginRequestTokenResponse(
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn: LoginRequestTokenResponse._read_expiresIn(json['expiresIn']),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        LoginRequestTokenResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : LoginRequestTokenResponse._readExtras(
            LoginRequestTokenResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LoginRequestTokenResponseToJson(
  LoginRequestTokenResponse instance,
) => <String, dynamic>{
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn': ?LoginRequestTokenResponse._write_expiresIn(instance.expiresIn),
  'tokenType': ?instance.tokenType,
};
