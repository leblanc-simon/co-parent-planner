// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_conflicts_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewConflictsItem _$HolidayPlanPreviewConflictsItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['constraintId', 'endDate', 'startDate'],
    requiredKeys: const ['constraintId', 'endDate', 'startDate'],
    disallowNullValues: const ['constraintId', 'endDate', 'startDate'],
  );
  return HolidayPlanPreviewConflictsItem(
    constraintId: json['constraintId'] as String,
    endDate: json['endDate'] as String,
    startDate: json['startDate'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewConflictsItemToJson(
  HolidayPlanPreviewConflictsItem instance,
) => <String, dynamic>{
  'constraintId': instance.constraintId,
  'endDate': instance.endDate,
  'startDate': instance.startDate,
};
