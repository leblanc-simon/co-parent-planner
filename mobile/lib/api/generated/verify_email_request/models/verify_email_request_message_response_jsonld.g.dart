// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_email_request_message_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyEmailRequestMessageResponseJsonld
_$VerifyEmailRequestMessageResponseJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'message'],
  );
  return VerifyEmailRequestMessageResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : VerifyEmailRequestMessageResponseJsonld._read_context(
            json['@context'],
          ),
    id: json['@id'] as String,
    type: json['@type'] as String,
    message: json['message'] as String?,
    additionalProperties:
        VerifyEmailRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : VerifyEmailRequestMessageResponseJsonld._readExtras(
            VerifyEmailRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$VerifyEmailRequestMessageResponseJsonldToJson(
  VerifyEmailRequestMessageResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': VerifyEmailRequestMessageResponseJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'message': ?instance.message,
};
