// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_jsonld_current_plan_handovers_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewJsonldCurrentPlanHandoversItem
_$HolidayPlanPreviewJsonldCurrentPlanHandoversItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['date', 'time'],
    requiredKeys: const ['date', 'time'],
    disallowNullValues: const ['date'],
  );
  return HolidayPlanPreviewJsonldCurrentPlanHandoversItem(
    date: json['date'] as String,
    time: json['time'] as String?,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewJsonldCurrentPlanHandoversItemToJson(
  HolidayPlanPreviewJsonldCurrentPlanHandoversItem instance,
) => <String, dynamic>{'date': instance.date, 'time': instance.time};
