// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_update_child_request_json_merge_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildUpdateChildRequestJsonMergePatch
_$ChildUpdateChildRequestJsonMergePatchFromJson(Map<String, dynamic> json) =>
    ChildUpdateChildRequestJsonMergePatch(
      firstName: json['firstName'] as String?,
      color: json['color'] as String?,
      birthDate: json['birthDate'] as String?,
      schoolLabel: json['schoolLabel'] as String?,
      info: (json['info'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
      expectedVersion:
          ChildUpdateChildRequestJsonMergePatch._read_expectedVersion(
            json['expectedVersion'],
          ),
      additionalProperties:
          ChildUpdateChildRequestJsonMergePatch._extras(
                json,
                'additionalProperties',
              ) ==
              null
          ? const {}
          : ChildUpdateChildRequestJsonMergePatch._readExtras(
              ChildUpdateChildRequestJsonMergePatch._extras(
                json,
                'additionalProperties',
              ),
            ),
    );

Map<String, dynamic> _$ChildUpdateChildRequestJsonMergePatchToJson(
  ChildUpdateChildRequestJsonMergePatch instance,
) => <String, dynamic>{
  'firstName': ?instance.firstName,
  'color': ?instance.color,
  'birthDate': ?instance.birthDate,
  'schoolLabel': ?instance.schoolLabel,
  'info': ?instance.info,
  'expectedVersion':
      ?ChildUpdateChildRequestJsonMergePatch._write_expectedVersion(
        instance.expectedVersion,
      ),
};
