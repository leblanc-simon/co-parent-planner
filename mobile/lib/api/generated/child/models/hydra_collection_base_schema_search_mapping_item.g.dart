// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hydra_collection_base_schema_search_mapping_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HydraCollectionBaseSchemaSearchMappingItem
_$HydraCollectionBaseSchemaSearchMappingItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['@type', 'variable', 'required']);
  return HydraCollectionBaseSchemaSearchMappingItem(
    type: json['@type'] as String?,
    variable: json['variable'] as String?,
    property: json['property'] as String?,
    required2: json['required'] as bool?,
    additionalProperties:
        HydraCollectionBaseSchemaSearchMappingItem._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : HydraCollectionBaseSchemaSearchMappingItem._readExtras(
            HydraCollectionBaseSchemaSearchMappingItem._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$HydraCollectionBaseSchemaSearchMappingItemToJson(
  HydraCollectionBaseSchemaSearchMappingItem instance,
) => <String, dynamic>{
  '@type': ?instance.type,
  'variable': ?instance.variable,
  'property': ?instance.property,
  'required': ?instance.required2,
};
