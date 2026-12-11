// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_operation_log.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdOperationLog _$RgpdOperationLogFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['id', 'type', 'status', 'mode', 'occurredAt'],
  );
  return RgpdOperationLog(
    id: RgpdOperationLog._presentValue(json, 'id') == null
        ? ""
        : RgpdOperationLog._read_id(
            RgpdOperationLog._presentValue(json, 'id') as Object,
          ),
    type: RgpdOperationLog._presentValue(json, 'type') == null
        ? ""
        : RgpdOperationLog._read_type(
            RgpdOperationLog._presentValue(json, 'type') as Object,
          ),
    status: RgpdOperationLog._presentValue(json, 'status') == null
        ? ""
        : RgpdOperationLog._read_status(
            RgpdOperationLog._presentValue(json, 'status') as Object,
          ),
    mode: RgpdOperationLog._presentValue(json, 'mode') == null
        ? ""
        : RgpdOperationLog._read_mode(
            RgpdOperationLog._presentValue(json, 'mode') as Object,
          ),
    subjectUserId: json['subjectUserId'] as String?,
    requestedById: json['requestedById'] as String?,
    resultRef: json['resultRef'] as String?,
    occurredAt: RgpdOperationLog._presentValue(json, 'occurredAt') == null
        ? ""
        : RgpdOperationLog._read_occurredAt(
            RgpdOperationLog._presentValue(json, 'occurredAt') as Object,
          ),
    additionalProperties:
        RgpdOperationLog._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdOperationLog._readExtras(
            RgpdOperationLog._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdOperationLogToJson(RgpdOperationLog instance) =>
    <String, dynamic>{
      'id': ?RgpdOperationLog._write_id(instance.id),
      'type': ?RgpdOperationLog._write_type(instance.type),
      'status': ?RgpdOperationLog._write_status(instance.status),
      'mode': ?RgpdOperationLog._write_mode(instance.mode),
      'subjectUserId': ?instance.subjectUserId,
      'requestedById': ?instance.requestedById,
      'resultRef': ?instance.resultRef,
      'occurredAt': ?RgpdOperationLog._write_occurredAt(instance.occurredAt),
    };
