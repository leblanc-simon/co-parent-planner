// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_password_request_message_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResetPasswordRequestMessageResponseJsonld
_$ResetPasswordRequestMessageResponseJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'message'],
  );
  return ResetPasswordRequestMessageResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : ResetPasswordRequestMessageResponseJsonld._read_context(
            json['@context'],
          ),
    id: json['@id'] as String,
    type: json['@type'] as String,
    message: json['message'] as String?,
    additionalProperties:
        ResetPasswordRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ResetPasswordRequestMessageResponseJsonld._readExtras(
            ResetPasswordRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ResetPasswordRequestMessageResponseJsonldToJson(
  ResetPasswordRequestMessageResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ResetPasswordRequestMessageResponseJsonld._write_context(
      $value,
    ),
  '@id': instance.id,
  '@type': instance.type,
  'message': ?instance.message,
};
