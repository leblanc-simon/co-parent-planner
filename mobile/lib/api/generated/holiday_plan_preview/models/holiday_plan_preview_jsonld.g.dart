// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreviewJsonld _$HolidayPlanPreviewJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'plan',
      'days',
      'blocks',
      'countA',
      'countB',
      'changes',
      'conflicts',
    ],
  );
  return HolidayPlanPreviewJsonld(
    context: !json.containsKey('@context')
        ? null
        : HolidayPlanPreviewJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: HolidayPlanPreviewJsonld._presentValue(json, 'id') == null
        ? ""
        : HolidayPlanPreviewJsonld._read_id2(
            HolidayPlanPreviewJsonld._presentValue(json, 'id') as Object,
          ),
    plan: HolidayPlanPreviewJsonld._presentValue(json, 'plan') == null
        ? const HolidayPlanPreviewJsonldPlan(
            firstSlot: "A",
            handovers: const [],
            template: "bespoke",
          )
        : HolidayPlanPreviewJsonld._read_plan(
            HolidayPlanPreviewJsonld._presentValue(json, 'plan') as Object,
          ),
    currentPlan: json['currentPlan'] == null
        ? null
        : HolidayPlanPreviewJsonldCurrentPlan.fromJson(
            json['currentPlan'] as Map<String, dynamic>,
          ),
    days: (json['days'] as List<dynamic>?)
        ?.map(
          (e) => HolidayPlanPreviewJsonldDaysItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    blocks: (json['blocks'] as List<dynamic>?)
        ?.map(
          (e) => HolidayPlanPreviewJsonldBlocksItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    countA: HolidayPlanPreviewJsonld._presentValue(json, 'countA') == null
        ? 0
        : HolidayPlanPreviewJsonld._read_countA(
            HolidayPlanPreviewJsonld._presentValue(json, 'countA') as Object,
          ),
    countB: HolidayPlanPreviewJsonld._presentValue(json, 'countB') == null
        ? 0
        : HolidayPlanPreviewJsonld._read_countB(
            HolidayPlanPreviewJsonld._presentValue(json, 'countB') as Object,
          ),
    changes: (json['changes'] as List<dynamic>?)
        ?.map(
          (e) => HolidayPlanPreviewJsonldChangesItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    conflicts: (json['conflicts'] as List<dynamic>?)
        ?.map(
          (e) => HolidayPlanPreviewJsonldConflictsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    additionalProperties:
        HolidayPlanPreviewJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : HolidayPlanPreviewJsonld._readExtras(
            HolidayPlanPreviewJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HolidayPlanPreviewJsonldToJson(
  HolidayPlanPreviewJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': HolidayPlanPreviewJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?HolidayPlanPreviewJsonld._write_id2(instance.id2),
  'plan': ?HolidayPlanPreviewJsonld._write_plan(instance.plan),
  'currentPlan': ?instance.currentPlan?.toJson(),
  'days': ?instance.days?.map((e) => e.toJson()).toList(),
  'blocks': ?instance.blocks?.map((e) => e.toJson()).toList(),
  'countA': ?HolidayPlanPreviewJsonld._write_countA(instance.countA),
  'countB': ?HolidayPlanPreviewJsonld._write_countB(instance.countB),
  'changes': ?instance.changes?.map((e) => e.toJson()).toList(),
  'conflicts': ?instance.conflicts?.map((e) => e.toJson()).toList(),
};
