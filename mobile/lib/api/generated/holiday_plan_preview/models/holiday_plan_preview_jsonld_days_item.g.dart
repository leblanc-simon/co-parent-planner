// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_jsonld_days_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewJsonldDaysItem _$HolidayPlanPreviewJsonldDaysItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['date', 'slot'],
    requiredKeys: const ['date', 'slot'],
    disallowNullValues: const ['date', 'slot'],
  );
  return HolidayPlanPreviewJsonldDaysItem(
    date: json['date'] as String,
    slot: json['slot'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewJsonldDaysItemToJson(
  HolidayPlanPreviewJsonldDaysItem instance,
) => <String, dynamic>{'date': instance.date, 'slot': instance.slot};
