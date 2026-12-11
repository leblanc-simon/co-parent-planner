// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hydra_collection_base_schema_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HydraCollectionBaseSchemaView _$HydraCollectionBaseSchemaViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['@id', '@type']);
  return HydraCollectionBaseSchemaView(
    id: json['@id'] as String?,
    type: json['@type'] as String?,
    first: json['first'] as String?,
    last: json['last'] as String?,
    previous: json['previous'] as String?,
    next: json['next'] as String?,
    additionalProperties:
        HydraCollectionBaseSchemaView._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : HydraCollectionBaseSchemaView._readExtras(
            HydraCollectionBaseSchemaView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HydraCollectionBaseSchemaViewToJson(
  HydraCollectionBaseSchemaView instance,
) => <String, dynamic>{
  '@id': ?instance.id,
  '@type': ?instance.type,
  'first': ?instance.first,
  'last': ?instance.last,
  'previous': ?instance.previous,
  'next': ?instance.next,
};
