// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hydra_collection_base_schema.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HydraCollectionBaseSchema _$HydraCollectionBaseSchemaFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['totalItems', 'search', 'view']);
  return HydraCollectionBaseSchema(
    totalItems: HydraCollectionBaseSchema._read_totalItems(json['totalItems']),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    view: json['view'] == null
        ? null
        : HydraCollectionBaseSchemaView.fromJson(
            json['view'] as Map<String, dynamic>,
          ),
    additionalProperties:
        HydraCollectionBaseSchema._extras(json, 'additionalProperties') == null
        ? const {}
        : HydraCollectionBaseSchema._readExtras(
            HydraCollectionBaseSchema._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HydraCollectionBaseSchemaToJson(
  HydraCollectionBaseSchema instance,
) => <String, dynamic>{
  'totalItems': ?HydraCollectionBaseSchema._write_totalItems(
    instance.totalItems,
  ),
  'search': ?instance.search?.toJson(),
  'view': ?instance.view?.toJson(),
};
