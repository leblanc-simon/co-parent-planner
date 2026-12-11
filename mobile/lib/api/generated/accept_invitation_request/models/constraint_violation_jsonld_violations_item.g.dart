// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'constraint_violation_jsonld_violations_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConstraintViolationJsonldViolationsItem
_$ConstraintViolationJsonldViolationsItemFromJson(Map<String, dynamic> json) {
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
  return ConstraintViolationJsonldViolationsItem(
    propertyPath: json['propertyPath'] as String,
    message: json['message'] as String,
    code: json['code'] as String?,
    hint: json['hint'] as String?,
    payload: json['payload'] as Map<String, dynamic>?,
    additionalProperties:
        ConstraintViolationJsonldViolationsItem._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ConstraintViolationJsonldViolationsItem._readExtras(
            ConstraintViolationJsonldViolationsItem._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ConstraintViolationJsonldViolationsItemToJson(
  ConstraintViolationJsonldViolationsItem instance,
) => <String, dynamic>{
  'propertyPath': instance.propertyPath,
  'message': instance.message,
  'code': ?instance.code,
  'hint': ?instance.hint,
  'payload': ?instance.payload,
};
