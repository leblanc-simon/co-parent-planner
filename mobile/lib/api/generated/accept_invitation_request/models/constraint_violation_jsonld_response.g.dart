// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'constraint_violation_jsonld_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConstraintViolationJsonld$Response _$ConstraintViolationJsonld$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'status',
      'violations',
      'detail',
      'description',
      'type',
    ],
  );
  return ConstraintViolationJsonld$Response(
    context: !json.containsKey('@context')
        ? null
        : ConstraintViolationJsonld$Response._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    status:
        ConstraintViolationJsonld$Response._presentValue(json, 'status') == null
        ? 422
        : ConstraintViolationJsonld$Response._read_status(
            ConstraintViolationJsonld$Response._presentValue(json, 'status')
                as Object,
          ),
    violations: (json['violations'] as List<dynamic>?)
        ?.map(
          (e) => ConstraintViolationJsonldViolationsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    detail: json['detail'] as String?,
    description: json['description'] as String?,
    type2: json['type'] as String?,
    title: json['title'] as String?,
    instance: json['instance'] as String?,
    additionalProperties:
        ConstraintViolationJsonld$Response._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ConstraintViolationJsonld$Response._readExtras(
            ConstraintViolationJsonld$Response._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ConstraintViolationJsonld$ResponseToJson(
  ConstraintViolationJsonld$Response instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ConstraintViolationJsonld$Response._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'status': ?ConstraintViolationJsonld$Response._write_status(instance.status),
  'violations': ?instance.violations?.map((e) => e.toJson()).toList(),
  'detail': ?instance.detail,
  'description': ?instance.description,
  'type': ?instance.type2,
  'title': ?instance.title,
  'instance': ?instance.instance,
};
