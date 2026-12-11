// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hydra_collection_base_schema_no_pagination.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HydraCollectionBaseSchemaNoPagination
_$HydraCollectionBaseSchemaNoPaginationFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['totalItems', 'search']);
  return HydraCollectionBaseSchemaNoPagination(
    totalItems: HydraCollectionBaseSchemaNoPagination._read_totalItems(
      json['totalItems'],
    ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    additionalProperties:
        HydraCollectionBaseSchemaNoPagination._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : HydraCollectionBaseSchemaNoPagination._readExtras(
            HydraCollectionBaseSchemaNoPagination._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$HydraCollectionBaseSchemaNoPaginationToJson(
  HydraCollectionBaseSchemaNoPagination instance,
) => <String, dynamic>{
  'totalItems': ?HydraCollectionBaseSchemaNoPagination._write_totalItems(
    instance.totalItems,
  ),
  'search': ?instance.search?.toJson(),
};
