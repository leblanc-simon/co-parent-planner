// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_me_read.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeMeRead _$MeMeReadFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['email', 'emailVerified', 'status'],
  );
  return MeMeRead(
    id: json['id'] as String?,
    email: MeMeRead._presentValue(json, 'email') == null
        ? ""
        : MeMeRead._read_email(MeMeRead._presentValue(json, 'email') as Object),
    locale: json['locale'] as String?,
    fullName: json['fullName'] as String?,
    phone: json['phone'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    emailVerified: MeMeRead._presentValue(json, 'emailVerified') == null
        ? false
        : MeMeRead._read_emailVerified(
            MeMeRead._presentValue(json, 'emailVerified') as Object,
          ),
    status: MeMeRead._presentValue(json, 'status') == null
        ? ""
        : MeMeRead._read_status(
            MeMeRead._presentValue(json, 'status') as Object,
          ),
    additionalProperties: MeMeRead._extras(json, 'additionalProperties') == null
        ? const {}
        : MeMeRead._readExtras(MeMeRead._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$MeMeReadToJson(MeMeRead instance) => <String, dynamic>{
  'id': ?instance.id,
  'email': ?MeMeRead._write_email(instance.email),
  'locale': ?instance.locale,
  'fullName': ?instance.fullName,
  'phone': ?instance.phone,
  'avatarUrl': ?instance.avatarUrl,
  'emailVerified': ?MeMeRead._write_emailVerified(instance.emailVerified),
  'status': ?MeMeRead._write_status(instance.status),
};
