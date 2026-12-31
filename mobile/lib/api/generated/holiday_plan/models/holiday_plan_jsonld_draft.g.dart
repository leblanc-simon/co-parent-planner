// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_jsonld_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanJsonldDraft _$HolidayPlanJsonldDraftFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['note', 'plan', 'updatedAt'],
    requiredKeys: const ['note', 'plan', 'updatedAt'],
    disallowNullValues: const ['plan', 'updatedAt'],
  );
  return HolidayPlanJsonldDraft(
    note: json['note'] as String?,
    plan: json['plan'] as Map<String, dynamic>,
    updatedAt: json['updatedAt'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanJsonldDraftToJson(
  HolidayPlanJsonldDraft instance,
) => <String, dynamic>{
  'note': instance.note,
  'plan': instance.plan,
  'updatedAt': instance.updatedAt,
};
