// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_adminrgpdoperations_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiAdminrgpdoperationsGetCollectionResponse200
_$ApiAdminrgpdoperationsGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiAdminrgpdoperationsGetCollectionResponse200(
    totalItems: ApiAdminrgpdoperationsGetCollectionResponse200._read_totalItems(
      json['totalItems'],
    ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => RgpdOperationLogJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiAdminrgpdoperationsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiAdminrgpdoperationsGetCollectionResponse200._readExtras(
            ApiAdminrgpdoperationsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ApiAdminrgpdoperationsGetCollectionResponse200ToJson(
  ApiAdminrgpdoperationsGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiAdminrgpdoperationsGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
