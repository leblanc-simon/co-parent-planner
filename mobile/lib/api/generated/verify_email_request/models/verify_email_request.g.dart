// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_email_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyEmailRequest _$VerifyEmailRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['token'],
    disallowNullValues: const ['token'],
  );
  return VerifyEmailRequest(
    token: json['token'] as String,
    additionalProperties:
        VerifyEmailRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : VerifyEmailRequest._readExtras(
            VerifyEmailRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$VerifyEmailRequestToJson(VerifyEmailRequest instance) =>
    <String, dynamic>{'token': instance.token};
