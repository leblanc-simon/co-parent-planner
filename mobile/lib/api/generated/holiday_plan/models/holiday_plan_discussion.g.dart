// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_plan_discussion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayPlanDiscussion _$HolidayPlanDiscussionFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'versions'],
    requiredKeys: const ['id', 'versions'],
    disallowNullValues: const ['id', 'versions'],
  );
  return HolidayPlanDiscussion(
    id: json['id'] as String,
    versions: (json['versions'] as List<dynamic>)
        .map(
          (e) => HolidayPlanDiscussionVersionsItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
  );
}

Map<String, dynamic> _$HolidayPlanDiscussionToJson(
  HolidayPlanDiscussion instance,
) => <String, dynamic>{
  'id': instance.id,
  'versions': instance.versions.map((e) => e.toJson()).toList(),
};
