// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_jsonld_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewJsonldPlan _$HolidayPlanPreviewJsonldPlanFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['firstSlot', 'handovers', 'template'],
    requiredKeys: const ['firstSlot', 'handovers', 'template'],
    disallowNullValues: const ['firstSlot', 'handovers', 'template'],
  );
  return HolidayPlanPreviewJsonldPlan(
    firstSlot: json['firstSlot'] as String,
    handovers: (json['handovers'] as List<dynamic>)
        .map(
          (e) => HolidayPlanPreviewJsonldPlanHandoversItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    template: json['template'] as String,
  );
}

Map<String, dynamic> _$HolidayPlanPreviewJsonldPlanToJson(
  HolidayPlanPreviewJsonldPlan instance,
) => <String, dynamic>{
  'firstSlot': instance.firstSlot,
  'handovers': instance.handovers.map((e) => e.toJson()).toList(),
  'template': instance.template,
};
