// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forgot_password_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForgotPasswordRequest _$ForgotPasswordRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['email'],
    disallowNullValues: const ['email'],
  );
  return ForgotPasswordRequest(
    email: json['email'] as String,
    additionalProperties:
        ForgotPasswordRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ForgotPasswordRequest._readExtras(
            ForgotPasswordRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ForgotPasswordRequestToJson(
  ForgotPasswordRequest instance,
) => <String, dynamic>{'email': instance.email};
