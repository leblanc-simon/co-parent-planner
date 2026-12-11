// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'school_holiday_update_rule_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SchoolHolidayUpdateRuleRequest _$SchoolHolidayUpdateRuleRequestFromJson(
  Map<String, dynamic> json,
) => SchoolHolidayUpdateRuleRequest(
  kind: json['kind'] as String?,
  params: json['params'] as Map<String, dynamic>?,
  additionalProperties:
      SchoolHolidayUpdateRuleRequest._extras(json, 'additionalProperties') ==
          null
      ? const {}
      : SchoolHolidayUpdateRuleRequest._readExtras(
          SchoolHolidayUpdateRuleRequest._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$SchoolHolidayUpdateRuleRequestToJson(
  SchoolHolidayUpdateRuleRequest instance,
) => <String, dynamic>{'kind': ?instance.kind, 'params': ?instance.params};
