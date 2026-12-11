// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_password_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResetPasswordRequest _$ResetPasswordRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['token', 'password'],
    disallowNullValues: const ['token', 'password'],
  );
  return ResetPasswordRequest(
    token: json['token'] as String,
    password: json['password'] as String,
    additionalProperties:
        ResetPasswordRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ResetPasswordRequest._readExtras(
            ResetPasswordRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ResetPasswordRequestToJson(
  ResetPasswordRequest instance,
) => <String, dynamic>{'token': instance.token, 'password': instance.password};
