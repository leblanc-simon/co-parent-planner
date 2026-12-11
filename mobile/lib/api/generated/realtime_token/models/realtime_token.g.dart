// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'realtime_token.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RealtimeToken _$RealtimeTokenFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['token', 'hub']);
  return RealtimeToken(
    token: json['token'] as String?,
    hub: json['hub'] as String?,
    additionalProperties:
        RealtimeToken._extras(json, 'additionalProperties') == null
        ? const {}
        : RealtimeToken._readExtras(
            RealtimeToken._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RealtimeTokenToJson(RealtimeToken instance) =>
    <String, dynamic>{'token': ?instance.token, 'hub': ?instance.hub};
