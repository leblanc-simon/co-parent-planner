// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forgot_password_request_message_response_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForgotPasswordRequestMessageResponseJsonld
_$ForgotPasswordRequestMessageResponseJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'message'],
  );
  return ForgotPasswordRequestMessageResponseJsonld(
    context: !json.containsKey('@context')
        ? null
        : ForgotPasswordRequestMessageResponseJsonld._read_context(
            json['@context'],
          ),
    id: json['@id'] as String,
    type: json['@type'] as String,
    message: json['message'] as String?,
    additionalProperties:
        ForgotPasswordRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ForgotPasswordRequestMessageResponseJsonld._readExtras(
            ForgotPasswordRequestMessageResponseJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ForgotPasswordRequestMessageResponseJsonldToJson(
  ForgotPasswordRequestMessageResponseJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ForgotPasswordRequestMessageResponseJsonld._write_context(
      $value,
    ),
  '@id': instance.id,
  '@type': instance.type,
  'message': ?instance.message,
};
