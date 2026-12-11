// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'constraint_violation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConstraintViolation$Request _$ConstraintViolation$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['status', 'violations']);
  return ConstraintViolation$Request(
    status: ConstraintViolation$Request._presentValue(json, 'status') == null
        ? 422
        : ConstraintViolation$Request._read_status(
            ConstraintViolation$Request._presentValue(json, 'status') as Object,
          ),
    violations: (json['violations'] as List<dynamic>?)
        ?.map(
          (e) => ConstraintViolationViolationsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    additionalProperties:
        ConstraintViolation$Request._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ConstraintViolation$Request._readExtras(
            ConstraintViolation$Request._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConstraintViolation$RequestToJson(
  ConstraintViolation$Request instance,
) => <String, dynamic>{
  'status': ?ConstraintViolation$Request._write_status(instance.status),
  'violations': ?instance.violations?.map((e) => e.toJson()).toList(),
};
