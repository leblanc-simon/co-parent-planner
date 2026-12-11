// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_children_child_idnotes_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiChildrenChildIdnotesGetCollectionResponse200
_$ApiChildrenChildIdnotesGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiChildrenChildIdnotesGetCollectionResponse200(
    totalItems:
        ApiChildrenChildIdnotesGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => NoteJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiChildrenChildIdnotesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiChildrenChildIdnotesGetCollectionResponse200._readExtras(
            ApiChildrenChildIdnotesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ApiChildrenChildIdnotesGetCollectionResponse200ToJson(
  ApiChildrenChildIdnotesGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiChildrenChildIdnotesGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
