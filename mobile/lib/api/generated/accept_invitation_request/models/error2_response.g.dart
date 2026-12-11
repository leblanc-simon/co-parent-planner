// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error2_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Error2$Response _$Error2$ResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['type']);
  return Error2$Response(
    title: json['title'] as String?,
    detail: json['detail'] as String?,
    status: Error2$Response._presentValue(json, 'status') == null
        ? 400
        : Error2$Response._read_status(
            Error2$Response._presentValue(json, 'status') as Object,
          ),
    instance: json['instance'] as String?,
    type: json['type'] as String?,
    additionalProperties:
        Error2$Response._extras(json, 'additionalProperties') == null
        ? const {}
        : Error2$Response._readExtras(
            Error2$Response._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$Error2$ResponseToJson(Error2$Response instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'detail': ?instance.detail,
      'status': Error2$Response._write_status(instance.status),
      'instance': ?instance.instance,
      'type': ?instance.type,
    };
