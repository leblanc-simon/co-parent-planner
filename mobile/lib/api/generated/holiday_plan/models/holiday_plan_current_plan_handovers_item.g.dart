// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_current_plan_handovers_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanCurrentPlanHandoversItem
_$HolidayPlanCurrentPlanHandoversItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['date', 'time'],
    requiredKeys: const ['date', 'time'],
    disallowNullValues: const ['date'],
  );
  return HolidayPlanCurrentPlanHandoversItem(
    date: json['date'] as String,
    time: json['time'] as String?,
  );
}

Map<String, dynamic> _$HolidayPlanCurrentPlanHandoversItemToJson(
  HolidayPlanCurrentPlanHandoversItem instance,
) => <String, dynamic>{'date': instance.date, 'time': instance.time};
