// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'realtime_token_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RealtimeTokenJsonld _$RealtimeTokenJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'token', 'hub'],
  );
  return RealtimeTokenJsonld(
    context: !json.containsKey('@context')
        ? null
        : RealtimeTokenJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    token: json['token'] as String?,
    hub: json['hub'] as String?,
    additionalProperties:
        RealtimeTokenJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : RealtimeTokenJsonld._readExtras(
            RealtimeTokenJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RealtimeTokenJsonldToJson(
  RealtimeTokenJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': RealtimeTokenJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'token': ?instance.token,
  'hub': ?instance.hub,
};
