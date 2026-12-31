// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_jsonld_plan_handovers_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewJsonldPlanHandoversItem
_$HolidayPlanPreviewJsonldPlanHandoversItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['date', 'time'],
    requiredKeys: const ['date', 'time'],
    disallowNullValues: const ['date'],
  );
  return HolidayPlanPreviewJsonldPlanHandoversItem(
    date: json['date'] as String,
    time: json['time'] as String?,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewJsonldPlanHandoversItemToJson(
  HolidayPlanPreviewJsonldPlanHandoversItem instance,
) => <String, dynamic>{'date': instance.date, 'time': instance.time};
