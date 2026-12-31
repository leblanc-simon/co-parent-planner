// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_current_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewCurrentPlan _$HolidayPlanPreviewCurrentPlanFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['firstSlot', 'handovers', 'template'],
    requiredKeys: const ['firstSlot', 'handovers', 'template'],
    disallowNullValues: const ['firstSlot', 'handovers', 'template'],
  );
  return HolidayPlanPreviewCurrentPlan(
    firstSlot: json['firstSlot'] as String,
    handovers: (json['handovers'] as List<dynamic>)
        .map(
          (e) => HolidayPlanPreviewCurrentPlanHandoversItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    template: json['template'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewCurrentPlanToJson(
  HolidayPlanPreviewCurrentPlan instance,
) => <String, dynamic>{
  'firstSlot': instance.firstSlot,
  'handovers': instance.handovers.map((e) => e.toJson()).toList(),
  'template': instance.template,
};
