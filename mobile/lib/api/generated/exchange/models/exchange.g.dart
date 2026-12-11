// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Exchange _$ExchangeFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'type',
      'title',
      'status',
      'overdue',
      'createdAt',
      'messageCount',
      'awaitingVoters',
      'myVoteMaySettle',
      'hasUnread',
      'version',
      'options',
      'messages',
    ],
  );
  return Exchange(
    id: Exchange._presentValue(json, 'id') == null
        ? ""
        : Exchange._read_id(Exchange._presentValue(json, 'id') as Object),
    type: Exchange._presentValue(json, 'type') == null
        ? ""
        : Exchange._read_type(Exchange._presentValue(json, 'type') as Object),
    title: Exchange._presentValue(json, 'title') == null
        ? ""
        : Exchange._read_title(Exchange._presentValue(json, 'title') as Object),
    body: json['body'] as String?,
    childId: json['childId'] as String?,
    childName: json['childName'] as String?,
    authorMembershipId: json['authorMembershipId'] as String?,
    authorName: json['authorName'] as String?,
    authorColor: json['authorColor'] as String?,
    deadline: json['deadline'] as String?,
    status: Exchange._presentValue(json, 'status') == null
        ? ""
        : Exchange._read_status(
            Exchange._presentValue(json, 'status') as Object,
          ),
    decidedOptionId: json['decidedOptionId'] as String?,
    overdue: Exchange._presentValue(json, 'overdue') == null
        ? false
        : Exchange._read_overdue(
            Exchange._presentValue(json, 'overdue') as Object,
          ),
    createdAt: Exchange._presentValue(json, 'createdAt') == null
        ? ""
        : Exchange._read_createdAt(
            Exchange._presentValue(json, 'createdAt') as Object,
          ),
    messageCount: Exchange._presentValue(json, 'messageCount') == null
        ? 0
        : Exchange._read_messageCount(
            Exchange._presentValue(json, 'messageCount') as Object,
          ),
    myVotedOptionId: json['myVotedOptionId'] as String?,
    awaitingVoters: (json['awaitingVoters'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    myVoteMaySettle: Exchange._presentValue(json, 'myVoteMaySettle') == null
        ? false
        : Exchange._read_myVoteMaySettle(
            Exchange._presentValue(json, 'myVoteMaySettle') as Object,
          ),
    lastMessageAt: json['lastMessageAt'] as String?,
    hasUnread: Exchange._presentValue(json, 'hasUnread') == null
        ? false
        : Exchange._read_hasUnread(
            Exchange._presentValue(json, 'hasUnread') as Object,
          ),
    version: Exchange._presentValue(json, 'version') == null
        ? 1
        : Exchange._read_version(
            Exchange._presentValue(json, 'version') as Object,
          ),
    options: (json['options'] as List<dynamic>?)
        ?.map((e) => OptionView.fromJson(e as Map<String, dynamic>))
        .toList(),
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => MessageView.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties: Exchange._extras(json, 'additionalProperties') == null
        ? const {}
        : Exchange._readExtras(Exchange._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ExchangeToJson(Exchange instance) => <String, dynamic>{
  'id': ?Exchange._write_id(instance.id),
  'type': ?Exchange._write_type(instance.type),
  'title': ?Exchange._write_title(instance.title),
  'body': ?instance.body,
  'childId': ?instance.childId,
  'childName': ?instance.childName,
  'authorMembershipId': ?instance.authorMembershipId,
  'authorName': ?instance.authorName,
  'authorColor': ?instance.authorColor,
  'deadline': ?instance.deadline,
  'status': ?Exchange._write_status(instance.status),
  'decidedOptionId': ?instance.decidedOptionId,
  'overdue': ?Exchange._write_overdue(instance.overdue),
  'createdAt': ?Exchange._write_createdAt(instance.createdAt),
  'messageCount': ?Exchange._write_messageCount(instance.messageCount),
  'myVotedOptionId': ?instance.myVotedOptionId,
  'awaitingVoters': ?instance.awaitingVoters,
  'myVoteMaySettle': ?Exchange._write_myVoteMaySettle(instance.myVoteMaySettle),
  'lastMessageAt': ?instance.lastMessageAt,
  'hasUnread': ?Exchange._write_hasUnread(instance.hasUnread),
  'version': ?Exchange._write_version(instance.version),
  'options': ?instance.options?.map((e) => e.toJson()).toList(),
  'messages': ?instance.messages?.map((e) => e.toJson()).toList(),
};
