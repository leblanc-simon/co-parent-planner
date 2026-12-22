// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangeJsonld _$ExchangeJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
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
  return ExchangeJsonld(
    context: !json.containsKey('@context')
        ? null
        : ExchangeJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: ExchangeJsonld._presentValue(json, 'id') == null
        ? ""
        : ExchangeJsonld._read_id2(
            ExchangeJsonld._presentValue(json, 'id') as Object,
          ),
    nature: ExchangeJsonld._presentValue(json, 'nature') == null
        ? "topic"
        : ExchangeJsonld._read_nature(
            ExchangeJsonld._presentValue(json, 'nature') as Object,
          ),
    type2: json['type'] as String?,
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
    lastActivityAt: ExchangeJsonld._presentValue(json, 'lastActivityAt') == null
        ? ""
        : ExchangeJsonld._read_lastActivityAt(
            ExchangeJsonld._presentValue(json, 'lastActivityAt') as Object,
          ),
    acknowledgedBy: (json['acknowledgedBy'] as List<dynamic>?)
        ?.map(
          (e) => AcknowledgementViewJsonld.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    myAcknowledgedAt: json['myAcknowledgedAt'] as String?,
    canAcknowledge: ExchangeJsonld._presentValue(json, 'canAcknowledge') == null
        ? false
        : ExchangeJsonld._read_canAcknowledge(
            ExchangeJsonld._presentValue(json, 'canAcknowledge') as Object,
          ),
    unreadReplyCount:
        ExchangeJsonld._presentValue(json, 'unreadReplyCount') == null
        ? 0
        : ExchangeJsonld._read_unreadReplyCount(
            ExchangeJsonld._presentValue(json, 'unreadReplyCount') as Object,
          ),
    status: ExchangeJsonld._presentValue(json, 'status') == null
        ? ""
        : ExchangeJsonld._read_status(
            ExchangeJsonld._presentValue(json, 'status') as Object,
          ),
    decidedOptionId: json['decidedOptionId'] as String?,
    overdue: ExchangeJsonld._presentValue(json, 'overdue') == null
        ? false
        : ExchangeJsonld._read_overdue(
            ExchangeJsonld._presentValue(json, 'overdue') as Object,
          ),
    createdAt: ExchangeJsonld._presentValue(json, 'createdAt') == null
        ? ""
        : ExchangeJsonld._read_createdAt(
            ExchangeJsonld._presentValue(json, 'createdAt') as Object,
          ),
    messageCount: ExchangeJsonld._presentValue(json, 'messageCount') == null
        ? 0
        : ExchangeJsonld._read_messageCount(
            ExchangeJsonld._presentValue(json, 'messageCount') as Object,
          ),
    myVotedOptionId: json['myVotedOptionId'] as String?,
    awaitingVoters: (json['awaitingVoters'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    myVoteMaySettle:
        ExchangeJsonld._presentValue(json, 'myVoteMaySettle') == null
        ? false
        : ExchangeJsonld._read_myVoteMaySettle(
            ExchangeJsonld._presentValue(json, 'myVoteMaySettle') as Object,
          ),
    lastMessageAt: json['lastMessageAt'] as String?,
    hasUnread: ExchangeJsonld._presentValue(json, 'hasUnread') == null
        ? false
        : ExchangeJsonld._read_hasUnread(
            ExchangeJsonld._presentValue(json, 'hasUnread') as Object,
          ),
    version: ExchangeJsonld._presentValue(json, 'version') == null
        ? 1
        : ExchangeJsonld._read_version(
            ExchangeJsonld._presentValue(json, 'version') as Object,
          ),
    options: (json['options'] as List<dynamic>?)
        ?.map((e) => OptionViewJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => MessageViewJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ExchangeJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : ExchangeJsonld._readExtras(
            ExchangeJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExchangeJsonldToJson(
  ExchangeJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ExchangeJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?ExchangeJsonld._write_id2(instance.id2),
  'nature': ?ExchangeJsonld._write_nature(instance.nature),
  'type': ?instance.type2,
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
  'lastActivityAt': ?ExchangeJsonld._write_lastActivityAt(
    instance.lastActivityAt,
  ),
  'acknowledgedBy': ?instance.acknowledgedBy?.map((e) => e.toJson()).toList(),
  'myAcknowledgedAt': ?instance.myAcknowledgedAt,
  'canAcknowledge': ?ExchangeJsonld._write_canAcknowledge(
    instance.canAcknowledge,
  ),
  'unreadReplyCount': ?ExchangeJsonld._write_unreadReplyCount(
    instance.unreadReplyCount,
  ),
  'status': ?ExchangeJsonld._write_status(instance.status),
  'decidedOptionId': ?instance.decidedOptionId,
  'overdue': ?ExchangeJsonld._write_overdue(instance.overdue),
  'createdAt': ?ExchangeJsonld._write_createdAt(instance.createdAt),
  'messageCount': ?ExchangeJsonld._write_messageCount(instance.messageCount),
  'myVotedOptionId': ?instance.myVotedOptionId,
  'awaitingVoters': ?instance.awaitingVoters,
  'myVoteMaySettle': ?ExchangeJsonld._write_myVoteMaySettle(
    instance.myVoteMaySettle,
  ),
  'lastMessageAt': ?instance.lastMessageAt,
  'hasUnread': ?ExchangeJsonld._write_hasUnread(instance.hasUnread),
  'version': ?ExchangeJsonld._write_version(instance.version),
  'options': ?instance.options?.map((e) => e.toJson()).toList(),
  'messages': ?instance.messages?.map((e) => e.toJson()).toList(),
};
