// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_step_up_step_up_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminStepUpStepUpRequest _$AdminStepUpStepUpRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['password'],
    disallowNullValues: const ['password'],
  );
  return AdminStepUpStepUpRequest(
    password: json['password'] as String,
    additionalProperties:
        AdminStepUpStepUpRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminStepUpStepUpRequest._readExtras(
            AdminStepUpStepUpRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminStepUpStepUpRequestToJson(
  AdminStepUpStepUpRequest instance,
) => <String, dynamic>{'password': instance.password};
