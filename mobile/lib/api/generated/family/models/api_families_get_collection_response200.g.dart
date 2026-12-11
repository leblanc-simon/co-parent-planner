// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_families_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiFamiliesGetCollectionResponse200
_$ApiFamiliesGetCollectionResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiFamiliesGetCollectionResponse200(
    totalItems: ApiFamiliesGetCollectionResponse200._read_totalItems(
      json['totalItems'],
    ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => FamilyJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiFamiliesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiFamiliesGetCollectionResponse200._readExtras(
            ApiFamiliesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ApiFamiliesGetCollectionResponse200ToJson(
  ApiFamiliesGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems': ?ApiFamiliesGetCollectionResponse200._write_totalItems(
    instance.totalItems,
  ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
