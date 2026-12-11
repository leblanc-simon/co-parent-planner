// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_jsonld_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ErrorJsonld$Request _$ErrorJsonld$RequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type'],
  );
  return ErrorJsonld$Request(
    context: !json.containsKey('@context')
        ? null
        : ErrorJsonld$Request._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    status: ErrorJsonld$Request._presentValue(json, 'status') == null
        ? 400
        : ErrorJsonld$Request._read_status(
            ErrorJsonld$Request._presentValue(json, 'status') as Object,
          ),
    additionalProperties:
        ErrorJsonld$Request._extras(json, 'additionalProperties') == null
        ? const {}
        : ErrorJsonld$Request._readExtras(
            ErrorJsonld$Request._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ErrorJsonld$RequestToJson(
  ErrorJsonld$Request instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ErrorJsonld$Request._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'status': ErrorJsonld$Request._write_status(instance.status),
};
