// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_password_request_message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResetPasswordRequestMessageResponse
_$ResetPasswordRequestMessageResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['message']);
  return ResetPasswordRequestMessageResponse(
    message: json['message'] as String?,
    additionalProperties:
        ResetPasswordRequestMessageResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ResetPasswordRequestMessageResponse._readExtras(
            ResetPasswordRequestMessageResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ResetPasswordRequestMessageResponseToJson(
  ResetPasswordRequestMessageResponse instance,
) => <String, dynamic>{'message': ?instance.message};
