// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_jsonld_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ErrorJsonld$Response _$ErrorJsonld$ResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'type'],
  );
  return ErrorJsonld$Response(
    context: !json.containsKey('@context')
        ? null
        : ErrorJsonld$Response._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    title: json['title'] as String?,
    detail: json['detail'] as String?,
    status: ErrorJsonld$Response._presentValue(json, 'status') == null
        ? 400
        : ErrorJsonld$Response._read_status(
            ErrorJsonld$Response._presentValue(json, 'status') as Object,
          ),
    instance: json['instance'] as String?,
    type2: json['type'] as String?,
    description: json['description'] as String?,
    additionalProperties:
        ErrorJsonld$Response._extras(json, 'additionalProperties') == null
        ? const {}
        : ErrorJsonld$Response._readExtras(
            ErrorJsonld$Response._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ErrorJsonld$ResponseToJson(
  ErrorJsonld$Response instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ErrorJsonld$Response._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'title': ?instance.title,
  'detail': ?instance.detail,
  'status': ErrorJsonld$Response._write_status(instance.status),
  'instance': ?instance.instance,
  'type': ?instance.type2,
  'description': ?instance.description,
};
