// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_holiday_plan_accept_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanHolidayPlanAcceptRequest
_$HolidayPlanHolidayPlanAcceptRequestFromJson(Map<String, dynamic> json) =>
    HolidayPlanHolidayPlanAcceptRequest(
      number: HolidayPlanHolidayPlanAcceptRequest._read_number(json['number']),
      additionalProperties:
          HolidayPlanHolidayPlanAcceptRequest._extras(
                json,
                'additionalProperties',
              ) ==
              null
          ? const {}
          : HolidayPlanHolidayPlanAcceptRequest._readExtras(
              HolidayPlanHolidayPlanAcceptRequest._extras(
                json,
                'additionalProperties',
              ),
            ),
    );

Map<String, dynamic> _$HolidayPlanHolidayPlanAcceptRequestToJson(
  HolidayPlanHolidayPlanAcceptRequest instance,
) => <String, dynamic>{
  'number': ?HolidayPlanHolidayPlanAcceptRequest._write_number(instance.number),
};
