// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceJsonld _$DeviceJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'platform',
      'status',
      'createdAt',
    ],
  );
  return DeviceJsonld(
    context: !json.containsKey('@context')
        ? null
        : DeviceJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: DeviceJsonld._presentValue(json, 'id') == null
        ? ""
        : DeviceJsonld._read_id2(
            DeviceJsonld._presentValue(json, 'id') as Object,
          ),
    platform: DeviceJsonld._presentValue(json, 'platform') == null
        ? ""
        : DeviceJsonld._read_platform(
            DeviceJsonld._presentValue(json, 'platform') as Object,
          ),
    status: DeviceJsonld._presentValue(json, 'status') == null
        ? ""
        : DeviceJsonld._read_status(
            DeviceJsonld._presentValue(json, 'status') as Object,
          ),
    deviceModel: json['deviceModel'] as String?,
    appVersion: json['appVersion'] as String?,
    lastSeenAt: json['lastSeenAt'] as String?,
    createdAt: DeviceJsonld._presentValue(json, 'createdAt') == null
        ? ""
        : DeviceJsonld._read_createdAt(
            DeviceJsonld._presentValue(json, 'createdAt') as Object,
          ),
    additionalProperties:
        DeviceJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : DeviceJsonld._readExtras(
            DeviceJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DeviceJsonldToJson(DeviceJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': DeviceJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?DeviceJsonld._write_id2(instance.id2),
      'platform': ?DeviceJsonld._write_platform(instance.platform),
      'status': ?DeviceJsonld._write_status(instance.status),
      'deviceModel': ?instance.deviceModel,
      'appVersion': ?instance.appVersion,
      'lastSeenAt': ?instance.lastSeenAt,
      'createdAt': ?DeviceJsonld._write_createdAt(instance.createdAt),
    };
