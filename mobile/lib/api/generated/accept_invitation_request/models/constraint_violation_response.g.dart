// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'constraint_violation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConstraintViolation$Response _$ConstraintViolation$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const ['status', 'violations', 'detail', 'type'],
  );
  return ConstraintViolation$Response(
    status: ConstraintViolation$Response._presentValue(json, 'status') == null
        ? 422
        : ConstraintViolation$Response._read_status(
            ConstraintViolation$Response._presentValue(json, 'status')
                as Object,
          ),
    violations: (json['violations'] as List<dynamic>?)
        ?.map(
          (e) => ConstraintViolationViolationsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    detail: json['detail'] as String?,
    type: json['type'] as String?,
    title: json['title'] as String?,
    instance: json['instance'] as String?,
    additionalProperties:
        ConstraintViolation$Response._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ConstraintViolation$Response._readExtras(
            ConstraintViolation$Response._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConstraintViolation$ResponseToJson(
  ConstraintViolation$Response instance,
) => <String, dynamic>{
  'status': ?ConstraintViolation$Response._write_status(instance.status),
  'violations': ?instance.violations?.map((e) => e.toJson()).toList(),
  'detail': ?instance.detail,
  'type': ?instance.type,
  'title': ?instance.title,
  'instance': ?instance.instance,
};
