// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_days_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewDaysItem _$HolidayPlanPreviewDaysItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['date', 'slot'],
    requiredKeys: const ['date', 'slot'],
    disallowNullValues: const ['date', 'slot'],
  );
  return HolidayPlanPreviewDaysItem(
    date: json['date'] as String,
    slot: json['slot'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewDaysItemToJson(
  HolidayPlanPreviewDaysItem instance,
) => <String, dynamic>{'date': instance.date, 'slot': instance.slot};
