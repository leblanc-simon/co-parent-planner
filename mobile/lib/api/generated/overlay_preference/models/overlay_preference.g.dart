// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overlay_preference.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OverlayPreference _$OverlayPreferenceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['familyLinkId', 'view', 'enabled'],
  );
  return OverlayPreference(
    familyLinkId: OverlayPreference._presentValue(json, 'familyLinkId') == null
        ? ""
        : OverlayPreference._read_familyLinkId(
            OverlayPreference._presentValue(json, 'familyLinkId') as Object,
          ),
    view: OverlayPreference._presentValue(json, 'view') == null
        ? ""
        : OverlayPreference._read_view(
            OverlayPreference._presentValue(json, 'view') as Object,
          ),
    enabled: OverlayPreference._presentValue(json, 'enabled') == null
        ? false
        : OverlayPreference._read_enabled(
            OverlayPreference._presentValue(json, 'enabled') as Object,
          ),
    additionalProperties:
        OverlayPreference._extras(json, 'additionalProperties') == null
        ? const {}
        : OverlayPreference._readExtras(
            OverlayPreference._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OverlayPreferenceToJson(
  OverlayPreference instance,
) => <String, dynamic>{
  'familyLinkId': ?OverlayPreference._write_familyLinkId(instance.familyLinkId),
  'view': ?OverlayPreference._write_view(instance.view),
  'enabled': ?OverlayPreference._write_enabled(instance.enabled),
};
