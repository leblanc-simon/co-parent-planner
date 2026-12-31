// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlan _$HolidayPlanFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['id', 'state', 'canNegotiate', 'canPropose'],
  );
  return HolidayPlan(
    id: HolidayPlan._presentValue(json, 'id') == null
        ? ""
        : HolidayPlan._read_id(HolidayPlan._presentValue(json, 'id') as Object),
    state: HolidayPlan._presentValue(json, 'state') == null
        ? "to_plan"
        : HolidayPlan._read_state(
            HolidayPlan._presentValue(json, 'state') as Object,
          ),
    ruleKind: json['ruleKind'] as String?,
    currentPlan: json['currentPlan'] == null
        ? null
        : HolidayPlanCurrentPlan.fromJson(
            json['currentPlan'] as Map<String, dynamic>,
          ),
    canNegotiate: HolidayPlan._presentValue(json, 'canNegotiate') == null
        ? false
        : HolidayPlan._read_canNegotiate(
            HolidayPlan._presentValue(json, 'canNegotiate') as Object,
          ),
    canPropose: HolidayPlan._presentValue(json, 'canPropose') == null
        ? false
        : HolidayPlan._read_canPropose(
            HolidayPlan._presentValue(json, 'canPropose') as Object,
          ),
    discussion: json['discussion'] == null
        ? null
        : HolidayPlanDiscussion.fromJson(
            json['discussion'] as Map<String, dynamic>,
          ),
    draft: json['draft'] == null
        ? null
        : HolidayPlanDraft.fromJson(json['draft'] as Map<String, dynamic>),
    additionalProperties:
        HolidayPlan._extras(json, 'additionalProperties') == null
        ? const {}
        : HolidayPlan._readExtras(
            HolidayPlan._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HolidayPlanToJson(HolidayPlan instance) =>
    <String, dynamic>{
      'id': ?HolidayPlan._write_id(instance.id),
      'state': ?HolidayPlan._write_state(instance.state),
      'ruleKind': ?instance.ruleKind,
      'currentPlan': ?instance.currentPlan?.toJson(),
      'canNegotiate': ?HolidayPlan._write_canNegotiate(instance.canNegotiate),
      'canPropose': ?HolidayPlan._write_canPropose(instance.canPropose),
      'discussion': ?instance.discussion?.toJson(),
      'draft': ?instance.draft?.toJson(),
    };
