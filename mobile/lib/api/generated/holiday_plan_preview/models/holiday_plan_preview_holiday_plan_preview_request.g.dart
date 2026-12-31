// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_holiday_plan_preview_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewHolidayPlanPreviewRequest
_$HolidayPlanPreviewHolidayPlanPreviewRequestFromJson(
  Map<String, dynamic> json,
) => HolidayPlanPreviewHolidayPlanPreviewRequest(
  plan: json['plan'] as Map<String, dynamic>?,
  template: json['template'] as String?,
  firstSlot: json['firstSlot'] as String?,
  weekday: HolidayPlanPreviewHolidayPlanPreviewRequest._read_weekday(
    json['weekday'],
  ),
  time: json['time'] as String?,
  additionalProperties:
      HolidayPlanPreviewHolidayPlanPreviewRequest._extras(
            json,
            'additionalProperties',
          ) ==
          null
      ? const {}
      : HolidayPlanPreviewHolidayPlanPreviewRequest._readExtras(
          HolidayPlanPreviewHolidayPlanPreviewRequest._extras(
            json,
            'additionalProperties',
          ),
        ),
);

Map<String, dynamic> _$HolidayPlanPreviewHolidayPlanPreviewRequestToJson(
  HolidayPlanPreviewHolidayPlanPreviewRequest instance,
) => <String, dynamic>{
  'plan': ?instance.plan,
  'template': ?instance.template,
  'firstSlot': ?instance.firstSlot,
  'weekday': ?HolidayPlanPreviewHolidayPlanPreviewRequest._write_weekday(
    instance.weekday,
  ),
  'time': ?instance.time,
};
