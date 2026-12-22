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
      'nature',
      'stateParams',
      'lastActivityAt',
      'acknowledgedBy',
      'canAcknowledge',
      'unreadReplyCount',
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
    nature: Exchange._presentValue(json, 'nature') == null
        ? "topic"
        : Exchange._read_nature(
            Exchange._presentValue(json, 'nature') as Object,
          ),
    type: json['type'] as String?,
    title: json['title'] as String?,
    body: json['body'] as String?,
    childId: json['childId'] as String?,
    childName: json['childName'] as String?,
    authorMembershipId: json['authorMembershipId'] as String?,
    authorName: json['authorName'] as String?,
    authorColor: json['authorColor'] as String?,
    deadline: json['deadline'] as String?,
    concernedStart: json['concernedStart'] as String?,
    concernedEnd: json['concernedEnd'] as String?,
    assigneeMembershipId: json['assigneeMembershipId'] as String?,
    assigneeName: json['assigneeName'] as String?,
    remindOn: json['remindOn'] as String?,
    horizon: json['horizon'] as String?,
    stateKey: json['stateKey'] as String?,
    stateParams: (json['stateParams'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    promotedAt: json['promotedAt'] as String?,
    lastActivityAt: Exchange._presentValue(json, 'lastActivityAt') == null
        ? ""
        : Exchange._read_lastActivityAt(
            Exchange._presentValue(json, 'lastActivityAt') as Object,
          ),
    acknowledgedBy: (json['acknowledgedBy'] as List<dynamic>?)
        ?.map((e) => AcknowledgementView.fromJson(e as Map<String, dynamic>))
        .toList(),
    myAcknowledgedAt: json['myAcknowledgedAt'] as String?,
    canAcknowledge: Exchange._presentValue(json, 'canAcknowledge') == null
        ? false
        : Exchange._read_canAcknowledge(
            Exchange._presentValue(json, 'canAcknowledge') as Object,
          ),
    unreadReplyCount: Exchange._presentValue(json, 'unreadReplyCount') == null
        ? 0
        : Exchange._read_unreadReplyCount(
            Exchange._presentValue(json, 'unreadReplyCount') as Object,
          ),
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
  'nature': ?Exchange._write_nature(instance.nature),
  'type': ?instance.type,
  'title': ?instance.title,
  'body': ?instance.body,
  'childId': ?instance.childId,
  'childName': ?instance.childName,
  'authorMembershipId': ?instance.authorMembershipId,
  'authorName': ?instance.authorName,
  'authorColor': ?instance.authorColor,
  'deadline': ?instance.deadline,
  'concernedStart': ?instance.concernedStart,
  'concernedEnd': ?instance.concernedEnd,
  'assigneeMembershipId': ?instance.assigneeMembershipId,
  'assigneeName': ?instance.assigneeName,
  'remindOn': ?instance.remindOn,
  'horizon': ?instance.horizon,
  'stateKey': ?instance.stateKey,
  'stateParams': ?instance.stateParams,
  'promotedAt': ?instance.promotedAt,
  'lastActivityAt': ?Exchange._write_lastActivityAt(instance.lastActivityAt),
  'acknowledgedBy': ?instance.acknowledgedBy?.map((e) => e.toJson()).toList(),
  'myAcknowledgedAt': ?instance.myAcknowledgedAt,
  'canAcknowledge': ?Exchange._write_canAcknowledge(instance.canAcknowledge),
  'unreadReplyCount': ?Exchange._write_unreadReplyCount(
    instance.unreadReplyCount,
  ),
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
