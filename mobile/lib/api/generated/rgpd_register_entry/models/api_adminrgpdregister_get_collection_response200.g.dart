// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_adminrgpdregister_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiAdminrgpdregisterGetCollectionResponse200
_$ApiAdminrgpdregisterGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiAdminrgpdregisterGetCollectionResponse200(
    totalItems: ApiAdminrgpdregisterGetCollectionResponse200._read_totalItems(
      json['totalItems'],
    ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => RgpdRegisterEntryJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiAdminrgpdregisterGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiAdminrgpdregisterGetCollectionResponse200._readExtras(
            ApiAdminrgpdregisterGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ApiAdminrgpdregisterGetCollectionResponse200ToJson(
  ApiAdminrgpdregisterGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems': ?ApiAdminrgpdregisterGetCollectionResponse200._write_totalItems(
    instance.totalItems,
  ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
