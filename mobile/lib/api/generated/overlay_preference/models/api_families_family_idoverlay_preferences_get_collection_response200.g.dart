// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_families_family_idoverlay_preferences_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200
_$ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200(
    totalItems:
        ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => OverlayPreferenceJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200._readExtras(
            ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200ToJson(
  ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiFamiliesFamilyIdoverlayPreferencesGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
