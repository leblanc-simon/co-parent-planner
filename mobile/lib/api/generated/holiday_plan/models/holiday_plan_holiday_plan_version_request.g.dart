// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_holiday_plan_version_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanHolidayPlanVersionRequest
_$HolidayPlanHolidayPlanVersionRequestFromJson(Map<String, dynamic> json) =>
    HolidayPlanHolidayPlanVersionRequest(
      plan: json['plan'] as Map<String, dynamic>?,
      note: json['note'] as String?,
      additionalProperties:
          HolidayPlanHolidayPlanVersionRequest._extras(
                json,
                'additionalProperties',
              ) ==
              null
          ? const {}
          : HolidayPlanHolidayPlanVersionRequest._readExtras(
              HolidayPlanHolidayPlanVersionRequest._extras(
                json,
                'additionalProperties',
              ),
            ),
    );

Map<String, dynamic> _$HolidayPlanHolidayPlanVersionRequestToJson(
  HolidayPlanHolidayPlanVersionRequest instance,
) => <String, dynamic>{'plan': ?instance.plan, 'note': ?instance.note};
