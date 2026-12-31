// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanJsonld _$HolidayPlanJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'state',
      'canNegotiate',
      'canPropose',
    ],
  );
  return HolidayPlanJsonld(
    context: !json.containsKey('@context')
        ? null
        : HolidayPlanJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: HolidayPlanJsonld._presentValue(json, 'id') == null
        ? ""
        : HolidayPlanJsonld._read_id2(
            HolidayPlanJsonld._presentValue(json, 'id') as Object,
          ),
    state: HolidayPlanJsonld._presentValue(json, 'state') == null
        ? "to_plan"
        : HolidayPlanJsonld._read_state(
            HolidayPlanJsonld._presentValue(json, 'state') as Object,
          ),
    ruleKind: json['ruleKind'] as String?,
    currentPlan: json['currentPlan'] == null
        ? null
        : HolidayPlanJsonldCurrentPlan.fromJson(
            json['currentPlan'] as Map<String, dynamic>,
          ),
    canNegotiate: HolidayPlanJsonld._presentValue(json, 'canNegotiate') == null
        ? false
        : HolidayPlanJsonld._read_canNegotiate(
            HolidayPlanJsonld._presentValue(json, 'canNegotiate') as Object,
          ),
    canPropose: HolidayPlanJsonld._presentValue(json, 'canPropose') == null
        ? false
        : HolidayPlanJsonld._read_canPropose(
            HolidayPlanJsonld._presentValue(json, 'canPropose') as Object,
          ),
    discussion: json['discussion'] == null
        ? null
        : HolidayPlanJsonldDiscussion.fromJson(
            json['discussion'] as Map<String, dynamic>,
          ),
    draft: json['draft'] == null
        ? null
        : HolidayPlanJsonldDraft.fromJson(
            json['draft'] as Map<String, dynamic>,
          ),
    additionalProperties:
        HolidayPlanJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : HolidayPlanJsonld._readExtras(
            HolidayPlanJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HolidayPlanJsonldToJson(
  HolidayPlanJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': HolidayPlanJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?HolidayPlanJsonld._write_id2(instance.id2),
  'state': ?HolidayPlanJsonld._write_state(instance.state),
  'ruleKind': ?instance.ruleKind,
  'currentPlan': ?instance.currentPlan?.toJson(),
  'canNegotiate': ?HolidayPlanJsonld._write_canNegotiate(instance.canNegotiate),
  'canPropose': ?HolidayPlanJsonld._write_canPropose(instance.canPropose),
  'discussion': ?instance.discussion?.toJson(),
  'draft': ?instance.draft?.toJson(),
};
