// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_create_family_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilyCreateFamilyRequest _$FamilyCreateFamilyRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'type'],
    disallowNullValues: const ['type'],
  );
  return FamilyCreateFamilyRequest(
    name: json['name'] as String?,
    type: FamilyCreateFamilyRequest._read_type(json['type']),
    additionalProperties:
        FamilyCreateFamilyRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : FamilyCreateFamilyRequest._readExtras(
            FamilyCreateFamilyRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FamilyCreateFamilyRequestToJson(
  FamilyCreateFamilyRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'type': ?FamilyCreateFamilyRequest._write_type(instance.type),
};
