// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageView _$MessageViewFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['id', 'text', 'sentAt']);
  return MessageView(
    id: MessageView._presentValue(json, 'id') == null
        ? ""
        : MessageView._read_id(MessageView._presentValue(json, 'id') as Object),
    authorMembershipId: json['authorMembershipId'] as String?,
    authorName: json['authorName'] as String?,
    authorColor: json['authorColor'] as String?,
    text: MessageView._presentValue(json, 'text') == null
        ? ""
        : MessageView._read_text(
            MessageView._presentValue(json, 'text') as Object,
          ),
    sentAt: MessageView._presentValue(json, 'sentAt') == null
        ? ""
        : MessageView._read_sentAt(
            MessageView._presentValue(json, 'sentAt') as Object,
          ),
    additionalProperties:
        MessageView._extras(json, 'additionalProperties') == null
        ? const {}
        : MessageView._readExtras(
            MessageView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MessageViewToJson(MessageView instance) =>
    <String, dynamic>{
      'id': ?MessageView._write_id(instance.id),
      'authorMembershipId': ?instance.authorMembershipId,
      'authorName': ?instance.authorName,
      'authorColor': ?instance.authorColor,
      'text': ?MessageView._write_text(instance.text),
      'sentAt': ?MessageView._write_sentAt(instance.sentAt),
    };
