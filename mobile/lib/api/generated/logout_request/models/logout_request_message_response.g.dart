// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logout_request_message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LogoutRequestMessageResponse _$LogoutRequestMessageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['message']);
  return LogoutRequestMessageResponse(
    message: json['message'] as String?,
    additionalProperties:
        LogoutRequestMessageResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : LogoutRequestMessageResponse._readExtras(
            LogoutRequestMessageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LogoutRequestMessageResponseToJson(
  LogoutRequestMessageResponse instance,
) => <String, dynamic>{'message': ?instance.message};
