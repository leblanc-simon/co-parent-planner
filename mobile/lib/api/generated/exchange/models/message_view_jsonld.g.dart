// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_view_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageViewJsonld _$MessageViewJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['id', 'text', 'sentAt']);
  return MessageViewJsonld(
    id: MessageViewJsonld._presentValue(json, 'id') == null
        ? ""
        : MessageViewJsonld._read_id(
            MessageViewJsonld._presentValue(json, 'id') as Object,
          ),
    authorMembershipId: json['authorMembershipId'] as String?,
    authorName: json['authorName'] as String?,
    authorColor: json['authorColor'] as String?,
    text: MessageViewJsonld._presentValue(json, 'text') == null
        ? ""
        : MessageViewJsonld._read_text(
            MessageViewJsonld._presentValue(json, 'text') as Object,
          ),
    sentAt: MessageViewJsonld._presentValue(json, 'sentAt') == null
        ? ""
        : MessageViewJsonld._read_sentAt(
            MessageViewJsonld._presentValue(json, 'sentAt') as Object,
          ),
    additionalProperties:
        MessageViewJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : MessageViewJsonld._readExtras(
            MessageViewJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MessageViewJsonldToJson(MessageViewJsonld instance) =>
    <String, dynamic>{
      'id': ?MessageViewJsonld._write_id(instance.id),
      'authorMembershipId': ?instance.authorMembershipId,
      'authorName': ?instance.authorName,
      'authorColor': ?instance.authorColor,
      'text': ?MessageViewJsonld._write_text(instance.text),
      'sentAt': ?MessageViewJsonld._write_sentAt(instance.sentAt),
    };
