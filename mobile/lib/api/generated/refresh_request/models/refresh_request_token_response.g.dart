// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh_request_token_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RefreshRequestTokenResponse _$RefreshRequestTokenResponseFromJson(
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
  return RefreshRequestTokenResponse(
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    expiresIn: RefreshRequestTokenResponse._read_expiresIn(json['expiresIn']),
    tokenType: json['tokenType'] as String?,
    additionalProperties:
        RefreshRequestTokenResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : RefreshRequestTokenResponse._readExtras(
            RefreshRequestTokenResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RefreshRequestTokenResponseToJson(
  RefreshRequestTokenResponse instance,
) => <String, dynamic>{
  'accessToken': ?instance.accessToken,
  'refreshToken': ?instance.refreshToken,
  'expiresIn': ?RefreshRequestTokenResponse._write_expiresIn(
    instance.expiresIn,
  ),
  'tokenType': ?instance.tokenType,
};
