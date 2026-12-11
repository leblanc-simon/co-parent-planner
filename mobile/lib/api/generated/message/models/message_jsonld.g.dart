// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageJsonld _$MessageJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'exchangeId',
      'text',
      'sentAt',
    ],
  );
  return MessageJsonld(
    context: !json.containsKey('@context')
        ? null
        : MessageJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: MessageJsonld._presentValue(json, 'id') == null
        ? ""
        : MessageJsonld._read_id2(
            MessageJsonld._presentValue(json, 'id') as Object,
          ),
    exchangeId: MessageJsonld._presentValue(json, 'exchangeId') == null
        ? ""
        : MessageJsonld._read_exchangeId(
            MessageJsonld._presentValue(json, 'exchangeId') as Object,
          ),
    authorMembershipId: json['authorMembershipId'] as String?,
    authorName: json['authorName'] as String?,
    authorColor: json['authorColor'] as String?,
    text: MessageJsonld._presentValue(json, 'text') == null
        ? ""
        : MessageJsonld._read_text(
            MessageJsonld._presentValue(json, 'text') as Object,
          ),
    sentAt: MessageJsonld._presentValue(json, 'sentAt') == null
        ? ""
        : MessageJsonld._read_sentAt(
            MessageJsonld._presentValue(json, 'sentAt') as Object,
          ),
    additionalProperties:
        MessageJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : MessageJsonld._readExtras(
            MessageJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MessageJsonldToJson(MessageJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': MessageJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?MessageJsonld._write_id2(instance.id2),
      'exchangeId': ?MessageJsonld._write_exchangeId(instance.exchangeId),
      'authorMembershipId': ?instance.authorMembershipId,
      'authorName': ?instance.authorName,
      'authorColor': ?instance.authorColor,
      'text': ?MessageJsonld._write_text(instance.text),
      'sentAt': ?MessageJsonld._write_sentAt(instance.sentAt),
    };
