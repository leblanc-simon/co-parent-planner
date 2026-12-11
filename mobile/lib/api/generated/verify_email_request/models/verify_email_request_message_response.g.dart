// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_email_request_message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyEmailRequestMessageResponse _$VerifyEmailRequestMessageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['message']);
  return VerifyEmailRequestMessageResponse(
    message: json['message'] as String?,
    additionalProperties:
        VerifyEmailRequestMessageResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : VerifyEmailRequestMessageResponse._readExtras(
            VerifyEmailRequestMessageResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$VerifyEmailRequestMessageResponseToJson(
  VerifyEmailRequestMessageResponse instance,
) => <String, dynamic>{'message': ?instance.message};
