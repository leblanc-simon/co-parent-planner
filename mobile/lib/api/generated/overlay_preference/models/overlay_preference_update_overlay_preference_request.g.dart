// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overlay_preference_update_overlay_preference_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OverlayPreferenceUpdateOverlayPreferenceRequest
_$OverlayPreferenceUpdateOverlayPreferenceRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['familyLinkId', 'view'],
    disallowNullValues: const ['enabled'],
  );
  return OverlayPreferenceUpdateOverlayPreferenceRequest(
    familyLinkId: json['familyLinkId'] as String?,
    view: json['view'] as String?,
    enabled:
        OverlayPreferenceUpdateOverlayPreferenceRequest._presentValue(
              json,
              'enabled',
            ) ==
            null
        ? false
        : OverlayPreferenceUpdateOverlayPreferenceRequest._read_enabled(
            OverlayPreferenceUpdateOverlayPreferenceRequest._presentValue(
              json,
              'enabled',
            ) as Object,
          ),
    additionalProperties:
        OverlayPreferenceUpdateOverlayPreferenceRequest._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : OverlayPreferenceUpdateOverlayPreferenceRequest._readExtras(
            OverlayPreferenceUpdateOverlayPreferenceRequest._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$OverlayPreferenceUpdateOverlayPreferenceRequestToJson(
  OverlayPreferenceUpdateOverlayPreferenceRequest instance,
) => <String, dynamic>{
  'familyLinkId': instance.familyLinkId,
  'view': instance.view,
  'enabled': ?OverlayPreferenceUpdateOverlayPreferenceRequest._write_enabled(
    instance.enabled,
  ),
};
