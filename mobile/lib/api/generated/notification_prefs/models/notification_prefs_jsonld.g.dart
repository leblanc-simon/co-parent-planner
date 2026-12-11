// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_prefs_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPrefsJsonld _$NotificationPrefsJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'email', 'push', 'locale'],
  );
  return NotificationPrefsJsonld(
    context: !json.containsKey('@context')
        ? null
        : NotificationPrefsJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    email: (json['email'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as bool),
    ),
    push: (json['push'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as bool),
    ),
    quietHoursStart: json['quietHoursStart'] as String?,
    quietHoursEnd: json['quietHoursEnd'] as String?,
    locale: NotificationPrefsJsonld._presentValue(json, 'locale') == null
        ? "fr-FR"
        : NotificationPrefsJsonld._read_locale(
            NotificationPrefsJsonld._presentValue(json, 'locale') as Object,
          ),
    additionalProperties:
        NotificationPrefsJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : NotificationPrefsJsonld._readExtras(
            NotificationPrefsJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NotificationPrefsJsonldToJson(
  NotificationPrefsJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': NotificationPrefsJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'email': ?instance.email,
  'push': ?instance.push,
  'quietHoursStart': ?instance.quietHoursStart,
  'quietHoursEnd': ?instance.quietHoursEnd,
  'locale': ?NotificationPrefsJsonld._write_locale(instance.locale),
};
