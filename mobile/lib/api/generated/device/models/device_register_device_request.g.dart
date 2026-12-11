// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_register_device_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceRegisterDeviceRequest _$DeviceRegisterDeviceRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['platform', 'token'],
    disallowNullValues: const ['platform'],
  );
  return DeviceRegisterDeviceRequest(
    platform: DeviceRegisterDeviceRequest._read_platform(json['platform']),
    token: json['token'] as String?,
    installationId: json['installationId'] as String?,
    appVersion: json['appVersion'] as String?,
    deviceModel: json['deviceModel'] as String?,
    locale: json['locale'] as String?,
    additionalProperties:
        DeviceRegisterDeviceRequest._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : DeviceRegisterDeviceRequest._readExtras(
            DeviceRegisterDeviceRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DeviceRegisterDeviceRequestToJson(
  DeviceRegisterDeviceRequest instance,
) => <String, dynamic>{
  'platform': ?DeviceRegisterDeviceRequest._write_platform(instance.platform),
  'token': instance.token,
  'installationId': ?instance.installationId,
  'appVersion': ?instance.appVersion,
  'deviceModel': ?instance.deviceModel,
  'locale': ?instance.locale,
};
