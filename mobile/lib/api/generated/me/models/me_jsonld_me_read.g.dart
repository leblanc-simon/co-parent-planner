// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_jsonld_me_read.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeJsonldMeRead _$MeJsonldMeReadFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'email',
      'emailVerified',
      'status',
    ],
  );
  return MeJsonldMeRead(
    context: !json.containsKey('@context')
        ? null
        : MeJsonldMeRead._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: json['id'] as String?,
    email: MeJsonldMeRead._presentValue(json, 'email') == null
        ? ""
        : MeJsonldMeRead._read_email(
            MeJsonldMeRead._presentValue(json, 'email') as Object,
          ),
    locale: json['locale'] as String?,
    fullName: json['fullName'] as String?,
    phone: json['phone'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    emailVerified: MeJsonldMeRead._presentValue(json, 'emailVerified') == null
        ? false
        : MeJsonldMeRead._read_emailVerified(
            MeJsonldMeRead._presentValue(json, 'emailVerified') as Object,
          ),
    status: MeJsonldMeRead._presentValue(json, 'status') == null
        ? ""
        : MeJsonldMeRead._read_status(
            MeJsonldMeRead._presentValue(json, 'status') as Object,
          ),
    additionalProperties:
        MeJsonldMeRead._extras(json, 'additionalProperties') == null
        ? const {}
        : MeJsonldMeRead._readExtras(
            MeJsonldMeRead._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MeJsonldMeReadToJson(
  MeJsonldMeRead instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': MeJsonldMeRead._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?instance.id2,
  'email': ?MeJsonldMeRead._write_email(instance.email),
  'locale': ?instance.locale,
  'fullName': ?instance.fullName,
  'phone': ?instance.phone,
  'avatarUrl': ?instance.avatarUrl,
  'emailVerified': ?MeJsonldMeRead._write_emailVerified(instance.emailVerified),
  'status': ?MeJsonldMeRead._write_status(instance.status),
};
