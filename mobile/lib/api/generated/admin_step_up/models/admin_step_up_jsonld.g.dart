// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_step_up_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminStepUpJsonld _$AdminStepUpJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'token', 'expiresIn'],
  );
  return AdminStepUpJsonld(
    context: !json.containsKey('@context')
        ? null
        : AdminStepUpJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    token: AdminStepUpJsonld._presentValue(json, 'token') == null
        ? ""
        : AdminStepUpJsonld._read_token(
            AdminStepUpJsonld._presentValue(json, 'token') as Object,
          ),
    expiresIn: AdminStepUpJsonld._presentValue(json, 'expiresIn') == null
        ? 0
        : AdminStepUpJsonld._read_expiresIn(
            AdminStepUpJsonld._presentValue(json, 'expiresIn') as Object,
          ),
    additionalProperties:
        AdminStepUpJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminStepUpJsonld._readExtras(
            AdminStepUpJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminStepUpJsonldToJson(AdminStepUpJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': AdminStepUpJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'token': ?AdminStepUpJsonld._write_token(instance.token),
      'expiresIn': ?AdminStepUpJsonld._write_expiresIn(instance.expiresIn),
    };
