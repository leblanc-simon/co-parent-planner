// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildJsonld _$ChildJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'firstName',
      'color',
      'initial',
      'info',
      'version',
    ],
  );
  return ChildJsonld(
    context: !json.containsKey('@context')
        ? null
        : ChildJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: ChildJsonld._presentValue(json, 'id') == null
        ? ""
        : ChildJsonld._read_id2(
            ChildJsonld._presentValue(json, 'id') as Object,
          ),
    firstName: ChildJsonld._presentValue(json, 'firstName') == null
        ? ""
        : ChildJsonld._read_firstName(
            ChildJsonld._presentValue(json, 'firstName') as Object,
          ),
    color: ChildJsonld._presentValue(json, 'color') == null
        ? ""
        : ChildJsonld._read_color(
            ChildJsonld._presentValue(json, 'color') as Object,
          ),
    initial: ChildJsonld._presentValue(json, 'initial') == null
        ? ""
        : ChildJsonld._read_initial(
            ChildJsonld._presentValue(json, 'initial') as Object,
          ),
    birthDate: json['birthDate'] as String?,
    age: ChildJsonld._read_age(json['age']),
    schoolLabel: json['schoolLabel'] as String?,
    info: (json['info'] as List<dynamic>?)
        ?.map((e) => ChildJsonldInfoItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    version: ChildJsonld._presentValue(json, 'version') == null
        ? 1
        : ChildJsonld._read_version(
            ChildJsonld._presentValue(json, 'version') as Object,
          ),
    additionalProperties:
        ChildJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : ChildJsonld._readExtras(
            ChildJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChildJsonldToJson(ChildJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': ChildJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?ChildJsonld._write_id2(instance.id2),
      'firstName': ?ChildJsonld._write_firstName(instance.firstName),
      'color': ?ChildJsonld._write_color(instance.color),
      'initial': ?ChildJsonld._write_initial(instance.initial),
      'birthDate': ?instance.birthDate,
      'age': ?ChildJsonld._write_age(instance.age),
      'schoolLabel': ?instance.schoolLabel,
      'info': ?instance.info?.map((e) => e.toJson()).toList(),
      'version': ?ChildJsonld._write_version(instance.version),
    };
