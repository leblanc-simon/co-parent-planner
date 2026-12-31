// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_discussion_versions_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanDiscussionVersionsItem _$HolidayPlanDiscussionVersionsItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'authorMembershipId',
      'authorSlot',
      'changes',
      'countA',
      'countB',
      'note',
      'number',
      'plan',
      'sentAt',
    ],
    requiredKeys: const [
      'authorMembershipId',
      'authorSlot',
      'changes',
      'countA',
      'countB',
      'note',
      'number',
      'plan',
      'sentAt',
    ],
    disallowNullValues: const [
      'changes',
      'countA',
      'countB',
      'number',
      'plan',
      'sentAt',
    ],
  );
  return HolidayPlanDiscussionVersionsItem(
    authorMembershipId: json['authorMembershipId'] as String?,
    authorSlot: json['authorSlot'] as String?,
    changes: (json['changes'] as List<dynamic>)
        .map(
          (e) => HolidayPlanDiscussionVersionsItemChangesItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    countA: HolidayPlanDiscussionVersionsItem._read_countA(json['countA']),
    countB: HolidayPlanDiscussionVersionsItem._read_countB(json['countB']),
    note: json['note'] as String?,
    number: HolidayPlanDiscussionVersionsItem._read_number(json['number']),
    plan: json['plan'] as Map<String, dynamic>,
    sentAt: json['sentAt'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanDiscussionVersionsItemToJson(
  HolidayPlanDiscussionVersionsItem instance,
) => <String, dynamic>{
  'authorMembershipId': instance.authorMembershipId,
  'authorSlot': instance.authorSlot,
  'changes': instance.changes.map((e) => e.toJson()).toList(),
  'countA': ?HolidayPlanDiscussionVersionsItem._write_countA(instance.countA),
  'countB': ?HolidayPlanDiscussionVersionsItem._write_countB(instance.countB),
  'note': instance.note,
  'number': ?HolidayPlanDiscussionVersionsItem._write_number(instance.number),
  'plan': instance.plan,
  'sentAt': instance.sentAt,
};
