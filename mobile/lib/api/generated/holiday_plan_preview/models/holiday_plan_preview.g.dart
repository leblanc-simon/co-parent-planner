// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_preview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanPreview _$HolidayPlanPreviewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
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
  return HolidayPlanPreview(
    id: HolidayPlanPreview._presentValue(json, 'id') == null
        ? ""
        : HolidayPlanPreview._read_id(
            HolidayPlanPreview._presentValue(json, 'id') as Object,
          ),
    plan: HolidayPlanPreview._presentValue(json, 'plan') == null
        ? const HolidayPlanPreviewPlan(
            firstSlot: "A",
            handovers: const [],
            template: "bespoke",
          )
        : HolidayPlanPreview._read_plan(
            HolidayPlanPreview._presentValue(json, 'plan') as Object,
          ),
    currentPlan: json['currentPlan'] == null
        ? null
        : HolidayPlanPreviewCurrentPlan.fromJson(
            json['currentPlan'] as Map<String, dynamic>,
          ),
    days: (json['days'] as List<dynamic>?)
        ?.map(
          (e) => HolidayPlanPreviewDaysItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    blocks: (json['blocks'] as List<dynamic>?)
        ?.map(
          (e) =>
              HolidayPlanPreviewBlocksItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    countA: HolidayPlanPreview._presentValue(json, 'countA') == null
        ? 0
        : HolidayPlanPreview._read_countA(
            HolidayPlanPreview._presentValue(json, 'countA') as Object,
          ),
    countB: HolidayPlanPreview._presentValue(json, 'countB') == null
        ? 0
        : HolidayPlanPreview._read_countB(
            HolidayPlanPreview._presentValue(json, 'countB') as Object,
          ),
    changes: (json['changes'] as List<dynamic>?)
        ?.map(
          (e) =>
              HolidayPlanPreviewChangesItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    conflicts: (json['conflicts'] as List<dynamic>?)
        ?.map(
          (e) => HolidayPlanPreviewConflictsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    additionalProperties:
        HolidayPlanPreview._extras(json, 'additionalProperties') == null
        ? const {}
        : HolidayPlanPreview._readExtras(
            HolidayPlanPreview._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HolidayPlanPreviewToJson(HolidayPlanPreview instance) =>
    <String, dynamic>{
      'id': ?HolidayPlanPreview._write_id(instance.id),
      'plan': ?HolidayPlanPreview._write_plan(instance.plan),
      'currentPlan': ?instance.currentPlan?.toJson(),
      'days': ?instance.days?.map((e) => e.toJson()).toList(),
      'blocks': ?instance.blocks?.map((e) => e.toJson()).toList(),
      'countA': ?HolidayPlanPreview._write_countA(instance.countA),
      'countB': ?HolidayPlanPreview._write_countB(instance.countB),
      'changes': ?instance.changes?.map((e) => e.toJson()).toList(),
      'conflicts': ?instance.conflicts?.map((e) => e.toJson()).toList(),
    };
