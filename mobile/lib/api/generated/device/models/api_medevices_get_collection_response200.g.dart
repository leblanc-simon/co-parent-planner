// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_medevices_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiMedevicesGetCollectionResponse200
_$ApiMedevicesGetCollectionResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiMedevicesGetCollectionResponse200(
    totalItems: ApiMedevicesGetCollectionResponse200._read_totalItems(
      json['totalItems'],
    ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => DeviceJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiMedevicesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiMedevicesGetCollectionResponse200._readExtras(
            ApiMedevicesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ApiMedevicesGetCollectionResponse200ToJson(
  ApiMedevicesGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems': ?ApiMedevicesGetCollectionResponse200._write_totalItems(
    instance.totalItems,
  ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
