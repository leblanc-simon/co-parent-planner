// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Device _$DeviceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['id', 'platform', 'status', 'createdAt'],
  );
  return Device(
    id: Device._presentValue(json, 'id') == null
        ? ""
        : Device._read_id(Device._presentValue(json, 'id') as Object),
    platform: Device._presentValue(json, 'platform') == null
        ? ""
        : Device._read_platform(
            Device._presentValue(json, 'platform') as Object,
          ),
    status: Device._presentValue(json, 'status') == null
        ? ""
        : Device._read_status(Device._presentValue(json, 'status') as Object),
    deviceModel: json['deviceModel'] as String?,
    appVersion: json['appVersion'] as String?,
    lastSeenAt: json['lastSeenAt'] as String?,
    createdAt: Device._presentValue(json, 'createdAt') == null
        ? ""
        : Device._read_createdAt(
            Device._presentValue(json, 'createdAt') as Object,
          ),
    additionalProperties: Device._extras(json, 'additionalProperties') == null
        ? const {}
        : Device._readExtras(Device._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$DeviceToJson(Device instance) => <String, dynamic>{
  'id': ?Device._write_id(instance.id),
  'platform': ?Device._write_platform(instance.platform),
  'status': ?Device._write_status(instance.status),
  'deviceModel': ?instance.deviceModel,
  'appVersion': ?instance.appVersion,
  'lastSeenAt': ?instance.lastSeenAt,
  'createdAt': ?Device._write_createdAt(instance.createdAt),
};
