// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_jsonld_conflicts_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewJsonldConflictsItem
_$HolidayPlanPreviewJsonldConflictsItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['constraintId', 'endDate', 'startDate'],
    requiredKeys: const ['constraintId', 'endDate', 'startDate'],
    disallowNullValues: const ['constraintId', 'endDate', 'startDate'],
  );
  return HolidayPlanPreviewJsonldConflictsItem(
    constraintId: json['constraintId'] as String,
    endDate: json['endDate'] as String,
    startDate: json['startDate'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewJsonldConflictsItemToJson(
  HolidayPlanPreviewJsonldConflictsItem instance,
) => <String, dynamic>{
  'constraintId': instance.constraintId,
  'endDate': instance.endDate,
  'startDate': instance.startDate,
};
