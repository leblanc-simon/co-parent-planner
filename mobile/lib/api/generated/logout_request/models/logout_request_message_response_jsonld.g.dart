// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logout_request_message_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LogoutRequestMessageResponseJsonld _$LogoutRequestMessageResponseJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'message'],
  );
  return LogoutRequestMessageResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : LogoutRequestMessageResponseJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    message: json['message'] as String?,
    additionalProperties:
        LogoutRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : LogoutRequestMessageResponseJsonld._readExtras(
            LogoutRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$LogoutRequestMessageResponseJsonldToJson(
  LogoutRequestMessageResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': LogoutRequestMessageResponseJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'message': ?instance.message,
};
