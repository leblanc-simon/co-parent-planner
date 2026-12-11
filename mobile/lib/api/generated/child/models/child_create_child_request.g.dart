// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_create_child_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildCreateChildRequest _$ChildCreateChildRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, requiredKeys: const ['firstName']);
  return ChildCreateChildRequest(
    firstName: json['firstName'] as String?,
    color: json['color'] as String?,
    birthDate: json['birthDate'] as String?,
    schoolLabel: json['schoolLabel'] as String?,
    info: (json['info'] as List<dynamic>?)
        ?.map((e) => e as Map<String, dynamic>)
        .toList(),
    additionalProperties:
        ChildCreateChildRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ChildCreateChildRequest._readExtras(
            ChildCreateChildRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChildCreateChildRequestToJson(
  ChildCreateChildRequest instance,
) => <String, dynamic>{
  'firstName': instance.firstName,
  'color': ?instance.color,
  'birthDate': ?instance.birthDate,
  'schoolLabel': ?instance.schoolLabel,
  'info': ?instance.info,
};
