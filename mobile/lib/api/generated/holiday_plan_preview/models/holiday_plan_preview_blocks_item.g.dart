// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_blocks_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewBlocksItem _$HolidayPlanPreviewBlocksItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['endDate', 'slot', 'startDate'],
    requiredKeys: const ['endDate', 'slot', 'startDate'],
    disallowNullValues: const ['endDate', 'slot', 'startDate'],
  );
  return HolidayPlanPreviewBlocksItem(
    endDate: json['endDate'] as String,
    slot: json['slot'] as String,
    startDate: json['startDate'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewBlocksItemToJson(
  HolidayPlanPreviewBlocksItem instance,
) => <String, dynamic>{
  'endDate': instance.endDate,
  'slot': instance.slot,
  'startDate': instance.startDate,
};
