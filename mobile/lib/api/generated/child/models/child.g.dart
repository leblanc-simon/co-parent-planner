// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Child _$ChildFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'firstName',
      'color',
      'initial',
      'info',
      'version',
    ],
  );
  return Child(
    id: Child._presentValue(json, 'id') == null
        ? ""
        : Child._read_id(Child._presentValue(json, 'id') as Object),
    firstName: Child._presentValue(json, 'firstName') == null
        ? ""
        : Child._read_firstName(
            Child._presentValue(json, 'firstName') as Object,
          ),
    color: Child._presentValue(json, 'color') == null
        ? ""
        : Child._read_color(Child._presentValue(json, 'color') as Object),
    initial: Child._presentValue(json, 'initial') == null
        ? ""
        : Child._read_initial(Child._presentValue(json, 'initial') as Object),
    birthDate: json['birthDate'] as String?,
    age: Child._read_age(json['age']),
    schoolLabel: json['schoolLabel'] as String?,
    info: (json['info'] as List<dynamic>?)
        ?.map((e) => ChildInfoItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    version: Child._presentValue(json, 'version') == null
        ? 1
        : Child._read_version(Child._presentValue(json, 'version') as Object),
    additionalProperties: Child._extras(json, 'additionalProperties') == null
        ? const {}
        : Child._readExtras(Child._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ChildToJson(Child instance) => <String, dynamic>{
  'id': ?Child._write_id(instance.id),
  'firstName': ?Child._write_firstName(instance.firstName),
  'color': ?Child._write_color(instance.color),
  'initial': ?Child._write_initial(instance.initial),
  'birthDate': ?instance.birthDate,
  'age': ?Child._write_age(instance.age),
  'schoolLabel': ?instance.schoolLabel,
  'info': ?instance.info?.map((e) => e.toJson()).toList(),
  'version': ?Child._write_version(instance.version),
};
