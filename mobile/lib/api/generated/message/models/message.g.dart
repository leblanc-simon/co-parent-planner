// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Message _$MessageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['id', 'exchangeId', 'text', 'sentAt'],
  );
  return Message(
    id: Message._presentValue(json, 'id') == null
        ? ""
        : Message._read_id(Message._presentValue(json, 'id') as Object),
    exchangeId: Message._presentValue(json, 'exchangeId') == null
        ? ""
        : Message._read_exchangeId(
            Message._presentValue(json, 'exchangeId') as Object,
          ),
    authorMembershipId: json['authorMembershipId'] as String?,
    authorName: json['authorName'] as String?,
    authorColor: json['authorColor'] as String?,
    text: Message._presentValue(json, 'text') == null
        ? ""
        : Message._read_text(Message._presentValue(json, 'text') as Object),
    sentAt: Message._presentValue(json, 'sentAt') == null
        ? ""
        : Message._read_sentAt(Message._presentValue(json, 'sentAt') as Object),
    additionalProperties: Message._extras(json, 'additionalProperties') == null
        ? const {}
        : Message._readExtras(Message._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
  'id': ?Message._write_id(instance.id),
  'exchangeId': ?Message._write_exchangeId(instance.exchangeId),
  'authorMembershipId': ?instance.authorMembershipId,
  'authorName': ?instance.authorName,
  'authorColor': ?instance.authorColor,
  'text': ?Message._write_text(instance.text),
  'sentAt': ?Message._write_sentAt(instance.sentAt),
};
