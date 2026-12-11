// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'constraint_violation_jsonld_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConstraintViolationJsonld$Request _$ConstraintViolationJsonld$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'status', 'violations'],
  );
  return ConstraintViolationJsonld$Request(
    context: !json.containsKey('@context')
        ? null
        : ConstraintViolationJsonld$Request._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    status:
        ConstraintViolationJsonld$Request._presentValue(json, 'status') == null
        ? 422
        : ConstraintViolationJsonld$Request._read_status(
            ConstraintViolationJsonld$Request._presentValue(json, 'status')
                as Object,
          ),
    violations: (json['violations'] as List<dynamic>?)
        ?.map(
          (e) => ConstraintViolationJsonldViolationsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    additionalProperties:
        ConstraintViolationJsonld$Request._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ConstraintViolationJsonld$Request._readExtras(
            ConstraintViolationJsonld$Request._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ConstraintViolationJsonld$RequestToJson(
  ConstraintViolationJsonld$Request instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ConstraintViolationJsonld$Request._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'status': ?ConstraintViolationJsonld$Request._write_status(instance.status),
  'violations': ?instance.violations?.map((e) => e.toJson()).toList(),
};
