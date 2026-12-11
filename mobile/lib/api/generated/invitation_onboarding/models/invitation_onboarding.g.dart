// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_onboarding.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationOnboarding _$InvitationOnboardingFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['token', 'password'],
    disallowNullValues: const ['token', 'password'],
  );
  return InvitationOnboarding(
    token: json['token'] as String,
    password: json['password'] as String,
    additionalProperties:
        InvitationOnboarding._extras(json, 'additionalProperties') == null
        ? const {}
        : InvitationOnboarding._readExtras(
            InvitationOnboarding._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InvitationOnboardingToJson(
  InvitationOnboarding instance,
) => <String, dynamic>{'token': instance.token, 'password': instance.password};
