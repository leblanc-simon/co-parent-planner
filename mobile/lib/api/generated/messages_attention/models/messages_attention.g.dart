// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'messages_attention.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessagesAttention _$MessagesAttentionFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['familyId', 'count']);
  return MessagesAttention(
    familyId: MessagesAttention._presentValue(json, 'familyId') == null
        ? ""
        : MessagesAttention._read_familyId(
            MessagesAttention._presentValue(json, 'familyId') as Object,
          ),
    count: MessagesAttention._presentValue(json, 'count') == null
        ? 0
        : MessagesAttention._read_count(
            MessagesAttention._presentValue(json, 'count') as Object,
          ),
    additionalProperties:
        MessagesAttention._extras(json, 'additionalProperties') == null
        ? const {}
        : MessagesAttention._readExtras(
            MessagesAttention._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MessagesAttentionToJson(MessagesAttention instance) =>
    <String, dynamic>{
      'familyId': ?MessagesAttention._write_familyId(instance.familyId),
      'count': ?MessagesAttention._write_count(instance.count),
    };
