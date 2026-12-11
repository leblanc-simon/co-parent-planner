// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_request_message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterRequestMessageResponse _$RegisterRequestMessageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['message']);
  return RegisterRequestMessageResponse(
    message: json['message'] as String?,
    additionalProperties:
        RegisterRequestMessageResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : RegisterRequestMessageResponse._readExtras(
            RegisterRequestMessageResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$RegisterRequestMessageResponseToJson(
  RegisterRequestMessageResponse instance,
) => <String, dynamic>{'message': ?instance.message};
