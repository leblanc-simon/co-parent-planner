// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'messages_attention_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessagesAttentionJsonld _$MessagesAttentionJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'familyId', 'count'],
  );
  return MessagesAttentionJsonld(
    context: !json.containsKey('@context')
        ? null
        : MessagesAttentionJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    familyId: MessagesAttentionJsonld._presentValue(json, 'familyId') == null
        ? ""
        : MessagesAttentionJsonld._read_familyId(
            MessagesAttentionJsonld._presentValue(json, 'familyId') as Object,
          ),
    count: MessagesAttentionJsonld._presentValue(json, 'count') == null
        ? 0
        : MessagesAttentionJsonld._read_count(
            MessagesAttentionJsonld._presentValue(json, 'count') as Object,
          ),
    additionalProperties:
        MessagesAttentionJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : MessagesAttentionJsonld._readExtras(
            MessagesAttentionJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MessagesAttentionJsonldToJson(
  MessagesAttentionJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': MessagesAttentionJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'familyId': ?MessagesAttentionJsonld._write_familyId(instance.familyId),
  'count': ?MessagesAttentionJsonld._write_count(instance.count),
};
