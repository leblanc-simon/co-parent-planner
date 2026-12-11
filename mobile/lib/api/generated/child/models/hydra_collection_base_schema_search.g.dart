// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hydra_collection_base_schema_search.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HydraCollectionBaseSchemaSearch _$HydraCollectionBaseSchemaSearchFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const [
      '@type',
      'template',
      'variableRepresentation',
      'mapping',
    ],
  );
  return HydraCollectionBaseSchemaSearch(
    type: json['@type'] as String?,
    template: json['template'] as String?,
    variableRepresentation: json['variableRepresentation'] as String?,
    mapping: (json['mapping'] as List<dynamic>?)
        ?.map(
          (e) => HydraCollectionBaseSchemaSearchMappingItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    additionalProperties:
        HydraCollectionBaseSchemaSearch._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : HydraCollectionBaseSchemaSearch._readExtras(
            HydraCollectionBaseSchemaSearch._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$HydraCollectionBaseSchemaSearchToJson(
  HydraCollectionBaseSchemaSearch instance,
) => <String, dynamic>{
  '@type': ?instance.type,
  'template': ?instance.template,
  'variableRepresentation': ?instance.variableRepresentation,
  'mapping': ?instance.mapping?.map((e) => e.toJson()).toList(),
};
