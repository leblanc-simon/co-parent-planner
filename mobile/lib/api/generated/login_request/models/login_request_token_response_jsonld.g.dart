// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_request_token_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginRequestTokenResponseJsonld _$LoginRequestTokenResponseJsonldFromJson(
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
  return LoginRequestTokenResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : LoginRequestTokenResponseJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn: LoginRequestTokenResponseJsonld._read_expiresIn(
      json['expiresIn'],
    ),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        LoginRequestTokenResponseJsonld._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : LoginRequestTokenResponseJsonld._readExtras(
            LoginRequestTokenResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$LoginRequestTokenResponseJsonldToJson(
  LoginRequestTokenResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': LoginRequestTokenResponseJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn': ?LoginRequestTokenResponseJsonld._write_expiresIn(
    instance.expiresIn,
  ),
  'tokenType': ?instance.tokenType,
};
