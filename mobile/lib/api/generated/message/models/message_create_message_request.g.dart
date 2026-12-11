// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_create_message_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageCreateMessageRequest _$MessageCreateMessageRequestFromJson(
  Map<String, dynamic> json,
) => MessageCreateMessageRequest(
  text: json['text'] as String?,
  additionalProperties:
      MessageCreateMessageRequest._extras(json, 'additionalProperties') == null
      ? const {}
      : MessageCreateMessageRequest._readExtras(
          MessageCreateMessageRequest._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$MessageCreateMessageRequestToJson(
  MessageCreateMessageRequest instance,
) => <String, dynamic>{'text': ?instance.text};
