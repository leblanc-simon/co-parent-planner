// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forgot_password_request_message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForgotPasswordRequestMessageResponse
_$ForgotPasswordRequestMessageResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['message']);
  return ForgotPasswordRequestMessageResponse(
    message: json['message'] as String?,
    additionalProperties:
        ForgotPasswordRequestMessageResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ForgotPasswordRequestMessageResponse._readExtras(
            ForgotPasswordRequestMessageResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ForgotPasswordRequestMessageResponseToJson(
  ForgotPasswordRequestMessageResponse instance,
) => <String, dynamic>{'message': ?instance.message};
