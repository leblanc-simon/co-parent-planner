// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_operation_log_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdOperationLogJsonld _$RgpdOperationLogJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'type',
      'status',
      'mode',
      'occurredAt',
    ],
  );
  return RgpdOperationLogJsonld(
    context: !json.containsKey('@context')
        ? null
        : RgpdOperationLogJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: RgpdOperationLogJsonld._presentValue(json, 'id') == null
        ? ""
        : RgpdOperationLogJsonld._read_id2(
            RgpdOperationLogJsonld._presentValue(json, 'id') as Object,
          ),
    type2: RgpdOperationLogJsonld._presentValue(json, 'type') == null
        ? ""
        : RgpdOperationLogJsonld._read_type2(
            RgpdOperationLogJsonld._presentValue(json, 'type') as Object,
          ),
    status: RgpdOperationLogJsonld._presentValue(json, 'status') == null
        ? ""
        : RgpdOperationLogJsonld._read_status(
            RgpdOperationLogJsonld._presentValue(json, 'status') as Object,
          ),
    mode: RgpdOperationLogJsonld._presentValue(json, 'mode') == null
        ? ""
        : RgpdOperationLogJsonld._read_mode(
            RgpdOperationLogJsonld._presentValue(json, 'mode') as Object,
          ),
    subjectUserId: json['subjectUserId'] as String?,
    requestedById: json['requestedById'] as String?,
    resultRef: json['resultRef'] as String?,
    occurredAt: RgpdOperationLogJsonld._presentValue(json, 'occurredAt') == null
        ? ""
        : RgpdOperationLogJsonld._read_occurredAt(
            RgpdOperationLogJsonld._presentValue(json, 'occurredAt') as Object,
          ),
    additionalProperties:
        RgpdOperationLogJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdOperationLogJsonld._readExtras(
            RgpdOperationLogJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdOperationLogJsonldToJson(
  RgpdOperationLogJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': RgpdOperationLogJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?RgpdOperationLogJsonld._write_id2(instance.id2),
  'type': ?RgpdOperationLogJsonld._write_type2(instance.type2),
  'status': ?RgpdOperationLogJsonld._write_status(instance.status),
  'mode': ?RgpdOperationLogJsonld._write_mode(instance.mode),
  'subjectUserId': ?instance.subjectUserId,
  'requestedById': ?instance.requestedById,
  'resultRef': ?instance.resultRef,
  'occurredAt': ?RgpdOperationLogJsonld._write_occurredAt(instance.occurredAt),
};
