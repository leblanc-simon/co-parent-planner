// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_jsonld_discussion_versions_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanJsonldDiscussionVersionsItem
_$HolidayPlanJsonldDiscussionVersionsItemFromJson(Map<String, dynamic> json) {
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
  return HolidayPlanJsonldDiscussionVersionsItem(
    authorMembershipId: json['authorMembershipId'] as String?,
    authorSlot: json['authorSlot'] as String?,
    changes: (json['changes'] as List<dynamic>)
        .map(
          (e) => HolidayPlanJsonldDiscussionVersionsItemChangesItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    countA: HolidayPlanJsonldDiscussionVersionsItem._read_countA(
      json['countA'],
    ),
    countB: HolidayPlanJsonldDiscussionVersionsItem._read_countB(
      json['countB'],
    ),
    note: json['note'] as String?,
    number: HolidayPlanJsonldDiscussionVersionsItem._read_number(
      json['number'],
    ),
    plan: json['plan'] as Map<String, dynamic>,
    sentAt: json['sentAt'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanJsonldDiscussionVersionsItemToJson(
  HolidayPlanJsonldDiscussionVersionsItem instance,
) => <String, dynamic>{
  'authorMembershipId': instance.authorMembershipId,
  'authorSlot': instance.authorSlot,
  'changes': instance.changes.map((e) => e.toJson()).toList(),
  'countA': ?HolidayPlanJsonldDiscussionVersionsItem._write_countA(
    instance.countA,
  ),
  'countB': ?HolidayPlanJsonldDiscussionVersionsItem._write_countB(
    instance.countB,
  ),
  'note': instance.note,
  'number': ?HolidayPlanJsonldDiscussionVersionsItem._write_number(
    instance.number,
  ),
  'plan': instance.plan,
  'sentAt': instance.sentAt,
};
