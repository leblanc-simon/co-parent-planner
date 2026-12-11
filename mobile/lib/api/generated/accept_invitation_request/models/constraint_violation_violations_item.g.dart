// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'constraint_violation_violations_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConstraintViolationViolationsItem _$ConstraintViolationViolationsItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['propertyPath', 'message'],
    disallowNullValues: const [
      'propertyPath',
      'message',
      'code',
      'hint',
      'payload',
    ],
  );
  return ConstraintViolationViolationsItem(
    propertyPath: json['propertyPath'] as String,
    message: json['message'] as String,
    code: json['code'] as String?,
    hint: json['hint'] as String?,
    payload: json['payload'] as Map<String, dynamic>?,
    additionalProperties:
        ConstraintViolationViolationsItem._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ConstraintViolationViolationsItem._readExtras(
            ConstraintViolationViolationsItem._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ConstraintViolationViolationsItemToJson(
  ConstraintViolationViolationsItem instance,
) => <String, dynamic>{
  'propertyPath': instance.propertyPath,
  'message': instance.message,
  'code': ?instance.code,
  'hint': ?instance.hint,
  'payload': ?instance.payload,
};
