// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_request_message_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterRequestMessageResponseJsonld
_$RegisterRequestMessageResponseJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'message'],
  );
  return RegisterRequestMessageResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : RegisterRequestMessageResponseJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    message: json['message'] as String?,
    additionalProperties:
        RegisterRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : RegisterRequestMessageResponseJsonld._readExtras(
            RegisterRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$RegisterRequestMessageResponseJsonldToJson(
  RegisterRequestMessageResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': RegisterRequestMessageResponseJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'message': ?instance.message,
};
