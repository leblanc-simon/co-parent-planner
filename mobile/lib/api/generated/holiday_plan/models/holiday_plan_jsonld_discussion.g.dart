// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_jsonld_discussion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanJsonldDiscussion _$HolidayPlanJsonldDiscussionFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'versions'],
    requiredKeys: const ['id', 'versions'],
    disallowNullValues: const ['id', 'versions'],
  );
  return HolidayPlanJsonldDiscussion(
    id: json['id'] as String,
    versions: (json['versions'] as List<dynamic>)
        .map(
          (e) => HolidayPlanJsonldDiscussionVersionsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
  );
}

Map<String, dynamic> _$HolidayPlanJsonldDiscussionToJson(
  HolidayPlanJsonldDiscussion instance,
) => <String, dynamic>{
  'id': instance.id,
  'versions': instance.versions.map((e) => e.toJson()).toList(),
};
