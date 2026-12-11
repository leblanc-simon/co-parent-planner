// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_step_up.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminStepUp _$AdminStepUpFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['token', 'expiresIn']);
  return AdminStepUp(
    token: AdminStepUp._presentValue(json, 'token') == null
        ? ""
        : AdminStepUp._read_token(
            AdminStepUp._presentValue(json, 'token') as Object,
          ),
    expiresIn: AdminStepUp._presentValue(json, 'expiresIn') == null
        ? 0
        : AdminStepUp._read_expiresIn(
            AdminStepUp._presentValue(json, 'expiresIn') as Object,
          ),
    additionalProperties:
        AdminStepUp._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminStepUp._readExtras(
            AdminStepUp._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminStepUpToJson(AdminStepUp instance) =>
    <String, dynamic>{
      'token': ?AdminStepUp._write_token(instance.token),
      'expiresIn': ?AdminStepUp._write_expiresIn(instance.expiresIn),
    };
