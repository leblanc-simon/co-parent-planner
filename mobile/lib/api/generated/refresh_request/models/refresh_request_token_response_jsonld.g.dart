// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh_request_token_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RefreshRequestTokenResponseJsonld _$RefreshRequestTokenResponseJsonldFromJson(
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
  return RefreshRequestTokenResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : RefreshRequestTokenResponseJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn: RefreshRequestTokenResponseJsonld._read_expiresIn(
      json['expiresIn'],
    ),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        RefreshRequestTokenResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : RefreshRequestTokenResponseJsonld._readExtras(
            RefreshRequestTokenResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$RefreshRequestTokenResponseJsonldToJson(
  RefreshRequestTokenResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': RefreshRequestTokenResponseJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn': ?RefreshRequestTokenResponseJsonld._write_expiresIn(
    instance.expiresIn,
  ),
  'tokenType': ?instance.tokenType,
};
