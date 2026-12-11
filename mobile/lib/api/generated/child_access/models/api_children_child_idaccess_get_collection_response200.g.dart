// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_children_child_idaccess_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiChildrenChildIdaccessGetCollectionResponse200
_$ApiChildrenChildIdaccessGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiChildrenChildIdaccessGetCollectionResponse200(
    totalItems:
        ApiChildrenChildIdaccessGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => ChildAccessJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiChildrenChildIdaccessGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiChildrenChildIdaccessGetCollectionResponse200._readExtras(
            ApiChildrenChildIdaccessGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ApiChildrenChildIdaccessGetCollectionResponse200ToJson(
  ApiChildrenChildIdaccessGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiChildrenChildIdaccessGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
