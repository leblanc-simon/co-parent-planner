// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_invitation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcceptInvitationRequest _$AcceptInvitationRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['token'],
    disallowNullValues: const ['token'],
  );
  return AcceptInvitationRequest(
    token: json['token'] as String,
    additionalProperties:
        AcceptInvitationRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AcceptInvitationRequest._readExtras(
            AcceptInvitationRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AcceptInvitationRequestToJson(
  AcceptInvitationRequest instance,
) => <String, dynamic>{'token': instance.token};
