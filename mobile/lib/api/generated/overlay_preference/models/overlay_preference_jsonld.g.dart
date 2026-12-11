// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overlay_preference_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OverlayPreferenceJsonld _$OverlayPreferenceJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'familyLinkId',
      'view',
      'enabled',
    ],
  );
  return OverlayPreferenceJsonld(
    context: !json.containsKey('@context')
        ? null
        : OverlayPreferenceJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    familyLinkId:
        OverlayPreferenceJsonld._presentValue(json, 'familyLinkId') == null
        ? ""
        : OverlayPreferenceJsonld._read_familyLinkId(
            OverlayPreferenceJsonld._presentValue(json, 'familyLinkId')
                as Object,
          ),
    view: OverlayPreferenceJsonld._presentValue(json, 'view') == null
        ? ""
        : OverlayPreferenceJsonld._read_view(
            OverlayPreferenceJsonld._presentValue(json, 'view') as Object,
          ),
    enabled: OverlayPreferenceJsonld._presentValue(json, 'enabled') == null
        ? false
        : OverlayPreferenceJsonld._read_enabled(
            OverlayPreferenceJsonld._presentValue(json, 'enabled') as Object,
          ),
    additionalProperties:
        OverlayPreferenceJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : OverlayPreferenceJsonld._readExtras(
            OverlayPreferenceJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OverlayPreferenceJsonldToJson(
  OverlayPreferenceJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': OverlayPreferenceJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'familyLinkId': ?OverlayPreferenceJsonld._write_familyLinkId(
    instance.familyLinkId,
  ),
  'view': ?OverlayPreferenceJsonld._write_view(instance.view),
  'enabled': ?OverlayPreferenceJsonld._write_enabled(instance.enabled),
};
