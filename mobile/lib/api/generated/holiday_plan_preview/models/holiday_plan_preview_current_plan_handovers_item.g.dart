// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_current_plan_handovers_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewCurrentPlanHandoversItem
_$HolidayPlanPreviewCurrentPlanHandoversItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['date', 'time'],
    requiredKeys: const ['date', 'time'],
    disallowNullValues: const ['date'],
  );
  return HolidayPlanPreviewCurrentPlanHandoversItem(
    date: json['date'] as String,
    time: json['time'] as String?,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewCurrentPlanHandoversItemToJson(
  HolidayPlanPreviewCurrentPlanHandoversItem instance,
) => <String, dynamic>{'date': instance.date, 'time': instance.time};
