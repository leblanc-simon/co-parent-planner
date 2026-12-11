// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hydra_item_base_schema.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HydraItemBaseSchema _$HydraItemBaseSchemaFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type'],
  );
  return HydraItemBaseSchema(
    context: !json.containsKey('@context')
        ? null
        : HydraItemBaseSchema._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    additionalProperties:
        HydraItemBaseSchema._extras(json, 'additionalProperties') == null
        ? const {}
        : HydraItemBaseSchema._readExtras(
            HydraItemBaseSchema._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HydraItemBaseSchemaToJson(
  HydraItemBaseSchema instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': HydraItemBaseSchema._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
};
