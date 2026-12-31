// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_changes_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewChangesItem _$HolidayPlanPreviewChangesItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['endDate', 'fromSlot', 'startDate', 'toSlot'],
    requiredKeys: const ['endDate', 'fromSlot', 'startDate', 'toSlot'],
    disallowNullValues: const ['endDate', 'fromSlot', 'startDate', 'toSlot'],
  );
  return HolidayPlanPreviewChangesItem(
    endDate: json['endDate'] as String,
    fromSlot: json['fromSlot'] as String,
    startDate: json['startDate'] as String,
    toSlot: json['toSlot'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewChangesItemToJson(
  HolidayPlanPreviewChangesItem instance,
) => <String, dynamic>{
  'endDate': instance.endDate,
  'fromSlot': instance.fromSlot,
  'startDate': instance.startDate,
  'toSlot': instance.toSlot,
};
