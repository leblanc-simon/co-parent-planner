// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_plan_handovers_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewPlanHandoversItem
_$HolidayPlanPreviewPlanHandoversItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['date', 'time'],
    requiredKeys: const ['date', 'time'],
    disallowNullValues: const ['date'],
  );
  return HolidayPlanPreviewPlanHandoversItem(
    date: json['date'] as String,
    time: json['time'] as String?,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewPlanHandoversItemToJson(
  HolidayPlanPreviewPlanHandoversItem instance,
) => <String, dynamic>{'date': instance.date, 'time': instance.time};
